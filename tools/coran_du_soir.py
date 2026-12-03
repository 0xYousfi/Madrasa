#!/usr/bin/env python3
"""« Le Coran du soir » (veillée des Explorateurs) : une petite sourate ou quelques versets
d'une grande sourate, à tour de rôle, avec leur message pour l'enfant.

Le contenu (ordre des soirs, messages, sources) est écrit dans assets/coran_du_soir.json.
Ce script n'y ajoute que le texte arabe, repris tel quel du paquet quran-json 3.1.2 (texte
uthmani de The Noble Qur'an Encyclopedia, comme assets/quran/) : personne ne le tape à la main.
Il crée aussi assets/quran/<n>.json pour les petites sourates qui n'y sont pas encore.

Usage :
    npm pack quran-json@3.1.2 && tar xzf quran-json-3.1.2.tgz
    python3 tools/coran_du_soir.py package/dist/quran.json

La récitation et la traduction officielle des versets sont ensuite récupérées par
tools/sources_coran.py (GitHub Actions).
"""
import json
import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
SOIR = ROOT / "assets" / "coran_du_soir.json"
QURAN = ROOT / "assets" / "quran"
SOURCE = ("Texte uthmani de The Noble Qur'an Encyclopedia (quranenc.com), repris du paquet "
          "quran-json 3.1.2 (licence CC-BY-SA 4.0). Ne pas modifier à la main.")


def main(quran_path: str) -> int:
    quran = {c["id"]: c for c in json.loads(pathlib.Path(quran_path).read_text(encoding="utf-8"))}
    basmala = json.loads((QURAN / "112.json").read_text(encoding="utf-8"))["basmala"]
    d = json.loads(SOIR.read_text(encoding="utf-8"))
    for s in d["soirs"]:
        n = s["sourate"]
        chap = quran[n]
        if s["type"] == "sourate":
            f = QURAN / f"{n}.json"
            if not f.exists():
                f.write_text(json.dumps({
                    "number": n, "name": chap["transliteration"], "name_ar": chap["name"], "source": SOURCE,
                    "verses": [v["text"] for v in chap["verses"]],
                    "basmala": None if n == 1 else basmala,
                }, ensure_ascii=False) + "\n", encoding="utf-8")
                print("sourate ajoutée :", n)
        else:
            a, b = s["de"], s["a"]
            assert 1 <= a <= b <= chap["total_verses"], s
            s["nom_ar"] = chap["name"]
            s["versets"] = [v["text"] for v in chap["verses"][a - 1:b]]
    d["texte_arabe"] = SOURCE
    SOIR.write_text(json.dumps(d, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(len(d["soirs"]), "soirs")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1]))
