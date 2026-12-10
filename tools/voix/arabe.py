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

Les questions écrites à la main (assets/arabe/questions.json) ont aussi leur voix : arabe/q/<id>*.mp3.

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


NOMBRES = ['aucun', 'un', 'deux', 'trois']
HARAKAT = re.compile('[\u064B-\u0652\u0670]')


def parlable(texte, lettres, mots):
    """Le texte d'une question, dit par la voix française : une lettre arabe devient son nom
    (ب → « ba »), une syllabe devient son son (بِ → « bi »), un mot connu devient ce qu'on entend,
    et l'article ال seul devient « alif-lam »."""
    par_lettre = {l['lettre']: l for l in lettres}
    par_lettre.update({'أ': par_lettre['ا'], 'إ': par_lettre['ا']})
    par_mot = {m['mot']: m['dit'] for m in mots}

    def un(m):
        t = m.group(0)
        if t in par_mot:
            return par_mot[t]
        nu = HARAKAT.sub('', t)
        if nu in ('ال', 'ٱل'):
            return 'alif-lam'  # l'article seul : sans cela, la voix le saute (recette du 10 décembre 2026)
        if len(nu) == 1 and nu in par_lettre:
            l = par_lettre[nu]
            for v, sig in (('a', '\u064e'), ('i', '\u0650'), ('u', '\u064f')):
                if sig in t:
                    return l['dit'][v]
            return l['nom']
        return ''
    texte = re.sub('[\u0600-\u06FF]+', un, texte)
    return re.sub(r'\s+', ' ', texte).replace(' ,', ',').replace(' .', '.').strip()


def main():
    data = json.loads((ROOT / 'assets' / 'arabe' / 'lettres.json').read_text(encoding='utf-8'))
    mots = json.loads((ROOT / 'assets' / 'arabe' / 'mots.json').read_text(encoding='utf-8'))['mots']
    questions = json.loads((ROOT / 'assets' / 'arabe' / 'questions.json').read_text(encoding='utf-8'))['questions']
    a_faire = {}
    for l in data['lettres']:
        a_faire[f"lettre-{l['id']}"] = l['nom'] + '.'
        for v, dit in l['dit'].items():
            a_faire[f"syl-{l['id']}-{v}"] = dit + '.'
        pts = 'sans point' if l['points'] == 0 else f"avec {NOMBRES[l['points']]} point{'s' if l['points'] > 1 else ''} {l['ou']}"
        a_faire[f"devinette-{l['id']}"] = f"Je suis {l['forme']}, {pts}. Qui suis-je ?"
    for m in mots:
        a_faire[f"mot-{slug(m['dit'])}"] = m['dit'] + '.'
        a_faire[f"sens-{slug(m['dit'])}"] = m['sens'][0].upper() + m['sens'][1:] + '.'
    # Les questions écrites à la main : la question, les choix en lettres latines, les retours.
    for q in questions:
        dire = lambda t: parlable(t, data['lettres'], mots)
        a_faire[f"q/{q['id']}"] = dire(q['prompt'])
        for i, c in enumerate(q['choix']):
            if not re.search('[\u0600-\u06FF]', c):
                a_faire[f"q/{q['id']}-c{i}"] = dire(c) + '.'
        ex = dire(q['explication'])
        a_faire[f"q/{q['id']}-bon"] = ex[0].upper() + ex[1:]
        a_faire[f"q/{q['id']}-faux"] = 'Regarde bien : ' + ex
    faits = json.loads(FAITS.read_text(encoding='utf-8')) if FAITS.exists() else {}
    SORTIE.mkdir(parents=True, exist_ok=True)
    for nom, texte in a_faire.items():
        sortie = SORTIE / f'{nom}.mp3'
        sortie.parent.mkdir(parents=True, exist_ok=True)
        cle = hashlib.sha256(texte.encode('utf-8')).hexdigest()[:16]
        if faits.get(nom) == cle and sortie.exists():
            continue
        fabriquer(texte, sortie)
        faits[nom] = cle
        print(nom, '·', texte)
    FAITS.write_text(json.dumps(dict(sorted(faits.items())), ensure_ascii=False, indent=1) + '\n', encoding='utf-8')


if __name__ == '__main__':
    main()
