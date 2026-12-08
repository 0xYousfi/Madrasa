#!/usr/bin/env python3
"""Voix (provisoire, Piper fr_FR-siwis-medium) du petit bilan du soir : assets/audio/bilan/<clé>.mp3.

Usage : python3 tools/voix/bilan.py voix.onnx   (il faut `piper` et `ffmpeg`)
Clés : journee, journee-bravo, journee-plus-tard, coeur, coeur-<id>, question-<n>, intention,
intention-<id>, intention-merci, veillee-<id> (l'annonce de chaque veillée), coucher-fr et
intention-hadith-fr (la traduction des hadiths). Les voix arabes (<clé>-ar.mp3) sont des
enregistrements : ce script ne les fabrique pas et ne les efface pas.
Pour le petit qui ne lit pas encore : chaque texte du bilan a sa voix.
"""
import json
import pathlib
import re
import subprocess
import sys
import tempfile

ROOT = pathlib.Path(__file__).resolve().parents[2]
OUT = ROOT / "assets" / "audio" / "bilan"

# Les mots arabes, écrits comme la voix française doit les dire.
DIRE = [("al-hamdu lillah", "al-hamdou lillah"), ("bismillah", "bissmillah"), ("inch'Allah", "inchallah"),
        ("salam", "salame")]


def dit(texte: str) -> str:
    t = texte.replace("ﷺ", ", salla Llahou alayhi wa sallam,").replace("«", "").replace("»", "")
    for a, b in DIRE:
        t = re.sub(re.escape(a), b, t, flags=re.I)
    t = t.replace(" ,", ",").replace(",,", ",").replace(", .", ".").replace(", !", " !").replace(", ?", " ?")
    return " ".join(t.split())


def textes() -> dict[str, str]:
    v = json.loads((ROOT / "assets" / "veillee.json").read_text(encoding="utf-8"))
    b = v["bilan"]
    out = {"journee": b["journee"]["question"], "journee-aucune": b["journee"]["aucune"],
           "journee-bravo": b["journee"]["bravo"], "journee-plus-tard": b["journee"]["plus_tard"],
           "coucher-fr": v["coucher"]["sens"],
           "coeur": b["coeur"]["question"], "intention": b["intention"]["question"],
           "intention-merci": b["intention"]["merci"]}
    out |= {f"coeur-{c['id']}": c["phrase"] for c in b["coeurs"]}
    out |= {f"question-{i}": q for i, q in enumerate(b["questions"])}
    out |= {f"intention-{x['id']}": x["texte"] for x in b["intentions"]}
    if "hadith" in b["intention"]:
        out["intention-hadith-fr"] = b["intention"]["hadith"]["sens"]
    out |= {f"veillee-{x['id']}": f"{x['titre']}. {x['intro']}" for x in v["veillees"]}
    return out


def main(modele: str) -> int:
    OUT.mkdir(parents=True, exist_ok=True)
    attendus = textes()
    for vieux in OUT.glob("*.mp3"):
        if vieux.stem not in attendus and not vieux.stem.endswith("-ar"):
            vieux.unlink()
    for cle, texte in attendus.items():
        with tempfile.TemporaryDirectory() as tmp:
            w = pathlib.Path(tmp) / "v.wav"
            subprocess.run(["piper", "--model", modele, "--length_scale", "1.15", "--sentence_silence", "0.4",
                            "--output_file", str(w)], input=dit(texte).encode("utf-8"), check=True, capture_output=True)
            subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", str(w), "-ac", "1", "-b:a", "48k",
                            str(OUT / f"{cle}.mp3")], check=True)
    print(len(attendus), "fichiers,", sum(p.stat().st_size for p in OUT.glob("*.mp3")) // 1024, "Ko")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1]))
