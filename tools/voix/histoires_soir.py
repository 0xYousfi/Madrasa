#!/usr/bin/env python3
"""Voix (provisoire, Piper fr_FR-siwis-medium) des histoires du soir : medias/audio/soir/<id>.mp3 (servi par Cloudflare R2, dossier audio/soir/).

Usage : python3 tools/voix/histoires_soir.py voix.onnx [id…]   (il faut `piper` et `ffmpeg`)
Plus lente que la voix des leçons (c'est l'heure de dormir), avec un silence entre les paragraphes.
Les mots arabes ne sont pas encore enregistrés par une vraie voix : la voix française les dit.
"""
import json
import pathlib
import subprocess
import sys
import tempfile
import wave

ROOT = pathlib.Path(__file__).resolve().parents[2]
OUT = ROOT / "medias" / "audio" / "soir"


def dit(texte: str) -> str:
    t = texte.replace("ﷺ", ", salla Llahou alayhi wa sallam,").replace("«", "").replace("»", "")
    t = t.replace(" ,", ",").replace(",,", ",").replace(", .", ".").replace(", !", " !").replace(", ?", " ?")
    return " ".join(t.split())


def main(modele: str, seulement=()) -> int:
    data = json.loads((ROOT / "assets" / "histoires_soir.json").read_text(encoding="utf-8"))
    OUT.mkdir(parents=True, exist_ok=True)
    for h in data["histoires"]:
        if seulement and h["id"] not in seulement:
            continue
        with tempfile.TemporaryDirectory() as tmp:
            morceaux = []
            for i, p in enumerate([h["titre"]] + h["paragraphes"]):
                w = pathlib.Path(tmp) / f"{i:02d}.wav"
                subprocess.run(["piper", "--model", modele, "--length_scale", "1.25",
                                "--sentence_silence", "0.6", "--output_file", str(w)],
                               input=dit(p).encode("utf-8"), check=True, capture_output=True)
                morceaux.append(w)
            # Les paragraphes, séparés par 0,9 s de silence (1,4 s après le titre).
            with wave.open(str(morceaux[0])) as w0:
                params = w0.getparams()
            total = pathlib.Path(tmp) / "total.wav"
            with wave.open(str(total), "wb") as out:
                out.setparams(params)
                for i, m in enumerate(morceaux):
                    with wave.open(str(m)) as w:
                        out.writeframes(w.readframes(w.getnframes()))
                    pause = 1.4 if i == 0 else 0.9
                    out.writeframes(b"\x00" * int(params.framerate * pause) * params.sampwidth)
            mp3 = OUT / f"{h['id']}.mp3"
            subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", str(total), "-ac", "1",
                            "-b:a", "64k", str(mp3)], check=True)
            print(h["id"], mp3.stat().st_size // 1024, "Ko")
    return 0


if __name__ == "__main__":
    # python3 tools/voix/histoires_soir.py voix.onnx [id…] : seulement ces histoires
    sys.exit(main(sys.argv[1], set(sys.argv[2:])))
