"""Montage du pilote vidéo de la Hijra (images et clips fal.ai, voix provisoire), décembre 2026.

    python3 tools/videos/hijra_pilote.py [dossier_sortie]

Produit partie1.mp4 (jusqu'à la question), partie2.mp4 (après), puis la vidéo unique de l'appli
sira-hijra-v2.mp4 (les deux parties bout à bout), son affiche sira-hijra-v2.jpg et l'image figée de la
question sira-hijra-v2-pause.jpg (la dernière image de la partie 1). 1280×720, 30 i/s.
La question n'est plus dessinée dans la vidéo : l'appli la pose sur l'image figée, à la fin de la
partie 1 (`pause_question.t` dans assets/lessons/sira-hijra.json : la durée de partie1.mp4).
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


# Les répliques coupées en deux plans : la coupure tombe dans le silence le plus proche de l'endroit
# prévu (mis à l'échelle de la durée de la voix), pour que toute nouvelle voix se coupe au bon mot.
# (coupure prévue, durée de la voix pour laquelle elle a été choisie)
COUPURES = {'01': (2.3, 4.963), '10': (2.4, 4.833)}


def duree_audio(f):
    return float(subprocess.run(['ffprobe', '-v', '0', '-show_entries', 'format=duration', '-of', 'csv=p=0', str(f)],
                                capture_output=True, text=True).stdout.strip())


def coupure(voix):
    prevue, ancienne = COUPURES[voix]
    f = VOIX / f'{voix}.mp3'
    cible = prevue * duree_audio(f) / ancienne
    log = subprocess.run(['ffmpeg', '-v', 'info', '-i', str(f), '-af', 'silencedetect=n=-35dB:d=0.18', '-f', 'null', '-'],
                         capture_output=True, text=True).stderr
    debuts = [float(x.split('silence_start: ')[1].split()[0]) for x in log.splitlines() if 'silence_start' in x]
    fins = [float(x.split('silence_end: ')[1].split()[0]) for x in log.splitlines() if 'silence_end' in x]
    milieux = [(a + b) / 2 for a, b in zip(debuts, fins)]
    return round(min(milieux, key=lambda m: abs(m - cible)), 2) if milieux else round(cible, 2)


def preparer(plans):
    """Remplace les coupures prévues par les vraies, et allonge un plan si sa voix est plus longue."""
    sortie = []
    for typ, src, voix, debut, fin, duree, mvt, *reste in plans:
        if voix in COUPURES:
            c = coupure(voix)
            debut = c if debut else 0
            fin = c if fin else None
        longueur = (fin if fin else duree_audio(VOIX / f'{voix}.mp3')) - debut
        duree = round(max(duree, longueur + 0.15 + 0.4), 2)
        sortie.append((typ, src, voix, debut, fin, duree, mvt, *reste))
    return sortie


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
    for nom, plans in (('partie1', preparer(PARTIE1)), ('partie2', preparer(PARTIE2))):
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
    video = out / 'sira-hijra-v2.mp4'
    brut = out / 'complet.mp4'
    assembler(parties, brut)
    # Une vidéo de l'appli pèse au plus 4 Mo (test/identifiants_test.dart) : débit plafonné.
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', str(brut), '-c:v', 'libx264', '-preset', 'slow', '-crf', '24',
                    '-maxrate', '420k', '-bufsize', '840k', '-pix_fmt', 'yuv420p', '-c:a', 'aac', '-b:a', '80k',
                    '-movflags', '+faststart', str(video)], check=True)
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-sseof', '-0.05', '-i', str(parties[0]), '-frames:v', '1',
                    '-q:v', '3', str(out / 'sira-hijra-v2-pause.jpg')], check=True)
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-ss', '4', '-i', str(parties[0]), '-frames:v', '1',
                    '-q:v', '4', str(out / 'sira-hijra-v2.jpg')], check=True)
    duree = subprocess.run(['ffprobe', '-v', '0', '-show_entries', 'format=duration', '-of', 'csv=p=0',
                            str(parties[0])], capture_output=True, text=True).stdout.strip()
    print(f'pause_question.t = {float(duree):.2f} (durée de la partie 1)')
    print('\n'.join(str(p) for p in [*parties, video]))


if __name__ == '__main__':
    main()
