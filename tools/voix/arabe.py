#!/usr/bin/env python3
"""Fabrique les sons des ateliers d'arabe (assets/arabe/lettres.json), avec la voix française
PROVISOIRE (Piper) : le nom de chaque lettre (lettre-<id>), ses trois syllabes (syl-<id>-a/i/u),
chaque mot (mot-<clé>) et son sens (sens-<clé>).
Sortie : medias/audio/arabe/*.mp3 (servi par Cloudflare R2, dossier audio/arabe/).

Pour mettre les vrais sons arabes : enregistrer chaque son sous le même nom, remplacer le mp3,
puis mettre "voix_arabe": true dans assets/arabe/lettres.json (les lettres que la voix française
dit pareil, comme ح et ه, pourront alors être ensemble dans un exercice d'écoute).
Un mp3 déjà fait n'est jamais refait si son texte n'a pas changé (tools/voix/sortie/arabe_faits.json) :
un enregistrement qui l'a remplacé reste en place.

Usage : python3 tools/voix/arabe.py voix.onnx"""
import hashlib
import json
import pathlib
import re
import subprocess
import sys
import tempfile

ROOT = pathlib.Path(__file__).resolve().parents[2]
SORTIE = ROOT / 'medias' / 'audio' / 'arabe'
FAITS = ROOT / 'tools' / 'voix' / 'sortie' / 'arabe_faits.json'
MODELE = sys.argv[1]


def fabriquer(texte, sortie):
    with tempfile.TemporaryDirectory() as tmp:
        wav = pathlib.Path(tmp) / 'v.wav'
        subprocess.run(['piper', '--model', MODELE, '--length_scale', '1.25', '--output_file', str(wav)],
                       input=texte.encode('utf-8'), check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', str(wav), '-af',
                        'silenceremove=start_periods=1:start_threshold=-50dB,areverse,'
                        'silenceremove=start_periods=1:start_threshold=-50dB,areverse,adelay=120',
                        '-ac', '1', '-ar', '22050', '-b:a', '24k', str(sortie)], check=True)


def slug(s):
    return re.sub(r'[^a-z]', '', s.lower())


def main():
    data = json.loads((ROOT / 'assets' / 'arabe' / 'lettres.json').read_text(encoding='utf-8'))
    a_faire = {}
    for l in data['lettres']:
        a_faire[f"lettre-{l['id']}"] = l['nom'] + '.'
        for v, dit in l['dit'].items():
            a_faire[f"syl-{l['id']}-{v}"] = dit + '.'
    for m in data['mots']:
        a_faire[f"mot-{slug(m['dit'])}"] = m['dit'] + '.'
        a_faire[f"sens-{slug(m['dit'])}"] = m['sens'][0].upper() + m['sens'][1:] + '.'
    faits = json.loads(FAITS.read_text(encoding='utf-8')) if FAITS.exists() else {}
    SORTIE.mkdir(parents=True, exist_ok=True)
    for nom, texte in a_faire.items():
        sortie = SORTIE / f'{nom}.mp3'
        cle = hashlib.sha256(texte.encode('utf-8')).hexdigest()[:16]
        if faits.get(nom) == cle and sortie.exists():
            continue
        fabriquer(texte, sortie)
        faits[nom] = cle
        print(nom, '·', texte)
    FAITS.write_text(json.dumps(dict(sorted(faits.items())), ensure_ascii=False, indent=1) + '\n', encoding='utf-8')


if __name__ == '__main__':
    main()
