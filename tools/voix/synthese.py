#!/usr/bin/env python3
"""Fabrique la voix du narrateur (provisoire) pour chaque fichier tools/voix/<video>.json,
avec Piper (synthèse vocale libre). Lancé par GitHub Actions (.github/workflows/voix.yml).

« dit » est soit un texte français, soit une liste de morceaux [langue, texte] :
le français est dit par la voix française, l'arabe (vocalisé) par la voix arabe,
puis les morceaux sont assemblés. Sortie : tools/voix/sortie/<video>/<id>.wav.
La voix est provisoire : elle sera remplacée par une voix humaine enregistrée.
"""
import json
import pathlib
import subprocess
import sys
import tempfile
import wave

ROOT = pathlib.Path(__file__).resolve().parent
MODELES = {'fr': sys.argv[1], 'ar': sys.argv[2]}
LENTEUR = {'fr': '1.15', 'ar': '1.1'}   # un peu plus lent que la normale, pour les enfants
TAUX = 22050
PAUSE = 0.12                             # petit silence entre deux morceaux


def dire(langue, texte, sortie):
    texte = texte.replace('…', ',').strip(' ,')
    brut = sortie.with_suffix('.brut.wav')
    subprocess.run(['piper', '--model', MODELES[langue], '--length_scale', LENTEUR[langue],
                    '--sentence_silence', '0.3', '--output_file', str(brut)],
                   input=texte.encode('utf-8'), check=True)
    subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', str(brut), '-ar', str(TAUX), '-ac', '1',
                    '-sample_fmt', 's16', str(sortie)], check=True)


def assembler(morceaux, sortie):
    with wave.open(str(sortie), 'wb') as out:
        out.setnchannels(1)
        out.setsampwidth(2)
        out.setframerate(TAUX)
        for k, m in enumerate(morceaux):
            if k:
                out.writeframes(b'\x00\x00' * int(TAUX * PAUSE))
            with wave.open(str(m)) as w:
                out.writeframes(w.readframes(w.getnframes()))


for f in sorted(ROOT.glob('*.json')):
    d = json.loads(f.read_text(encoding='utf-8'))
    out = ROOT / 'sortie' / d['video']
    out.mkdir(parents=True, exist_ok=True)
    for r in d['repliques']:
        segments = r['dit'] if isinstance(r['dit'], list) else [['fr', r['dit']]]
        with tempfile.TemporaryDirectory() as tmp:
            morceaux = []
            for k, (langue, texte) in enumerate(segments):
                m = pathlib.Path(tmp) / f'{k}.wav'
                dire(langue, texte, m)
                morceaux.append(m)
            assembler(morceaux, out / f"{r['id']}.wav")
        print(out.name, r['id'])
