#!/usr/bin/env python3
"""Tests hors ligne de tools/sources_coran.py (aucun accès à internet : données factices).

    python3 -m unittest discover -s tools -p "test_*.py"

Lancés par .github/workflows/sources-coran.yml avant le téléchargement.
"""
import json
import pathlib
import sys
import tempfile
import unittest
from unittest import mock

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import sources_coran as sc  # noqa: E402


def fausse_sourate(n: int, total: int) -> bytes:
    """Une réponse de QuranEnc factice : « sourate n, verset v » pour chaque verset."""
    res = [{"sura": str(n), "aya": str(v), "translation": f"[{n}:{v}] texte", "footnotes": ""}
           for v in range(total, 0, -1)]   # dans le désordre : le script doit trier
    return json.dumps({"result": res}).encode("utf-8")


def faux_fetch(totaux: dict[int, int], appels: list | None = None):
    def fetch(url: str) -> bytes:
        if appels is not None:
            appels.append(url)
        n = int(url.rstrip("/").rsplit("/", 1)[1])
        return fausse_sourate(n, totaux.get(n, 300))
    return fetch


class RefsCites(unittest.TestCase):
    def setUp(self):
        sc._SOURATES.clear()

    def test_lit_les_references(self):
        data = {"references": {
            "Sourate Houd (11), verset 61": {"sourate": 11, "de": 61, "a": 61, "versets": ["…"]},
            "Sourate al-Fil (105)": {"sourate": 105, "de": 1, "a": 5, "versets": ["…"] * 5},
        }}
        self.assertEqual(sc.refs_cites(data), {
            "Sourate Houd (11), verset 61": (11, 61, 61),
            "Sourate al-Fil (105)": (105, 1, 5),
        })

    def test_refuse_des_versets_impossibles(self):
        with self.assertRaises(ValueError):
            sc.refs_cites({"references": {"x": {"sourate": 2, "de": 5, "a": 3}}})

    def test_extrait_trie_et_refuse_un_verset_manquant(self):
        res = json.loads(fausse_sourate(21, 112))["result"]
        self.assertEqual(sc.extrait(res, 21, 87, 88), ["[21:87] texte", "[21:88] texte"])
        with self.assertRaises(RuntimeError):
            sc.extrait(res, 21, 110, 113)
        vide = [{"aya": "1", "translation": ""}]
        with self.assertRaises(RuntimeError):
            sc.extrait(vide, 1, 1, 1)

    def test_une_seule_requete_par_sourate(self):
        appels = []
        refs = {"a": (11, 61, 61), "b": (11, 66, 66), "c": (3, 42, 47)}
        out = sc.traductions_cites(refs, faux_fetch({11: 123, 3: 200}, appels))
        self.assertEqual(len(appels), 2)
        self.assertEqual(out["c"], [f"[3:{v}] texte" for v in range(42, 48)])
        self.assertTrue(all(sc.TRADUCTION_CLE in u for u in appels))

    def test_tous_les_versets_cites_du_depot(self):
        """Avec le vrai versets.json : chaque référence reçoit autant de traductions que de versets."""
        data = json.loads(sc.CITES.read_text(encoding="utf-8"))
        refs = sc.refs_cites(data)
        out = sc.traductions_cites(refs, faux_fetch({}))
        self.assertEqual(set(out), set(data["references"]))
        for ref, r in data["references"].items():
            self.assertEqual(len(out[ref]), len(r["versets"]), ref)


class Provenance(unittest.TestCase):
    def test_empreinte_stable_et_sensible(self):
        a = sc.empreinte({"x": ["un"]})
        self.assertEqual(a, sc.empreinte({"x": ["un"]}))
        self.assertNotEqual(a, sc.empreinte({"x": ["deux"]}))
        self.assertEqual(len(a), 16)

    def test_date_du_premier_releve_gardee_si_texte_inchange(self):
        ancienne = {"empreinte": "abc", "releve": "2026-12-03"}
        self.assertEqual(sc.date_releve(ancienne, "abc", "2026-12-10"), "2026-12-03")
        self.assertEqual(sc.date_releve(ancienne, "autre", "2026-12-10"), "2026-12-10")
        self.assertEqual(sc.date_releve({}, "abc", "2026-12-10"), "2026-12-10")

    def test_document_cites(self):
        edition, source = sc.phrase_source("", "2026-12-10", "abc")
        self.assertIn("Hamidullah", source)
        self.assertIn("empreinte abc", edition)
        doc = sc.document_cites({"b": ["2"], "a": ["1"]}, source, "", "2026-12-10", "abc")
        self.assertEqual(list(doc["references"]), ["a", "b"])
        self.assertEqual(doc["cle"], "french_hameedullah")
        self.assertEqual(doc["version"], "relevé du 2026-12-10")
        self.assertEqual(doc["empreinte"], "abc")


class Recitation(unittest.TestCase):
    def test_les_versets_des_videos_sont_recites(self):
        v = sc.versets_a_reciter({112: 4}, [(2, 255, 255)])
        for verset in [(1, 1), (21, 87), (43, 13), (112, 4), (2, 255)]:
            self.assertIn(verset, v)
        self.assertNotIn((43, 14), v)

    def test_basmala_et_younous_deja_dans_le_depot(self):
        for nom in ["001001.mp3", "021087.mp3"]:
            self.assertTrue((sc.AUDIO / nom).exists(), nom)


class EtapeCites(unittest.TestCase):
    """L'étape complète, dans un dossier temporaire, sans réseau."""

    def setUp(self):
        sc._SOURATES.clear()
        sc._INFOS.clear()

    def test_ecrit_le_fichier_et_la_provenance(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = pathlib.Path(tmp)
            cites = root / "assets" / "quran" / "cites"
            cites.mkdir(parents=True)
            (cites / "versets.json").write_text(json.dumps({"references": {
                "Sourate al-Anbiya (21), verset 87": {"sourate": 21, "de": 87, "a": 87, "versets": ["…"]},
            }}), encoding="utf-8")

            def get(url):
                if url.endswith("/list"):
                    raise RuntimeError("hors ligne")
                return faux_fetch({21: 112})(url)

            with mock.patch.multiple(sc, ROOT=root, CITES=cites / "versets.json",
                                     CITES_FR=cites / "traduction_fr.json", get=get), \
                    mock.patch.object(sc.time, "sleep", lambda _s: None):
                manifest = {}
                sc.traduction_cites({}, manifest)
                doc = json.loads((cites / "traduction_fr.json").read_text(encoding="utf-8"))
                self.assertEqual(doc["references"], {"Sourate al-Anbiya (21), verset 87": ["[21:87] texte"]})
                m = manifest["traduction_cites"]
                self.assertEqual(m["empreinte"], doc["empreinte"])
                self.assertEqual(m["fichier"], "assets/quran/cites/traduction_fr.json")
                self.assertEqual((m["references"], m["versets"]), (1, 1))
                self.assertIn("quranenc.com", m["source"])
                # Relancé avec le même texte : la date du premier relevé reste.
                m["releve"] = "2026-12-01"
                sc._SOURATES.clear()
                sc.traduction_cites({}, manifest)
                self.assertEqual(manifest["traduction_cites"]["releve"], "2026-12-01")


if __name__ == "__main__":
    unittest.main()
