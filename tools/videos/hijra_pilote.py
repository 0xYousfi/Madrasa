"""Montage du pilote vidéo de la Hijra (images et clips fal.ai, voix provisoire), décembre 2026.

    python3 tools/videos/hijra_pilote.py [dossier_sortie]

Produit partie1.mp4 (jusqu'à la question), partie2.mp4 (après), et apercu.mp4 (les deux parties
avec la carte de la question au milieu, pour regarder la vidéo d'un trait). 1280×720, 30 i/s.
Les plans fixes sont animés ici (mouvement de caméra lent, sans à-coups) ; les clips viennent de fal.ai.
"""
import subprocess
import sys
from pathlib import Path

import cv2
import numpy as np

RACINE = Path(__file__).resolve().parents[2]
H = RACINE / 'essais' / 'fal' / 'hijra'
IMG, CLIP, VOIX = H / 'images', H / 'clips', H / 'voix'
CLIP0 = RACINE / 'essais' / 'fal' / 'clips'
W, HT, FPS = 1280, 720, 30
POLICE = '/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'

# (type, source, voix, début, fin, durée du plan, mouvement ou texte)
# mouvement : (zoom début, zoom fin, dx début, dx fin, dy début, dy fin) en fraction de l'image
PARTIE1 = [
    ('clip', CLIP0 / 'demenagement--kling-video.mp4', '01', 0, 2.3, 2.6, None),
    ('clip', CLIP / 'p02-maman-porte--kling-video.mp4', '01', 2.3, None, 3.2, None),
    ('fixe', IMG / 'p03-vallee-61.jpg', '02', 0, None, 5.8, (1.12, 1.12, -0.04, 0.04, 0, 0)),
    ('fixe', IMG / 'p04-porte-2.jpg', '03', 0, None, 2.7, (1.0, 1.12, 0, 0, 0, 0)),
    ('fixe', IMG / 'p05-nuit-101.jpg', '04', 0, None, 3.4, (1.05, 1.13, 0, 0, 0.02, -0.01)),
    ('fixe', IMG / 'p06-thawr-23.jpg', '05', 0, None, 3.6, (1.08, 1.16, 0, 0.02, 0.03, -0.02)),
    ('fixe', IMG / 'p07-traces-23.jpg', '06', 0, None, 2.6, (1.12, 1.12, 0.04, -0.04, 0, 0)),
    ('clip', CLIP / 'p08-corniche--minimax.mp4', '07', 0, None, 4.4, None),
    ('fixe', IMG / 'p09-bord-2.jpg', '08', 0, None, 4.8, (1.0, 1.1, 0, 0.02, 0, 0.02)),
]
PARTIE2 = [
    ('fixe', IMG / 'p10-immense-61.jpg', '09', 0, None, 6.4, (1.18, 1.0, 0, 0, 0, 0)),
    ('fixe', IMG / 'p11-apaise-90.jpg', '10', 0, 2.4, 3.4, (1.0, 1.04, 0, 0, 0, 0),
     'Ne t’afflige pas, car Allah est avec nous.|(Coran, 9:40)'),
    ('fixe', IMG / 'p12-enfant-fenetre-31.jpg', '10', 2.4, None, 3.0, (1.0, 1.08, 0, 0, 0, 0)),
    ('clip', CLIP / 'p13-oasis--minimax.mp4', '11', 0, None, 2.4, None),
    ('clip', CLIP0 / 'medine--kling-video.mp4', '12', 0, None, 3.0, None),
    ('clip', CLIP / 'p15-enfant-lit--kling-video.mp4', '13', 0, None, 4.6, None,
     '=Quand Allah est avec moi,|je n’ai rien à craindre.'),
]


def texte_filtre(texte, egal=False):
    if not texte:
        return ''
    if texte.startswith('='):
        egal, texte = True, texte[1:]
    lignes = texte.split('|')
    f = []
    for i, l in enumerate(lignes):
        taille = 46 if (i == 0 or egal) else 30
        y = f'h-{170 - i * 70}'
        l = l.replace(':', r'\:').replace("'", '’')
        f.append(f"drawtext=fontfile={POLICE}:text='{l}':fontsize={taille}:fontcolor=white:"
                 f"x=(w-text_w)/2:y={y}:box=1:boxcolor=0x1F4E8C@0.55:boxborderw=18:"
                 f"alpha='min(1,max(0,(t-0.3)/0.5))'")
    return ',' + ','.join(f)


def audio_args(voix, debut, fin, duree):
    filt = f'atrim=start={debut}' + (f':end={fin}' if fin else '') + \
           f',asetpts=PTS-STARTPTS,adelay=150|150,apad,atrim=end={duree},aformat=sample_rates=44100:channel_layouts=stereo'
    return ['-i', str(VOIX / f'{voix}.mp3')], filt


def plan_fixe(src, mvt, duree, voix, debut, fin, texte, sortie):
    img = cv2.cvtColor(cv2.imread(str(src)), cv2.COLOR_BGR2RGB)
    img = cv2.resize(img, (W, HT), interpolation=cv2.INTER_AREA)
    n = int(round(duree * FPS))
    z0, z1, x0, x1, y0, y1 = mvt
    a_in, a_f = audio_args(voix, debut, fin, duree)
    cmd = ['ffmpeg', '-v', 'error', '-y', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-s', f'{W}x{HT}',
           '-r', str(FPS), '-i', '-', *a_in,
           '-filter_complex', f'[0:v]format=yuv420p{texte_filtre(texte)}[v];[1:a]{a_f}[a]',
           '-map', '[v]', '-map', '[a]', '-c:v', 'libx264', '-preset', 'veryfast', '-crf', '20',
           '-c:a', 'aac', '-b:a', '128k', '-r', str(FPS), str(sortie)]
    p = subprocess.Popen(cmd, stdin=subprocess.PIPE)
    for i in range(n):
        t = i / max(1, n - 1)
        t = t * t * (3 - 2 * t)  # départ et arrivée en douceur
        z = z0 + (z1 - z0) * t
        cx = W / 2 + (x0 + (x1 - x0) * t) * W
        cy = HT / 2 + (y0 + (y1 - y0) * t) * HT
        M = np.float32([[z, 0, W / 2 - z * cx], [0, z, HT / 2 - z * cy]])
        p.stdin.write(cv2.warpAffine(img, M, (W, HT), flags=cv2.INTER_LINEAR,
                                     borderMode=cv2.BORDER_REFLECT).tobytes())
    p.stdin.close()
    if p.wait():
        raise SystemExit(f'échec du plan {src.name}')


def plan_clip(src, duree, voix, debut, fin, texte, sortie):
    a_in, a_f = audio_args(voix, debut, fin, duree)
    v = (f'[0:v]fps={FPS},scale={W}:{HT}:force_original_aspect_ratio=increase,crop={W}:{HT},setsar=1,'
         f'tpad=stop_mode=clone:stop_duration={duree},trim=end={duree},setpts=PTS-STARTPTS,format=yuv420p'
         f'{texte_filtre(texte)}[v]')
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', str(src), *a_in, '-filter_complex', f'{v};[1:a]{a_f}[a]',
                    '-map', '[v]', '-map', '[a]', '-c:v', 'libx264', '-preset', 'veryfast', '-crf', '20',
                    '-c:a', 'aac', '-b:a', '128k', '-r', str(FPS), str(sortie)], check=True)


def carte_question(sortie):
    """Carte de la question (aperçu seulement : dans l'appli, c'est l'écran de question qui la montre)."""
    duree = 7.0
    q = 'Ils sont deux dans la grotte.|Mais qui est avec eux ?'.split('|')
    f = [f"drawtext=fontfile={POLICE}:text='{l}':fontsize=48:fontcolor=0x1F4E8C:x=(w-text_w)/2:y={170 + i * 70}"
         for i, l in enumerate(q)]
    for i, (rep, debut) in enumerate([('Allah', 3.4), ('Les Qouraych', 4.9)]):
        f.append(f"drawtext=fontfile={POLICE}:text='{rep}':fontsize=40:fontcolor=white:x={300 + i * 420}:y=450:"
                 f"box=1:boxcolor=0x1F4E8C:boxborderw=26:enable='gte(t,{debut})'")
    a = ('[1:a]adelay=300|300[q];[2:a]adelay=3400|3400[r1];[3:a]adelay=4900|4900[r2];'
         f'[q][r1][r2]amix=inputs=3:normalize=0,apad,atrim=end={duree},aformat=sample_rates=44100:channel_layouts=stereo[a]')
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'lavfi', '-i', f'color=c=0xE1EEFF:s={W}x{HT}:r={FPS}:d={duree}',
                    '-i', str(VOIX / 'q.mp3'), '-i', str(VOIX / 'q-allah.mp3'), '-i', str(VOIX / 'q-qouraych.mp3'),
                    '-filter_complex', f"[0:v]{','.join(f)},format=yuv420p[v];{a}", '-map', '[v]', '-map', '[a]',
                    '-c:v', 'libx264', '-preset', 'veryfast', '-crf', '20', '-c:a', 'aac', '-b:a', '128k',
                    '-r', str(FPS), str(sortie)], check=True)


def assembler(morceaux, sortie):
    liste = sortie.with_suffix('.txt')
    liste.write_text(''.join(f"file '{m}'\n" for m in morceaux))
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'concat', '-safe', '0', '-i', str(liste),
                    '-c', 'copy', '-movflags', '+faststart', str(sortie)], check=True)
    liste.unlink()


def main():
    out = Path(sys.argv[1] if len(sys.argv) > 1 else '/tmp/hijra_pilote')
    out.mkdir(parents=True, exist_ok=True)
    parties = []
    for nom, plans in (('partie1', PARTIE1), ('partie2', PARTIE2)):
        morceaux = []
        for i, pl in enumerate(plans):
            typ, src, voix, debut, fin, duree, mvt, *reste = pl
            texte = reste[0] if reste else None
            m = out / f'{nom}-{i:02d}.mp4'
            if typ == 'fixe':
                plan_fixe(src, mvt, duree, voix, debut, fin, texte, m)
            else:
                plan_clip(src, duree, voix, debut, fin, texte if typ == 'clip' else None, m)
            morceaux.append(m)
        assembler(morceaux, out / f'{nom}.mp4')
        parties.append(out / f'{nom}.mp4')
    carte_question(out / 'question.mp4')
    assembler([parties[0], out / 'question.mp4', parties[1]], out / 'apercu.mp4')
    print('\n'.join(str(p) for p in [*parties, out / 'apercu.mp4']))


if __name__ == '__main__':
    main()
