#!/usr/bin/env python3
"""Texte arabe des versets cités par les leçons, pour le volet « Pour les parents ».

Le texte vient du même paquet que assets/quran/ : quran-json 3.1.2 (texte uthmani de
The Noble Qur'an Encyclopedia, quranenc.com, d'après le Mushaf de Médine, licence CC-BY-SA 4.0).
Personne ne tape ni ne corrige ce texte à la main.

Usage :
    npm pack quran-json@3.1.2 && tar xzf quran-json-3.1.2.tgz
    python3 tools/versets_cites.py package/dist/quran.json

Produit assets/quran/cites/versets.json : pour chaque référence de type « coran » écrite dans
une leçon ou dans la veillée du soir (assets/veillee.json) (« Sourate al-Baqara (2), versets 30-37 »…), la sourate, les versets et leur texte.
"""
import json
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT = ROOT / "assets" / "quran" / "cites" / "versets.json"
SOURCE = ("Texte uthmani de The Noble Qur'an Encyclopedia (quranenc.com), repris du paquet "
          "quran-json 3.1.2 (licence CC-BY-SA 4.0). Ne pas modifier à la main.")

REF = re.compile(r"\((\d+)\)(?:,\s*versets?\s*(\d+)(?:\s*-\s*(\d+))?)?\s*$")


def main(quran_path: str) -> int:
    quran = {c["id"]: c for c in json.loads(pathlib.Path(quran_path).read_text(encoding="utf-8"))}
    refs = {}
    erreurs = []
    cites = []
    for f in sorted((ROOT / "assets" / "lessons").glob("*.json")):
        if f.name == "index.json":
            continue
        cites += [(f, s["reference"]) for s in json.loads(f.read_text(encoding="utf-8"))["sources"]
                  if s["type"] == "coran"]
    veillee = ROOT / "assets" / "veillee.json"   # les versets de la veillée du soir (Ayat al-Kursi…)
    cites += [(veillee, i["verset"]) for i in json.loads(veillee.read_text(encoding="utf-8"))["invocations"]
              if "verset" in i]
    for f, ref in cites:
        m = REF.search(ref)
        if not m:
            erreurs.append(f"{f.name} : référence non reconnue « {ref} »")
            continue
        n = int(m.group(1))
        chap = quran[n]
        a = int(m.group(2) or 1)
        b = int(m.group(3) or m.group(2) or chap["total_verses"])
        if not (1 <= a <= b <= chap["total_verses"]):
            erreurs.append(f"{f.name} : versets hors de la sourate « {ref} »")
            continue
        refs[ref] = {
            "sourate": n,
            "nom": chap["name"],
            "de": a,
            "a": b,
            "versets": [v["text"] for v in chap["verses"][a - 1:b]],
        }
    if erreurs:
        print("\n".join(erreurs))
        return 1
    OUT.write_text(json.dumps({"source": SOURCE, "references": dict(sorted(refs.items()))},
                              ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"{len(refs)} références, {sum(len(r['versets']) for r in refs.values())} versets → {OUT.relative_to(ROOT)}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1]))
