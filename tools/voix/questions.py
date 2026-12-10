#!/usr/bin/env python3
"""Fabrique les petites voix de l'appli, hors vidéos (Piper, voix française libre) :
- pour chaque leçon : la question (<id>-q), chaque réponse proposée (<id>-c1…) et le retour
  de chaque réponse (<id>-r1…) ;
- des encouragements, joués après une bonne réponse (bravo-1…) ;
- le texte de chaque chapitre du chemin (chapitre-<niveau>).
Sortie : medias/audio/questions/*.mp3 (servi par Cloudflare R2, dossier audio/questions/)
et assets/audio/chapitres/*.mp3 (embarqué, mono, léger).

Prononciation : ﷺ est dit en entier ; l'écriture arabe est retirée (la voix française la
dirait mal) ; les noms arabes sont dits avec le « texte de secours » des voix des vidéos
(tools/voix/<vidéo>.json), par exemple Maryam → « Mariam ».
Seuls les textes nouveaux ou modifiés sont refaits (tools/voix/sortie/questions_faits.json).

Usage : python3 tools/voix/questions.py voix.onnx
Quand les vraies voix seront enregistrées, il suffira de remplacer les mp3 (mêmes noms)."""
import difflib
import hashlib
import json
import pathlib
import re
import subprocess
import sys
import tempfile

ROOT = pathlib.Path(__file__).resolve().parents[2]
VOIX = ROOT / 'tools' / 'voix'
SORTIE_Q = ROOT / 'medias' / 'audio' / 'questions'
SORTIE_C = ROOT / 'assets' / 'audio' / 'chapitres'
FAITS = VOIX / 'sortie' / 'questions_faits.json'
MODELE = sys.argv[1]
LENTEUR = '1.12'

ENCOURAGEMENTS = [
    'Bravo, continue comme ça !',
    'Super, tu as bien écouté !',
    'Excellent, machallah !',
    'Bien joué, tu as tout compris !',
    'Génial, c\'est la bonne réponse !',
    'Bravo ! Tu apprends un peu plus à chaque leçon.',
]
ARABE = re.compile(r'[؀-ۿݐ-ݿﭐ-﷿ﹰ-﻿]+')
HARAKAT = re.compile('[ً-ٰٟ]')
SAW = 'salla Llahou alayhi wa sallam'
LETTRES = dict(zip('ابتثجحخدذرزسشصضطظعغفقكلمنهويأ',
                   ['alif', 'ba', 'ta', 'tha', 'jim', 'ha', 'kha', 'dal', 'dhal', 'ra', 'zay', 'sine', 'chine', 'sad',
                    'dad', 'ta', 'dha', 'ayn', 'ghayn', 'fa', 'qaf', 'kaf', 'lam', 'mim', 'noun', 'ha', 'waw', 'ya',
                    'alif']))
# Mots arabes écrits sans leur transcription à côté.
MOTS_AR = {'ك ت ب': 'ka, ta, ba', 'خبز': 'khoubz', 'جلس': 'jalassa', 'ذهب': 'dhahaba', 'كتب': 'kataba', 'رب': 'rabbi'}
# Dans une question, ne pas souffler la réponse.
MOTS_AR_QUESTION = {'بِ': 'cette lettre'}


def prononciations():
    """Les mots écrits → texte de secours, d'après les voix des vidéos."""
    mots = {}
    for f in VOIX.glob('*.json'):
        if f.name == FAITS.name:
            continue
        try:
            d = json.loads(f.read_text(encoding='utf-8'))
        except (ValueError, OSError):
            continue
        for r in d.get('repliques', []):
            segs, ecrit = r.get('dit'), r.get('ecrit', '')
            if not isinstance(segs, list):
                continue
            # Le mot écrit d'un enregistrement est le texte entre les morceaux français voisins.
            pos = 0
            for k, s in enumerate(segs):
                if s[0] == 'fr':
                    i = ecrit.find(s[1], pos)
                    if i >= 0:
                        pos = i + len(s[1])
                elif s[0] == 'enreg' and s[1] != 'saw':
                    suite = next((t[1] for t in segs[k + 1:] if t[0] == 'fr'), None)
                    fin = ecrit.find(suite, pos) if suite else len(ecrit)
                    mot = ecrit[pos:fin if fin >= 0 else len(ecrit)].strip(' ,.:;!?«»"')
                    proche = difflib.SequenceMatcher(None, mot.lower(), s[2].lower()).ratio() > 0.5
                    if mot and len(mot.split()) <= 4 and proche and not ARABE.search(mot) and mot != s[2]:
                        mots.setdefault(mot, s[2])
                    if fin >= 0:
                        pos = fin
    return dict(sorted(mots.items(), key=lambda kv: -len(kv[0])))


def arabe_dit(m, question):
    """Un mot arabe : retiré si sa transcription suit entre parenthèses, sinon dit
    (le nom de la lettre, ou un mot connu)."""
    nu = HARAKAT.sub('', m.group(0))
    if question and m.group(0) in MOTS_AR_QUESTION:
        return MOTS_AR_QUESTION[m.group(0)]
    if re.match(r'\s*\(', m.string[m.end():]):
        return ''
    if nu in MOTS_AR:
        return MOTS_AR[nu]
    if len(nu) == 1 and nu in LETTRES:
        return LETTRES[nu]
    return ''


def parlable(texte, mots, arabe=True, question=False):
    t = texte.replace('**', '').replace('«', '').replace('»', '')
    t = t.replace('ﷺ', f', {SAW},')
    t = re.sub(r'\([^)]*[؀-ۿ][^)]*\)', '', t)
    t = re.sub('[؀-ۿ]+(?: [؀-ۿ]+)*',
               (lambda m: arabe_dit(m, question)) if arabe else '', t)
    t = ARABE.sub('', t)
    for mot, dit in mots.items():
        t = re.sub(rf'(?<![\w\'’]){re.escape(mot)}(?![\w])', dit, t)
    t = re.sub(r'\s+([,.;:!?…])', r'\1', t)
    t = re.sub(r',\s*([,.!?])', r'\1', t)
    t = re.sub(r'^[\s,.:;]+', '', t)
    return re.sub(r'\s+', ' ', t).strip()


def fabriquer(texte, sortie):
    with tempfile.TemporaryDirectory() as tmp:
        wav = pathlib.Path(tmp) / 'v.wav'
        subprocess.run(['piper', '--model', MODELE, '--length_scale', LENTEUR, '--sentence_silence', '0.3',
                        '--output_file', str(wav)], input=texte.encode('utf-8'), check=True,
                       stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', str(wav), '-af',
                        'silenceremove=start_periods=1:start_threshold=-50dB,areverse,'
                        'silenceremove=start_periods=1:start_threshold=-50dB,areverse,adelay=120',
                        '-ac', '1', '-ar', '22050', '-b:a', '24k', str(sortie)], check=True)


def main():
    mots = prononciations()
    faits = json.loads(FAITS.read_text(encoding='utf-8')) if FAITS.exists() else {}
    a_faire = {}
    for f in sorted((ROOT / 'assets' / 'lessons').glob('*.json')):
        if f.name == 'index.json':
            continue
        d = json.loads(f.read_text(encoding='utf-8'))
        q = d['question']
        a_faire[f"questions/{d['id']}-q"] = (q['prompt'], dict(question=True))
        for i, c in enumerate(q['choices'], 1):
            # Une réponse écrite en arabe n'est pas lue : ce serait souffler la lecture.
            a_faire[f"questions/{d['id']}-c{i}"] = (c['text'], dict(arabe=False))
            a_faire[f"questions/{d['id']}-r{i}"] = (c['feedback'], {})
        # Les questions de révision (« Je me souviens ») : <id>-v<rang>-…
        for r, rq in enumerate(d.get('revision', []), 1):
            base = f"questions/{d['id']}-v{r}"
            if rq['type'] == 'vrai_faux':
                a_faire[f'{base}-q'] = ('Vrai ou faux ? ' + rq['prompt'], dict(question=True))
                a_faire[f'{base}-r'] = (rq['feedback'], {})
            elif rq['type'] == 'ordre':
                # Des cartes à toucher dans l'ordre : la consigne, chaque étape, l'explication.
                a_faire[f'{base}-q'] = (rq['prompt'], dict(question=True))
                a_faire[f'{base}-r'] = (rq['feedback'], {})
                for i, e in enumerate(rq['etapes'], 1):
                    a_faire[f'{base}-e{i}'] = (e, dict(arabe=False))
            else:
                a_faire[f'{base}-q'] = (rq['prompt'], dict(question=True))
                for i, c in enumerate(rq['choices'], 1):
                    a_faire[f'{base}-c{i}'] = (c['text'], dict(arabe=False))
                    a_faire[f'{base}-r{i}'] = (c['feedback'], {})
    # Les voix communes de la révision.
    a_faire['questions/vrai'] = 'Vrai'
    a_faire['questions/faux'] = 'Faux'
    a_faire['questions/ecoute-q'] = 'Écoute bien : de quelle sourate vient ce verset ?'
    a_faire['questions/ordre-q'] = ("Remets ces moments dans l'ordre : touche d'abord celui qui est arrivé "
                                    "en premier, puis le suivant.")
    a_faire['questions/ordre-pas-encore'] = "Pas encore ! Lequel est arrivé avant ?"
    for f in sorted((ROOT / 'assets' / 'quran').glob('*.json')):
        if not f.stem.isdigit():
            continue
        nom = json.loads(f.read_text(encoding='utf-8'))['name']
        a_faire[f'questions/sourate-{f.stem}'] = f'Sourate {nom}'
        a_faire[f'questions/sourate-{f.stem}-c-etait'] = f"C'était la sourate {nom}."
    frise = json.loads((ROOT / 'assets' / 'frise.json').read_text(encoding='utf-8'))
    for recit in frise['recits']:
        for e in recit['episodes']:
            a_faire[f"questions/frise-{e['id']}"] = e['titre']
    for i, e in enumerate(ENCOURAGEMENTS, 1):
        a_faire[f'questions/bravo-{i}'] = e
    # Les ateliers d'arabe (lib/models/atelier.dart) : les consignes et les retours.
    a_faire.update({
        'questions/atelier-ecoute-lettre': 'Écoute, et touche la bonne lettre.',
        'questions/atelier-ecoute-syllabe': 'Écoute, et touche ce que tu entends.',
        'questions/atelier-jumelles': 'Touche la lettre…',
        'questions/atelier-lire': 'Comment se lit cette syllabe ?',
        'questions/atelier-debut': 'Quel mot commence par cette lettre ? Regarde à droite.',
        'questions/atelier-place': 'Où est cette lettre dans le mot ?',
        'questions/atelier-au-debut': 'Au début.',
        'questions/atelier-au-milieu': 'Au milieu.',
        'questions/atelier-a-la-fin': 'À la fin.',
        'questions/atelier-ordre': "Dans l'alphabet, quelle lettre vient juste après ?",
        'questions/atelier-sens': 'Écoute ce mot. Que veut-il dire ?',
        'questions/atelier-n-0': 'Aucun.', 'questions/atelier-n-1': 'Un.',
        'questions/atelier-n-2': 'Deux.', 'questions/atelier-n-3': 'Trois.',
        'questions/atelier-points': 'Combien de points a cette lettre ?',
        'questions/atelier-ou-points': 'Où sont les points de cette lettre ?',
        'questions/atelier-dessus': 'Dessus.', 'questions/atelier-dessous': 'Dessous.',
        'questions/atelier-nom': "Comment s'appelle cette lettre ?",
        'questions/atelier-devinette': 'Devinette !',
        'questions/atelier-vrai': 'Vrai.', 'questions/atelier-faux': 'Faux.',
        'questions/atelier-vf-points-0': "… n'a aucun point. Vrai ou faux ?",
        'questions/atelier-vf-points-1': '… a un point. Vrai ou faux ?',
        'questions/atelier-vf-points-2': '… a deux points. Vrai ou faux ?',
        'questions/atelier-vf-points-3': '… a trois points. Vrai ou faux ?',
        'questions/atelier-vf-dessus-1': '… a son point dessus. Vrai ou faux ?',
        'questions/atelier-vf-dessus-n': '… a ses points dessus. Vrai ou faux ?',
        'questions/atelier-vf-dessous-1': '… a son point dessous. Vrai ou faux ?',
        'questions/atelier-vf-dessous-n': '… a ses points dessous. Vrai ou faux ?',
        'questions/atelier-intrus': "Laquelle n'est pas de la même famille ?",
        'questions/atelier-signe': 'Quel petit signe vois-tu sur cette lettre ?',
        'questions/atelier-fatha': 'La fatha.', 'questions/atelier-kasra': 'La kasra.',
        'questions/atelier-damma': 'La damma.',
        'questions/atelier-son-debut': 'Écoute ce mot. Par quelle lettre commence-t-il ?',
        'questions/atelier-lire-mot': 'Comment se lit ce mot ?',
        'questions/atelier-regarde': "Regarde bien, et écoute : c'était…",
        'questions/atelier-reussi': 'Bravo ! Atelier réussi. Ton arabe grandit !',
        'questions/atelier-encore': "Presque ! On recommence, avec d'autres exercices ?",
        'questions/atelier-trace': 'Trace la lettre avec ton doigt. Commence à droite ! La lettre…',
        'questions/atelier-trace-bravo': 'Bravo, belle lettre !',
        'questions/atelier-trace-encore': 'Encore un petit bout ! Suis bien la lettre grise.',
        'questions/atelier-trace-syllabe': 'Écris la syllabe avec ton doigt, avec son petit signe. Commence à droite !',
        'questions/atelier-trace-mot': 'Écris le mot avec ton doigt, par-dessus le modèle. Commence à droite ! Le mot…',
        'questions/atelier-copie': 'Regarde bien le mot, puis recopie-le dans le cadre. Commence à droite ! Le mot…',
        'questions/atelier-copie-lettre': 'Regarde bien la lettre, puis recopie-la dans le cadre. La lettre…',
        'questions/atelier-copie-syllabe': 'Regarde bien la syllabe, puis recopie-la dans le cadre, avec son petit signe.',
        'questions/atelier-je-dis': 'Je dis ! Écoute bien, puis dis-le à ton tour, en touchant le micro.',
        'questions/atelier-je-dis-toi': 'Écoute ta voix…',
        'questions/atelier-je-dis-modele': 'Et maintenant, le modèle :',
        'questions/atelier-dictee': 'Dictée ! Écoute bien le mot, puis écris-le dans le cadre, sans modèle.',
        # Les notions des niveaux 4 et 5 (lib/models/atelier/notions.dart).
        'questions/atelier-forme-place': 'Cette forme de la lettre, où la trouve-t-on dans un mot ?',
        'questions/atelier-forme-debut': "Au début d'un mot, comment s'écrit la lettre…",
        'questions/atelier-forme-milieu': "Au milieu d'un mot, comment s'écrit la lettre…",
        'questions/atelier-forme-fin': "À la fin d'un mot, comment s'écrit la lettre…",
        'questions/atelier-forme-lettre': 'Quelle lettre se cache dans cette forme ?',
        'questions/atelier-soukoun-chadda': 'Dans ce mot, vois-tu un soukoun ou une chadda ?',
        'questions/atelier-un-soukoun': 'Un soukoun.',
        'questions/atelier-une-chadda': 'Une chadda.',
        'questions/atelier-qui-soukoun': 'Dans ce mot, quelle lettre porte le soukoun ?',
        'questions/atelier-qui-chadda': 'Dans ce mot, quelle lettre porte la chadda ?',
        'questions/atelier-qui-allonge': 'Dans ce mot, quelle lettre allonge le son ?',
        'questions/atelier-longue': 'Touche la syllabe avec une voyelle longue.',
        'questions/atelier-courte': 'Touche la syllabe avec une voyelle courte.',
    })
    # Les trésors (assets/tresors.json) : l'annonce, et comment le trouver.
    for t in json.loads((ROOT / 'assets' / 'tresors.json').read_text(encoding='utf-8'))['tresors']:
        a_faire[f"questions/tresor-{t['id']}"] = f"Tu as trouvé un trésor : {t['fr']} !"
        a_faire[f"questions/tresor-{t['id']}-comment"] = t['comment']
    path = json.loads((ROOT / 'assets' / 'path.json').read_text(encoding='utf-8'))
    for n, lv in enumerate(path['levels'], 1):
        ch = lv.get('chapter')
        if ch:
            a_faire[f"chapitres/chapitre-{lv['id']}"] = f"Chapitre {n} : {ch['title']}. {ch['text']}"
    SORTIE_Q.mkdir(parents=True, exist_ok=True)
    SORTIE_C.mkdir(parents=True, exist_ok=True)
    gardes = set()
    for nom, ecrit in a_faire.items():
        ecrit, opts = ecrit if isinstance(ecrit, tuple) else (ecrit, {})
        texte = parlable(ecrit, mots, **opts)
        sortie = (SORTIE_Q if nom.startswith('questions/') else SORTIE_C) / f"{nom.split('/', 1)[1]}.mp3"
        if len(re.sub(r'[\W_]', '', texte)) < 2:
            # Réponse écrite seulement en arabe : pas de voix (le retour l'explique).
            sortie.unlink(missing_ok=True)
            faits.pop(nom, None)
            continue
        gardes.add(nom)
        cle = hashlib.sha256(texte.encode('utf-8')).hexdigest()[:16]
        if faits.get(nom) == cle and sortie.exists():
            continue
        fabriquer(texte, sortie)
        faits[nom] = cle
        print(nom, '·', texte)
    # Les voix d'une réponse ou d'une leçon retirée s'en vont aussi.
    for dossier, prefixe in ((SORTIE_Q, 'questions'), (SORTIE_C, 'chapitres')):
        for f in dossier.glob('*.mp3'):
            if f'{prefixe}/{f.stem}' not in gardes:
                f.unlink()
                faits.pop(f'{prefixe}/{f.stem}', None)
    FAITS.write_text(json.dumps(dict(sorted(faits.items())), ensure_ascii=False, indent=1) + '\n', encoding='utf-8')


if __name__ == '__main__':
    main()
