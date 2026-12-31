"""Nouh et l'arche en film vivant, racontée par le narrateur seul (voix n° 10), avec le jeu au milieu.

    python3 tools/videos/coran_nouh.py [dossier_sortie]

Storyboard : docs/conception/pilote-video/coran-nouh-arche.md (texte relu par l'agent Sources). La vidéo s'arrête
après « … un couple de chaque espèce » : c'est là que le jeu « Deux par deux » s'ouvre (`pause_jeu`). Nouh n'est
jamais montré ; l'eau est calme. Les animaux qui montent la rampe sont ceux du jeu (assets/jeux/arche/).
Produit coran-nouh-arche-v3.mp4 (≤ 4 Mo), son affiche et l'instant de la pause.
"""
import json
import random
import subprocess
import sys
from pathlib import Path

import cv2
import numpy as np
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
import coran_al_fatiha_pilote as k  # noqa: E402
from hijra_pilote import assembler, duree_audio  # noqa: E402

RACINE = Path(__file__).resolve().parents[2]
N = RACINE / 'essais' / 'fal' / 'nouh'
V3 = RACINE / 'essais' / 'fal' / 'nouh-v3'
IMG, CLIP = N / 'images', N / 'clips'
JEU = RACINE / 'assets' / 'jeux' / 'arche'
SERRE = ('silenceremove=start_periods=1:start_threshold=-40dB:stop_periods=-1:stop_duration=0.3:'
         'stop_threshold=-40dB:stop_silence=0.25,atempo=1.07')


def pluie(src, sortie, arrivee=1.5):
    """Une pluie douce dessinée par-dessus le clip (fines gouttes claires), et le ciel un peu plus gris."""
    lec = cv2.VideoCapture(str(src))
    fps = lec.get(cv2.CAP_PROP_FPS) or 24
    ok, im = lec.read()
    h, w = im.shape[:2]
    rnd = random.Random(3)
    gouttes = [[rnd.uniform(0, w), rnd.uniform(0, h), rnd.uniform(14, 26)] for _ in range(260)]
    tmp = sortie.with_suffix('.brut.mp4')
    ecr = cv2.VideoWriter(str(tmp), cv2.VideoWriter_fourcc(*'mp4v'), fps, (w, h))
    i = 0
    while ok:
        a = min(1.0, i / (fps * arrivee)) if arrivee else 1.0  # la pluie arrive en 1,5 s (ou est déjà là)
        gris = cv2.addWeighted(im, 1 - 0.18 * a, np.full_like(im, 150), 0.18 * a, 0)
        calque = np.zeros_like(im)
        for g in gouttes:
            g[1] = (g[1] + g[2] * 1.6) % h
            g[0] = (g[0] + g[2] * 0.15) % w
            cv2.line(calque, (int(g[0]), int(g[1])), (int(g[0] + g[2] * 0.1), int(g[1] + g[2])), (235, 235, 240), 1,
                     cv2.LINE_AA)
        ecr.write(cv2.addWeighted(gris, 1, calque, 0.55 * a, 0))
        ok, im = lec.read()
        i += 1
    ecr.release()
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', str(tmp), '-c:v', 'libx264', '-preset', 'veryfast', '-crf', '18',
                    '-pix_fmt', 'yuv420p', str(sortie)], check=True)
    return sortie


def boucle(sortie, periode=5.2, duree=6.2):
    """Le passage qui tourne en boucle sous le jeu : le décor du jeu (la même image, sans mouvement de caméra),
    un peu gris, et la même pluie douce. Chaque goutte revient à sa place au bout de [periode] secondes : la boucle
    ne se voit pas. Une seconde de plus après la boucle, pour que le lecteur web ait le temps de revenir au début."""
    decor = cv2.resize(cv2.imread(str(JEU / 'decor.jpg')), (k.W, k.HT))
    h, w = k.HT, k.W
    gris = cv2.addWeighted(decor, 0.82, np.full_like(decor, 150), 0.18, 0)
    rnd = random.Random(3)
    n_per = int(round(periode * 30))
    gouttes = []
    for _ in range(260):
        long_ = rnd.uniform(14, 26)
        tours_y = max(1, round(long_ * 1.6 * 30 / 24 * n_per / h))   # tours entiers pendant la période
        tours_x = round(long_ * 0.15 * 30 / 24 * n_per / w)
        gouttes.append((rnd.uniform(0, w), rnd.uniform(0, h), long_, tours_x * w / n_per, tours_y * h / n_per))
    p = subprocess.Popen(['ffmpeg', '-v', 'error', '-y', '-f', 'rawvideo', '-pix_fmt', 'bgr24', '-s', f'{w}x{h}', '-r',
                          '30', '-i', '-', '-c:v', 'libx264', '-preset', 'veryfast', '-crf', '18', '-pix_fmt', 'yuv420p',
                          str(sortie)], stdin=subprocess.PIPE)
    for i in range(int(round(duree * 30))):
        calque = np.zeros_like(decor)
        for x0, y0, lg, vx, vy in gouttes:
            x, y = (x0 + vx * i) % w, (y0 + vy * i) % h
            cv2.line(calque, (int(x), int(y)), (int(x + lg * 0.1), int(y + lg)), (235, 235, 240), 1, cv2.LINE_AA)
        p.stdin.write(cv2.addWeighted(gris, 1, calque, 0.55, 0).tobytes())
    p.stdin.close()
    p.wait()
    return sortie


def montee(sortie, duree=4.5):
    """Deux couples du jeu (mouton, chameau) montent la rampe jusqu'à la porte de l'arche, puis disparaissent."""
    meta = json.loads((RACINE / 'assets' / 'jeux' / 'arche.json').read_text())
    fps, cols = meta['fps'], meta['cols']
    decor = Image.open(JEU / 'decor.jpg').convert('RGBA').resize((k.W, k.HT))

    def images(a):
        inf = meta['animaux'][a]
        planche = Image.open(JEU / f'{a}-marche.webp')
        return [planche.crop(((i % cols) * inf['w'], (i // cols) * inf['h'], (i % cols) * inf['w'] + inf['w'],
                              (i // cols) * inf['h'] + inf['h'])) for i in range(inf['mouvements']['marche'])]
    anims = {'mouton': images('mouton'), 'chameau': images('chameau')}
    taille = {'mouton': 0.78, 'chameau': 1.08}
    pied, porte = np.array([0.43, 0.82]), np.array([0.585, 0.695])
    depart = np.array([0.30, 0.90])
    file = [('chameau', 0.0, 1.0), ('chameau', 0.55, 0.9), ('mouton', 1.3, 1.0), ('mouton', 1.8, 0.9)]
    p = subprocess.Popen(['ffmpeg', '-v', 'error', '-y', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-s', f'{k.W}x{k.HT}', '-r',
                          '30', '-i', '-', '-c:v', 'libx264', '-preset', 'veryfast', '-crf', '18', '-pix_fmt', 'yuv420p',
                          str(sortie)], stdin=subprocess.PIPE)
    for n in range(int(duree * 30)):
        t = n / 30
        fr = decor.copy()
        for a, t0, pet in sorted(file, key=lambda x: -x[1]):
            u = (t - t0) / 2.6
            if u < 0 or u > 1:
                continue
            pos = depart + (pied - depart) * min(1, u * 2) if u < 0.5 else pied + (porte - pied) * (u - 0.5) * 2
            alpha = 1.0 if u < 0.85 else (1 - u) / 0.15
            hauteur = int(k.HT * 0.2 * taille[a] * pet * (0.7 + (pos[1] - 0.69) / 0.3 * 0.42))
            im = anims[a][int(t * fps) % len(anims[a])]
            im = im.resize((int(im.width * hauteur / im.height), hauteur), Image.LANCZOS)
            if alpha < 1:
                im.putalpha(im.getchannel('A').point(lambda v, al=alpha: int(v * al)))
            fr.alpha_composite(im, (int(pos[0] * k.W - im.width / 2), int(pos[1] * k.HT - im.height)))
        p.stdin.write(fr.convert('RGB').tobytes())
    p.stdin.close()
    p.wait()
    return sortie


def main():
    out = Path(sys.argv[1] if len(sys.argv) > 1 else '/tmp/nouh')
    out.mkdir(parents=True, exist_ok=True)
    o = lambda nom: out / nom  # noqa: E731
    (out / 'voix').mkdir(exist_ok=True)
    for f in sorted((N / 'voix').glob('*.mp3')):
        subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', str(f), '-af', SERRE, str(out / 'voix' / f'{f.stem}.wav')],
                       check=True)
    v = lambda n: out / 'voix' / f'{n}.wav'  # noqa: E731
    d = lambda n: duree_audio(v(n))  # noqa: E731
    k.ambiances(out / 'ambiances')

    def suite(*noms, debut=0.2, pas=0.3):
        """Les voix les unes après les autres."""
        pistes, t = [], debut
        for n in noms:
            pistes.append((v(n), t, 0, None))
            t += d(n) + pas
        return pistes

    # ---------------------------------------------------------------- Partie 1 (jusqu'au jeu)
    # v3 : l'enfant de dos ramasse un papier pendant que les copains rigolent (clip), puis ils repartent jouer.
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'lavfi', '-i', 'anullsrc=r=44100:cl=mono', '-t', '0.1',
                    str(o('silence.wav'))], check=True)
    k.clip(V3 / 'clips' / 'c1-ramasse--kling-video.mp4', suite('o1a', 'o1b'), o('a1.mp4'), duree_min=4.8, apres=0.2,
           ambiance='nature')
    k.fixe(V3 / 'images' / 'c1-rires-k23.jpg', (1.0, 1.06, 0, 0, 0, 0), suite('o1c', debut=0.1), o('a1b.mp4'), apres=0.4,
           ambiance='nature')
    k.fixe(IMG / 'n2-village-23.jpg', (1.0, 1.07, 0, 0.02, 0, 0), suite('o2'), o('a2.mp4'), apres=0.2, ambiance='nature')
    k.fixe(V3 / 'images' / 'n3-soir-k23.jpg', (1.0, 1.08, 0, 0.02, 0, 0), suite('o3a', 'o3b', 'o3c'), o('a3.mp4'),
           apres=0.3, ambiance='nature')
    k.clip(CLIP / 'n4-chantier--kling-video.mp4', suite('o4'), o('a4.mp4'), duree_min=3.5, apres=0.2, ambiance='nature')
    k.fixe(V3 / 'images' / 'n5-chemin-k23.jpg', (1.0, 1.1, 0, -0.03, 0, 0.02), suite('o5'), o('a5.mp4'), apres=0.3,
           ambiance='nature')
    k.fixe(IMG / 'n6-chantier-fin-k23.jpg', (1.0, 1.08, 0, 0, 0, 0),
           [(v('o6a'), 0.2, 0, None), (v('o6b'), 0.9 + d('o6a'), 0, None)], o('a6.mp4'), apres=0.3, ambiance='nature')
    k.clip(pluie(CLIP / 'n7-pluie--kling-video.mp4', o('pluie.mp4')), suite('o7a', 'o7b'), o('a7.mp4'), duree_min=4.0,
           apres=0.5, ambiance='nature')
    PERIODE, BOUCLE = 5.2, 6.2
    k.clip(boucle(o('boucle.mp4'), PERIODE, BOUCLE), [(o('silence.wav'), 0, 0, None)], o('a8.mp4'), duree_min=BOUCLE,
           apres=0, ambiance='nature')
    # La fin du plan de pluie se fond dans la boucle (ses images 4,4 → 5,2 s valent celles d'avant son début).
    da7 = duree_audio(o('a7.mp4'))
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', str(o('a7.mp4')), '-ss', f'{PERIODE - 0.8}', '-t', '0.8', '-i',
                    str(o('boucle.mp4')), '-filter_complex',
                    f'[0:v]settb=AVTB,setsar=1,fps={k.FPS}[a];[1:v]settb=AVTB,setsar=1,fps={k.FPS},format=yuv420p,setpts=PTS-STARTPTS[b];[a][b]xfade=transition=fade:duration=0.8:'
                    f'offset={da7 - 0.8:.3f}[v]', '-map', '[v]', '-map', '0:a', '-c:v', 'libx264', '-preset', 'veryfast',
                    '-crf', '20', '-c:a', 'copy', '-r', str(k.FPS), str(o('a7x.mp4'))], check=True)
    o('a7x.mp4').replace(o('a7.mp4'))
    p1 = [o('a1.mp4'), o('a1b.mp4')] + [o(f'a{i}.mp4') for i in range(2, 8)]

    # ---------------------------------------------------------------- Partie 2 (après le jeu)
    k.clip(pluie(montee(o('montee.mp4')), o('montee-pluie.mp4'), arrivee=0), suite('o8', debut=0.6), o('b1.mp4'),
           duree_min=4.0, apres=0.3, ambiance='nature')
    # v3 : la porte de l'arche est fermée sous la pluie, puis l'arche fermée flotte et la pluie s'arrête (clip).
    k.fixe(V3 / 'images' / 'n8b-porte-k23.jpg', (1.06, 1.0, 0, 0, 0, 0), [(o('silence.wav'), 0, 0, None)], o('porte.mp4'),
           duree_min=2.6, apres=0, ambiance='nature')
    k.clip(pluie(o('porte.mp4'), o('porte-pluie.mp4'), arrivee=0), [(o('silence.wav'), 0, 0, None)], o('b1b.mp4'),
           duree_min=2.6, apres=0, ambiance='nature')
    k.clip(V3 / 'clips' / 'n9-fermee--kling-video.mp4', suite('o9', debut=0.5), o('b2.mp4'), duree_min=4.0, apres=0.4,
           ambiance='nature')
    k.clip(CLIP / 'c2-cour-fin--kling-video.mp4', suite('o10a', 'o10b'), o('b3.mp4'), duree_min=5.0, apres=1.4,
           ambiance='nature', texte=k.texte_filtre('=Même si on se moque,|je continue.', violet=True))
    p2 = [o('b1.mp4'), o('b1b.mp4'), o('b2.mp4'), o('b3.mp4')]

    assembler(p1, o('partie1.mp4'))
    assembler(p2, o('partie2.mp4'))
    assembler([o('partie1.mp4'), o('a8.mp4'), o('partie2.mp4')], o('complet.mp4'))
    t = float(subprocess.run(['ffprobe', '-v', '0', '-select_streams', 'v', '-show_entries', 'stream=duration', '-of',
                              'csv=p=0', str(o('partie1.mp4'))], capture_output=True, text=True).stdout)
    video = o('coran-nouh-arche-v3.mp4')
    cles = f'{t:.3f},{t + PERIODE:.3f},{t + BOUCLE:.3f}'
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', str(o('complet.mp4')), '-force_key_frames', cles,
                    '-c:v', 'libx264', '-preset', 'slow',
                    '-crf', '25', '-maxrate', '380k', '-bufsize', '760k', '-pix_fmt', 'yuv420p', '-c:a', 'aac',
                    '-b:a', '80k', '-movflags', '+faststart', str(video)], check=True)
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-ss', '2', '-i', str(o('partie1.mp4')), '-frames:v', '1', '-q:v', '4',
                    str(o('coran-nouh-arche-v3.jpg'))], check=True)
    print(f'pause_jeu = {{"t": {t - 0.08:.2f}, "jeu": "arche", "boucle": [{t:.2f}, {t + PERIODE:.2f}]}} ; '
          f'total {duree_audio(video):.1f} s')


if __name__ == '__main__':
    main()
