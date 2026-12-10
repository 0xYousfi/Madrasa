#!/usr/bin/env python3
"""Récupère la récitation (un fichier par verset) et la traduction française officielle
des sourates présentes dans assets/quran/, et les enregistre dans le dépôt.

Lancé par GitHub Actions (.github/workflows/sources-coran.yml), qui a accès à internet.
Ne jamais modifier à la main les fichiers produits.

- Récitation : Ali al-Hudhaify (enregistrement du Complexe du Roi Fahd), fichiers verset
  par verset d'everyayah.com, copiés dans assets/audio/quran/ (hébergés avec l'appli).
- Traduction : « french_hameedullah » de quranenc.com (traduction de Muhammad Hamidullah
  publiée par le Complexe du Roi Fahd, Médine), avec son numéro de version.
- Les passages de grandes sourates du « Coran du soir » (assets/coran_du_soir.json) :
  la récitation de leurs versets, et leur traduction dans assets/quran/traduction_fr/passages.json.
- Les versets cités par les leçons (assets/quran/cites/versets.json, produit par
  tools/versets_cites.py) : leur traduction dans assets/quran/cites/traduction_fr.json,
  avec les mêmes clés que versets.json (« Sourate Houd (11), verset 61 » : [textes]).
- Quelques versets récités dans les vidéos (VERSETS_VIDEOS) : leur récitation, pour ne
  jamais faire dire le Coran par une voix de synthèse.

Les fonctions sans réseau (refs_cites, extrait, empreinte, date_releve, versets_a_reciter…)
sont testées hors ligne par tools/test_sources_coran.py.
"""
import datetime
import hashlib
import json
import re
import pathlib
import sys
import time
import urllib.request

ROOT = pathlib.Path(__file__).resolve().parent.parent
QURAN = ROOT / "assets" / "quran"
AUDIO = ROOT / "assets" / "audio" / "quran"
TRAD = QURAN / "traduction_fr"
MANIFEST = ROOT / "docs" / "coran-sources.json"
CITES = QURAN / "cites" / "versets.json"
CITES_FR = QURAN / "cites" / "traduction_fr.json"
SOIR = ROOT / "assets" / "coran_du_soir.json"
VEILLEE = ROOT / "assets" / "veillee.json"


def passages() -> list[tuple[int, int, int]]:
    """(sourate, premier verset, dernier verset) des passages du Coran du soir, et des versets
    récités dans les invocations du coucher (Ayat al-Kursi), pour que l'enfant puisse les écouter."""
    out = []
    if SOIR.exists():
        d = json.loads(SOIR.read_text(encoding="utf-8"))
        out += [(p["sourate"], p["de"], p["a"]) for p in d["soirs"] if p["type"] == "passage"]
    if VEILLEE.exists():
        d = json.loads(VEILLEE.read_text(encoding="utf-8"))
        for it in d.get("invocations", []):
            m = re.search(r"\((\d+)\), versets? (\d+)(?:-(\d+))?", it.get("verset", ""))
            if m:
                n, a = int(m.group(1)), int(m.group(2))
                out.append((n, a, int(m.group(3) or a)))
    return list(dict.fromkeys(out))

RECITATION_DOSSIERS = ["Hudhaify_64kbps", "Hudhaify_128kbps", "Hudhaify_32kbps"]
TRADUCTION_CLE = "french_hameedullah"

# Versets dits dans des vidéos, qui doivent être une récitation humaine (recette du 10 décembre
# 2026, bloquant n° 1) : la basmala (1:1, pratique-bismillah), l'invocation de Younous (21:87,
# coran-younous) et l'invocation du voyage (43:13, pratique-voyage-eternuement).
# Chaque fichier contient le verset entier : la vidéo n'en garde que le passage voulu.
VERSETS_VIDEOS = [(1, 1), (21, 87), (43, 13)]


def versets_a_reciter(s: dict[int, int], extraits: list[tuple[int, int, int]],
                      videos: list[tuple[int, int]] = VERSETS_VIDEOS) -> set[tuple[int, int]]:
    """(sourate, verset) de chaque fichier de récitation : les sourates entières de l'appli,
    les passages du soir et les versets des vidéos."""
    versets = {(1, 1)} | {(n, v) for n, total in s.items() for v in range(1, total + 1)}
    versets |= {(n, v) for n, a, b in extraits for v in range(a, b + 1)}
    return versets | set(videos)


def refs_cites(data: dict) -> dict[str, tuple[int, int, int]]:
    """Les références de assets/quran/cites/versets.json : {référence: (sourate, de, à)}."""
    out = {}
    for ref, r in data.get("references", {}).items():
        n, a, b = int(r["sourate"]), int(r["de"]), int(r["a"])
        if not (1 <= a <= b):
            raise ValueError(f"« {ref} » : versets {a}-{b} impossibles")
        out[ref] = (n, a, b)
    return dict(sorted(out.items()))


def extrait(res: list[dict], n: int, a: int, b: int) -> list[str]:
    """La traduction des versets a à b, d'après la réponse de QuranEnc pour la sourate n
    (une ligne par verset : « aya », « translation »). Refuse un verset manquant."""
    par_aya = {int(r["aya"]): r["translation"] for r in res}
    manquants = [v for v in range(a, b + 1) if not par_aya.get(v)]
    if manquants:
        raise RuntimeError(f"sourate {n} : pas de traduction pour les versets {manquants}")
    return [par_aya[v] for v in range(a, b + 1)]


def empreinte(textes) -> str:
    """Une empreinte courte du texte, pour voir tout de suite s'il change un jour."""
    return hashlib.sha256(json.dumps(textes, ensure_ascii=False).encode("utf-8")).hexdigest()[:16]


def date_releve(ancienne: dict, emp: str, aujourdhui: str) -> str:
    """Texte inchangé (même empreinte) : on garde la date du premier relevé."""
    if ancienne.get("empreinte") == emp and ancienne.get("releve"):
        return ancienne["releve"]
    return aujourdhui


def document_cites(textes: dict[str, list[str]], source: str, version: str, releve: str, emp: str) -> dict:
    """Le contenu de assets/quran/cites/traduction_fr.json."""
    return {
        "source": source,
        "cle": TRADUCTION_CLE,
        "version": version or f"relevé du {releve}",
        "empreinte": emp,
        "references": dict(sorted(textes.items())),
    }


def get(url: str) -> bytes:
    last = None
    for essai in range(4):
        try:
            req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0 (Les Explorateurs)"})
            with urllib.request.urlopen(req, timeout=40) as r:
                return r.read()
        except Exception as e:  # noqa: BLE001
            last = e
            time.sleep(2 * (essai + 1))
    raise RuntimeError(f"{url} : {last}")


_SOURATES: dict[int, list[dict]] = {}


def traduction_sourate(n: int, fetch=None) -> list[dict]:
    """La traduction d'une sourate (QuranEnc), triée par verset ; une seule requête par sourate."""
    if n not in _SOURATES:
        url = f"https://quranenc.com/api/v1/translation/sura/{TRADUCTION_CLE}/{n}"
        res = json.loads((fetch or get)(url))["result"]
        _SOURATES[n] = sorted(res, key=lambda r: int(r["aya"]))
        if fetch is None:
            time.sleep(0.2)
    return _SOURATES[n]


def traductions_cites(refs: dict[str, tuple[int, int, int]], fetch=None) -> dict[str, list[str]]:
    """{référence: [traduction de chaque verset]} pour les versets cités par les leçons."""
    return {ref: extrait(traduction_sourate(n, fetch), n, a, b) for ref, (n, a, b) in sorted(refs.items())}


_INFOS: list[tuple[str, str]] = []


def infos_traduction() -> tuple[str, str]:
    """(version, titre) de la traduction d'après la liste de QuranEnc (relue une seule fois)."""
    if not _INFOS:
        version, titre = "", "La traduction en français - Muhammad Hamidullah"
        try:
            liste = json.loads(get("https://quranenc.com/api/v1/translations/list"))
            for t in liste.get("translations", []):
                if t.get("key") == TRADUCTION_CLE:
                    version, titre = str(t.get("version") or ""), t.get("title") or titre
        except RuntimeError as e:
            print("liste des traductions indisponible :", e)
        _INFOS.append((version, titre))
    return _INFOS[0]


def phrase_source(version: str, releve: str, emp: str) -> tuple[str, str]:
    """(édition, phrase de provenance) écrites dans chaque fichier de traduction."""
    edition = f"version {version}" if version else f"relevé du {releve}, empreinte {emp}"
    return edition, (f"Traduction des sens du Noble Coran en français par Muhammad Hamidullah, "
                     f"publiée par le Complexe du Roi Fahd (Médine) ; texte de QuranEnc.com "
                     f"(clé {TRADUCTION_CLE}, {edition}). Ne pas modifier à la main.")


def sourates() -> dict[int, int]:
    out = {}
    for p in QURAN.glob("*.json"):
        d = json.loads(p.read_text(encoding="utf-8"))
        out[d["number"]] = len(d["verses"])
    return dict(sorted(out.items()))


def recitation(s: dict[int, int], manifest: dict) -> None:
    dossier = None
    for d in RECITATION_DOSSIERS:
        try:
            get(f"https://everyayah.com/data/{d}/001001.mp3")
            dossier = d
            break
        except RuntimeError as e:
            print("indisponible :", e)
    if dossier is None:
        raise RuntimeError("aucun dossier de récitation accessible")
    AUDIO.mkdir(parents=True, exist_ok=True)
    fichiers = {}
    for n, v in sorted(versets_a_reciter(s, passages())):
        nom = f"{n:03d}{v:03d}.mp3"
        chemin = AUDIO / nom
        if not chemin.exists():
            data = get(f"https://everyayah.com/data/{dossier}/{nom}")
            if len(data) < 1000:
                raise RuntimeError(f"{nom} : fichier trop petit")
            chemin.write_bytes(data)
            time.sleep(0.2)
        fichiers[nom] = hashlib.sha256(chemin.read_bytes()).hexdigest()
    manifest["recitation"] = {
        "recitant": "Ali al-Hudhaify",
        "source": f"https://everyayah.com/data/{dossier}/",
        "licence": "Complexe du Roi Fahd : récitations offertes pour un usage libre et général dans les applications et sites internet (https://qurancomplex.gov.sa/en/?p=3979). À confirmer par le comité.",
        "fichiers": fichiers,
    }
    print(f"récitation : {len(fichiers)} fichiers ({dossier})")


def traduction(s: dict[int, int], manifest: dict) -> None:
    # QuranEnc ne publie pas de numéro de version pour la traduction de Hamidullah (elle n'est
    # plus dans sa liste des traductions) : on note alors la date du relevé et une empreinte du
    # texte, pour voir tout de suite si le texte change un jour.
    version, titre = infos_traduction()
    TRAD.mkdir(parents=True, exist_ok=True)
    textes = {}
    for n, total in s.items():
        res = traduction_sourate(n)
        if len(res) != total:
            raise RuntimeError(f"sourate {n} : {len(res)} versets traduits au lieu de {total}")
        textes[n] = res
    emp = empreinte({n: [r["translation"] for r in textes[n]] for n in sorted(textes)})
    releve = date_releve(manifest.get("traduction", {}), emp, time.strftime("%Y-%m-%d"))
    edition, source = phrase_source(version, releve, emp)
    for n, res in textes.items():
        out = {
            "number": n,
            "source": source,
            "version": version or f"relevé du {releve}",
            "empreinte": emp,
            "versets": [r["translation"] for r in res],
            "notes": [r.get("footnotes") or "" for r in res],
        }
        (TRAD / f"{n}.json").write_text(json.dumps(out, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    # Les passages du Coran du soir : seulement leurs versets.
    extraits = {f"{n}:{a}-{b}": extrait(traduction_sourate(n), n, a, b) for n, a, b in passages()}
    if extraits:
        (TRAD / "passages.json").write_text(json.dumps({"source": source, "passages": extraits},
                                                       ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    manifest["traduction"] = {"cle": TRADUCTION_CLE, "titre": titre,
                              "version": version or "non publiée par QuranEnc",
                              "releve": releve, "empreinte": emp,
                              "source": "https://quranenc.com/fr/browse/" + TRADUCTION_CLE}
    print(f"traduction : {len(s)} sourates ({edition})")


def traduction_cites(s: dict[int, int], manifest: dict) -> None:
    """La traduction de tous les versets cités par les leçons, avec la même provenance."""
    if not CITES.exists():
        print("pas de versets cités :", CITES.relative_to(ROOT))
        return
    refs = refs_cites(json.loads(CITES.read_text(encoding="utf-8")))
    textes = traductions_cites(refs)
    version, titre = infos_traduction()
    emp = empreinte(textes)
    releve = date_releve(manifest.get("traduction_cites", {}), emp, time.strftime("%Y-%m-%d"))
    edition, source = phrase_source(version, releve, emp)
    doc = document_cites(textes, source, version, releve, emp)
    CITES_FR.write_text(json.dumps(doc, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    manifest["traduction_cites"] = {"cle": TRADUCTION_CLE, "titre": titre,
                                    "version": version or "non publiée par QuranEnc",
                                    "releve": releve, "empreinte": emp,
                                    "fichier": str(CITES_FR.relative_to(ROOT)),
                                    "references": len(textes),
                                    "versets": sum(len(t) for t in textes.values()),
                                    "source": "https://quranenc.com/fr/browse/" + TRADUCTION_CLE}
    print(f"versets cités : {len(textes)} références ({edition})")


def main() -> int:
    s = sourates()
    manifest = json.loads(MANIFEST.read_text(encoding="utf-8")) if MANIFEST.exists() else {}
    erreurs = []
    for etape in (recitation, traduction, traduction_cites):
        try:
            etape(s, manifest)
        except Exception as e:  # noqa: BLE001
            erreurs.append(f"{etape.__name__} : {e}")
    manifest["mis_a_jour"] = datetime.date.today().isoformat()
    MANIFEST.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    for e in erreurs:
        print("ERREUR", e, file=sys.stderr)
    return 1 if erreurs else 0


if __name__ == "__main__":
    sys.exit(main())
