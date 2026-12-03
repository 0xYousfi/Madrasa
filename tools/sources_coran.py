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
    versets = {(1, 1)} | {(n, v) for n, total in s.items() for v in range(1, total + 1)}
    versets |= {(n, v) for n, a, b in passages() for v in range(a, b + 1)}
    for n, v in sorted(versets):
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
    version, titre = "", "La traduction en français - Muhammad Hamidullah"
    try:
        liste = json.loads(get("https://quranenc.com/api/v1/translations/list"))
        for t in liste.get("translations", []):
            if t.get("key") == TRADUCTION_CLE:
                version, titre = str(t.get("version") or ""), t.get("title") or titre
    except RuntimeError as e:
        print("liste des traductions indisponible :", e)
    releve = time.strftime("%Y-%m-%d")
    TRAD.mkdir(parents=True, exist_ok=True)
    textes = {}
    for n, total in s.items():
        res = json.loads(get(f"https://quranenc.com/api/v1/translation/sura/{TRADUCTION_CLE}/{n}"))["result"]
        res = sorted(res, key=lambda r: int(r["aya"]))
        if len(res) != total:
            raise RuntimeError(f"sourate {n} : {len(res)} versets traduits au lieu de {total}")
        textes[n] = res
        time.sleep(0.2)
    empreinte = hashlib.sha256(json.dumps({n: [r["translation"] for r in textes[n]] for n in sorted(textes)},
                                          ensure_ascii=False).encode("utf-8")).hexdigest()[:16]
    ancienne = manifest.get("traduction", {})
    if ancienne.get("empreinte") == empreinte and ancienne.get("releve"):
        releve = ancienne["releve"]   # texte inchangé : on garde la date du premier relevé
    edition = f"version {version}" if version else f"relevé du {releve}, empreinte {empreinte}"
    source = (f"Traduction des sens du Noble Coran en français par Muhammad Hamidullah, "
              f"publiée par le Complexe du Roi Fahd (Médine) ; texte de QuranEnc.com "
              f"(clé {TRADUCTION_CLE}, {edition}). Ne pas modifier à la main.")
    for n, res in textes.items():
        out = {
            "number": n,
            "source": source,
            "version": version or f"relevé du {releve}",
            "empreinte": empreinte,
            "versets": [r["translation"] for r in res],
            "notes": [r.get("footnotes") or "" for r in res],
        }
        (TRAD / f"{n}.json").write_text(json.dumps(out, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    # Les passages du Coran du soir : seulement leurs versets.
    extraits = {}
    for n, a, b in passages():
        res = sorted(json.loads(get(f"https://quranenc.com/api/v1/translation/sura/{TRADUCTION_CLE}/{n}"))["result"],
                     key=lambda r: int(r["aya"]))
        extraits[f"{n}:{a}-{b}"] = [r["translation"] for r in res[a - 1:b]]
        time.sleep(0.2)
    if extraits:
        (TRAD / "passages.json").write_text(json.dumps({"source": source, "passages": extraits},
                                                       ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    manifest["traduction"] = {"cle": TRADUCTION_CLE, "titre": titre,
                              "version": version or "non publiée par QuranEnc",
                              "releve": releve, "empreinte": empreinte,
                              "source": "https://quranenc.com/fr/browse/" + TRADUCTION_CLE}
    print(f"traduction : {len(s)} sourates ({edition})")


def main() -> int:
    s = sourates()
    manifest = json.loads(MANIFEST.read_text(encoding="utf-8")) if MANIFEST.exists() else {}
    erreurs = []
    for etape in (recitation, traduction):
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
