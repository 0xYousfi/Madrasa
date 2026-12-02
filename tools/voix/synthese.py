#!/usr/bin/env python3
"""Fabrique la voix du narrateur pour chaque fichier tools/voix/<video>.json, avec Piper
(synthèse vocale libre, voix française). Lancé par GitHub Actions (.github/workflows/voix.yml).

« dit » est un texte français, ou une liste de morceaux :
- ["fr", texte] : dit par la voix française ;
- ["enreg", nom, texte de secours] : mot arabe enregistré par une vraie voix,
  dans tools/voix/enregistrements/<nom>.wav.
Si un enregistrement manque, toute la phrase est dite d'un seul tenant par la voix française
(avec les textes de secours), pour garder une intonation naturelle.
Sortie : tools/voix/sortie/<video>/<id>.wav.

Seules les répliques nouvelles ou modifiées sont refaites (la voix de synthèse change un peu
à chaque passage, et une vidéo déjà montée doit garder sa voix) : tools/voix/sortie/<video>/textes.json
garde, pour chaque réplique, le texte dit et les enregistrements utilisés.
« python3 synthese.py voix.onnx --marquer » note l'état actuel sans rien refaire.
"""
import json
import pathlib
import subprocess
import sys
import tempfile
import wave

import numpy as np

ROOT = pathlib.Path(__file__).resolve().parent
ENREG = ROOT / 'enregistrements'
MODELE = sys.argv[1]
MARQUER = '--marquer' in sys.argv[2:]
LENTEUR = '1.15'     # un peu plus lent que la normale, pour les enfants
TAUX = 22050
PAUSE = 0.12         # petit silence autour d'un mot enregistré


def lire(chemin):
    """Lit un wav et le ramène en mono 16 bits à TAUX Hz."""
    with wave.open(str(chemin)) as w:
        taux, canaux, larg = w.getframerate(), w.getnchannels(), w.getsampwidth()
        brut = w.readframes(w.getnframes())
    dt = {1: np.uint8, 2: np.int16, 4: np.int32}[larg]
    x = np.frombuffer(brut, dtype=dt).astype(np.float32)
    if larg == 1:
        x = (x - 128) * 256
    elif larg == 4:
        x = x / 65536
    if canaux > 1:
        x = x.reshape(-1, canaux).mean(axis=1)
    if taux != TAUX and len(x):
        n = int(round(len(x) * TAUX / taux))
        x = np.interp(np.linspace(0, len(x) - 1, n), np.arange(len(x)), x)
    return np.clip(x, -32768, 32767).astype(np.int16)


def dire(texte, sortie):
    texte = texte.replace('…', ',').strip(' ,')
    subprocess.run(['piper', '--model', MODELE, '--length_scale', LENTEUR, '--sentence_silence', '0.4',
                    '--output_file', str(sortie)], input=texte.encode('utf-8'), check=True)


def ecrire(parts, sortie):
    with wave.open(str(sortie), 'wb') as out:
        out.setnchannels(1)
        out.setsampwidth(2)
        out.setframerate(TAUX)
        out.writeframes(np.concatenate(parts).tobytes())


def phrase(segs, tmp, nom):
    """Fabrique un morceau de phrase (sans verset récité) : wav mono à TAUX Hz."""
    enregs = [s for s in segs if s[0] == 'enreg']
    complet = all((ENREG / f'{s[1]}.wav').exists() for s in enregs)
    if not enregs or not complet:
        texte = ' '.join(s[1] if s[0] == 'fr' else s[2] for s in segs)
        for a, b in ((' .', '.'), (' ,', ','), (' …', '…'), (' !', ' !'), ("' ", "'")):
            texte = texte.replace(a, b)
        if not texte.strip(' .,…!?'):
            return None
        m = pathlib.Path(tmp) / f'{nom}.wav'
        dire(texte, m)
        return lire(m)
    silence = np.zeros(int(TAUX * PAUSE), dtype=np.int16)
    parts = []
    for k, s in enumerate(segs):
        if s[0] == 'fr':
            if not s[1].strip(' .,…!?'):
                continue
            m = pathlib.Path(tmp) / f'{nom}_{k}.wav'
            dire(s[1], m)
            parts.append(lire(m))
        else:
            parts += [silence, lire(ENREG / f'{s[1]}.wav'), silence]
    return np.concatenate(parts) if parts else None


for f in sorted(ROOT.glob('*.json')):
    d = json.loads(f.read_text(encoding='utf-8'))
    out = ROOT / 'sortie' / d['video']
    out.mkdir(parents=True, exist_ok=True)
    fait_p = out / 'textes.json'
    fait = json.loads(fait_p.read_text(encoding='utf-8')) if fait_p.exists() else {}
    for r in d['repliques']:
        segs = r['dit'] if isinstance(r['dit'], list) else [['fr', r['dit']]]
        cle = json.dumps([segs, sorted({s[1] for s in segs if s[0] == 'enreg' and (ENREG / f'{s[1]}.wav').exists()})],
                         ensure_ascii=False)
        if MARQUER or (fait.get(r['id']) == cle and list(out.glob(f"{r['id']}*.wav"))):
            fait[r['id']] = cle
            continue
        for vieux in out.glob(f"{r['id']}.wav"):
            vieux.unlink()
        for vieux in out.glob(f"{r['id']}_?.wav"):
            vieux.unlink()
        # Un verset récité (« coran ») coupe la phrase en morceaux : <id>_a.wav, <id>_b.wav…
        # Le montage de la vidéo place le verset entre eux.
        morceaux, cur = [], []
        for s in segs:
            if s[0] == 'coran':
                morceaux.append(cur)
                cur = []
            else:
                cur.append(s)
        morceaux.append(cur)
        with tempfile.TemporaryDirectory() as tmp:
            if len(morceaux) == 1:
                x = phrase(morceaux[0], tmp, 'p')
                ecrire([x], out / f"{r['id']}.wav")
            else:
                for k, m in enumerate(morceaux):
                    x = phrase(m, tmp, f'p{k}') if m else None
                    if x is not None:
                        ecrire([x], out / f"{r['id']}_{'abcdef'[k]}.wav")
        fait[r['id']] = cle
        print(out.name, r['id'])
    fait_p.write_text(json.dumps(fait, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')
