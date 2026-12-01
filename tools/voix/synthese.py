#!/usr/bin/env python3
"""Fabrique la voix du narrateur (provisoire) pour chaque fichier tools/voix/<video>.json,
avec Piper (synthèse vocale libre). Lancé par GitHub Actions (.github/workflows/voix.yml).

Sortie : tools/voix/sortie/<video>/<id>.wav, un fichier par réplique.
La voix est provisoire : elle sera remplacée par une voix humaine enregistrée.
"""
import json
import pathlib
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent
VOIX = sys.argv[1]           # chemin du modèle .onnx
LENTEUR = '1.15'             # un peu plus lent que la normale, pour les enfants

for f in sorted(ROOT.glob('*.json')):
    d = json.loads(f.read_text(encoding='utf-8'))
    out = ROOT / 'sortie' / d['video']
    out.mkdir(parents=True, exist_ok=True)
    for r in d['repliques']:
        wav = out / f"{r['id']}.wav"
        texte = r['dit'].replace('…', ',')
        subprocess.run(['piper', '--model', VOIX, '--length_scale', LENTEUR,
                        '--sentence_silence', '0.4', '--output_file', str(wav)],
                       input=texte.encode('utf-8'), check=True)
        print(wav.relative_to(ROOT))
