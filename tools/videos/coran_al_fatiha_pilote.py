"""Montage de la vidéo al-Fatiha, version 3 (storyboard : docs/conception/pilote-video/coran-al-fatiha.md).

    P01=… P02=… P05=… P06=… P13=… python3 tools/videos/coran_al_fatiha_pilote.py [dossier_sortie]

Images et clips fal.ai (essais/fal/fatiha), voix n° 10 (essais/fal/fatiha/voix), récitation humaine du verset 2
(assets/audio/quran/001002.mp3, al-Hudhaify), mushaf dessiné par nos outils (fatiha_mushaf.py : l'IA n'écrit
jamais sur le Coran). Version 3 (29 décembre 2026) : corrections du propriétaire (vrai tapis de prière, Papa adulte,
l'enfant qui regarde puis prie derrière Papa) et propositions des agents (sons d'ambiance, plus d'enfant et moins
de tapis vides, sept versets qu'on a le temps de compter, trait doré qui suit la récitation, fondus doux, bandeau
violet de la phrase à retenir, sous-titres plus grands). Les variables P01… choisissent les images gardées.
Produit partie1.mp4 (jusqu'à la question), partie2.mp4, puis coran-al-fatiha-v2.mp4 (≤ 4 Mo et ≤ 60 s), son
affiche et l'image figée de la question. 1280×720, 30 i/s.
"""
import os
import subprocess
import sys
from pathlib import Path

import cv2
import numpy as np
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fatiha_mushaf as mushaf  # noqa: E402
from hijra_pilote import POLICE, assembler, duree_audio  # noqa: E402

RACINE = Path(__file__).resolve().parents[2]
F = RACINE / 'essais' / 'fal' / 'fatiha'
IMG, CLIP, VOIX = F / 'images', F / 'clips', F / 'voix'
RECITATION = RACINE / 'assets' / 'audio' / 'quran' / '001002.mp3'
W, HT, FPS = 1280, 720, 30
MARGE = 0.2             # après la dernière voix d'un plan
PAS_LIGNE = 0.42       # un verset s'éclaire toutes les 0,42 s : on a le temps de compter
AMB = {}                # les sons d'ambiance, fabriqués par ambiances()
VOIX_SERREE = None      # les voix aux silences raccourcis, préparées par serrer_voix()


def v(n):
    return (VOIX_SERREE or VOIX) / f'{n}.mp3'


def serrer_voix(dossier):
    """La voix n° 10 marque de longs silences aux virgules et aux deux-points (jusqu'à 1,3 s) : chaque silence
    est ramené à 0,3 s au plus, et celui du début est retiré. Les mots ne changent pas."""
    global VOIX_SERREE
    dossier.mkdir(parents=True, exist_ok=True)
    for f in sorted(VOIX.glob('*.mp3')):
        subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', str(f), '-af',
                        'silenceremove=start_periods=1:start_threshold=-40dB:stop_periods=-1:stop_duration=0.3:'
                        'stop_threshold=-40dB:stop_silence=0.3', '-c:a', 'libmp3lame', '-q:a', '2',
                        str(dossier / f.name)], check=True)
    VOIX_SERREE = dossier


def ambiances(dossier):
    """Sons d'ambiance faits par nous, très bas : la pièce (souffle doux et tic-tac lointain), la nature (vent et
    vagues), le petit « tic » d'un verset qui s'éclaire. Jamais sous la récitation (Sources)."""
    dossier.mkdir(parents=True, exist_ok=True)
    gen = {
        'salon': "anoisesrc=color=brown:amplitude=0.04:duration=70,lowpass=f=600[a];"
                 "sine=f=1800:duration=70,volume='if(lt(mod(t\\,1)\\,0.012)\\,0.04\\,0)':eval=frame[b];"
                 "[a][b]amix=inputs=2:normalize=0",
        'nature': "anoisesrc=color=pink:amplitude=0.05:duration=20,lowpass=f=900,"
                  "volume='0.6+0.4*sin(2*PI*t/5)':eval=frame",
        'tic': 'sine=f=1320:duration=0.07,afade=t=out:st=0.01:d=0.06,volume=0.25',
    }
    for nom, filtre in gen.items():
        f = dossier / f'{nom}.wav'
        subprocess.run(['ffmpeg', '-v', 'error', '-y', '-filter_complex', filtre, '-ar', '44100', '-ac', '2', str(f)],
                       check=True)
        AMB[nom] = f


def son(pistes, duree, ambiance=None):
    """pistes : [(fichier, début dans le plan, début dans le fichier, fin dans le fichier ou None)].
    ambiance : 'salon' ou 'nature', posée sous tout le plan."""
    if ambiance:
        pistes = [*pistes, (AMB[ambiance], 0.0, 0.0, None)]
    entrees, filtres, noms = [], [], []
    for i, (f, a, d0, d1) in enumerate(pistes):
        entrees += ['-i', str(f)]
        ms = int(round(a * 1000))
        filtres.append(f'[{i + 1}:a]atrim=start={d0}' + (f':end={d1}' if d1 else '') +
                       f',asetpts=PTS-STARTPTS,aresample=44100,aformat=channel_layouts=stereo,adelay={ms}|{ms}[a{i}]')
        noms.append(f'[a{i}]')
    filtres.append(f"{''.join(noms)}amix=inputs={len(noms)}:normalize=0,apad,atrim=end={duree},"
                   f"afade=t=in:d=0.08,afade=t=out:st={max(0, duree - 0.08)}:d=0.08[a]")
    return entrees, ';'.join(filtres)


def fin_son(pistes):
    return max(a + ((d1 if d1 else duree_audio(f)) - d0) for f, a, d0, d1 in pistes)


def texte_filtre(texte, haut=False, violet=False):
    """Sous-titres : une grande ligne, puis une petite (la référence) ; « = » : deux lignes de même taille."""
    if not texte:
        return ''
    egal = texte.startswith('=')
    lignes = texte.lstrip('=').split('|')
    f = []
    for i, l in enumerate(lignes):
        taille = (60 if violet else 52) if (i == 0 or egal) else 38
        pas = 84 if (egal or violet) else 74
        y = f'{60 + i * pas}' if haut else f'h-{180 - i * pas}'
        l = l.replace(':', r'\:').replace("'", '’')
        boite = '0x5B3A9E@0.88' if violet else '0x1F4E8C@0.6'
        f.append(f"drawtext=fontfile={POLICE}:text='{l}':fontsize={taille}:fontcolor=white:"
                 f"x=(w-text_w)/2:y={y}:box=1:boxcolor={boite}:boxborderw=22:"
                 f"alpha='min(1,max(0,(t-0.3)/0.5))'")
    return ',' + ','.join(f)


FONDU = ',fade=t=in:st=0:d=0.3:color=0xFFF3E0'     # fondu doux depuis une couleur crème, au lieu d'une coupe sèche


def encoder(images, duree, pistes, sortie, texte='', ambiance='salon', video_f=''):
    """images(t de 0 à 1, s en secondes) → image RGB 1280×720."""
    n = int(round(duree * FPS))
    a_in, a_f = son(pistes, duree, ambiance)
    cmd = ['ffmpeg', '-v', 'error', '-y', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-s', f'{W}x{HT}', '-r', str(FPS),
           '-i', '-', *a_in, '-filter_complex', f'[0:v]format=yuv420p{video_f}{texte}[v];{a_f}',
           '-map', '[v]', '-map', '[a]', '-c:v', 'libx264', '-preset', 'veryfast', '-crf', '20',
           '-c:a', 'aac', '-b:a', '128k', '-r', str(FPS), str(sortie)]
    p = subprocess.Popen(cmd, stdin=subprocess.PIPE)
    for i in range(n):
        p.stdin.write(np.ascontiguousarray(images(i / max(1, n - 1), i / FPS)).tobytes())
    p.stdin.close()
    if p.wait():
        raise SystemExit(f'échec du plan {sortie.name}')


def lire(src):
    """L'image en 1280×720, recadrée au centre si elle n'est pas en 16:9 (les retouches Kontext font 1392×752)."""
    im = np.asarray((src if isinstance(src, Image.Image) else Image.open(src)).convert('RGB'))
    h, w = im.shape[:2]
    if abs(w / h - W / HT) > 0.01:
        if w / h > W / HT:
            nw = int(round(h * W / HT))
            im = im[:, (w - nw) // 2:(w - nw) // 2 + nw]
        else:
            nh = int(round(w * HT / W))
            im = im[(h - nh) // 2:(h - nh) // 2 + nh]
    return cv2.resize(np.ascontiguousarray(im), (W, HT), interpolation=cv2.INTER_AREA)


def camera(img, mvt):
    """Mouvement de caméra lent et sans à-coups : (zoom début, fin, dx début, fin, dy début, fin).
    `img` est une image, ou une fonction (t, s) → image."""
    z0, z1, x0, x1, y0, y1 = mvt

    def f(t, s=0.0):
        e = t * t * (3 - 2 * t)
        z = z0 + (z1 - z0) * e
        cx = W / 2 + (x0 + (x1 - x0) * e) * W
        cy = HT / 2 + (y0 + (y1 - y0) * e) * HT
        M = np.float32([[z, 0, W / 2 - z * cx], [0, z, HT / 2 - z * cy]])
        src = img(t, s) if callable(img) else img
        return cv2.warpAffine(src, M, (W, HT), flags=cv2.INTER_LINEAR, borderMode=cv2.BORDER_REFLECT)
    return f


def fixe(src, mvt, pistes, sortie, duree_min=0.0, texte='', apres=MARGE, ambiance='salon', video_f=''):
    duree = round(max(duree_min, fin_son(pistes) + apres), 2)
    encoder(camera(lire(src), mvt), duree, pistes, sortie, texte, ambiance, video_f)
    return duree


def clip(src, pistes, sortie, duree_min=0.0, texte='', vitesse=1.0, apres=MARGE, ambiance='salon', video_f=''):
    duree = round(max(duree_min, fin_son(pistes) + apres), 2)
    a_in, a_f = son(pistes, duree, ambiance)
    vf = (f'[0:v]setpts=PTS/{vitesse},fps={FPS},scale={W}:{HT}:force_original_aspect_ratio=increase,'
          f'crop={W}:{HT},setsar=1,tpad=stop_mode=clone:stop_duration={duree},trim=end={duree},'
          f'setpts=PTS-STARTPTS,format=yuv420p{video_f}{texte}[v]')
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', str(src), *a_in, '-filter_complex', f'{vf};{a_f}',
                    '-map', '[v]', '-map', '[a]', '-c:v', 'libx264', '-preset', 'veryfast', '-crf', '20',
                    '-c:a', 'aac', '-b:a', '128k', '-r', str(FPS), str(sortie)], check=True)
    return duree


def image_de(video, sortie, fin=True):
    a = ['-sseof', '-0.1'] if fin else ['-ss', '0']
    subprocess.run(['ffmpeg', '-v', 'error', '-y', *a, '-i', str(video), '-frames:v', '1', '-q:v', '2', str(sortie)],
                   check=True)
    return sortie


def soleil(img):
    """Le soleil passe sur le tapis, du matin au soir : la tache de lumière glisse et les couleurs se réchauffent.
    S'arrête au soir doré, jamais la nuit."""
    base = img.astype(np.float32)
    xx = np.linspace(0, 1, W, dtype=np.float32)[None, :]
    yy = np.linspace(0, 1, HT, dtype=np.float32)[:, None]

    def f(t, _s):
        cx = 0.25 + 0.5 * t
        tache = np.exp(-(((xx - cx) / 0.22) ** 2 + ((yy - 0.68) / 0.22) ** 2))
        chaud = np.array([1.0 + 0.10 * t, 1.0, 1.0 - 0.18 * t], dtype=np.float32)
        out = base * chaud * (0.92 + 0.08 * (1 - t)) + 70 * tache[..., None] * np.array([1.0, 0.85, 0.55])
        return np.clip(out, 0, 255).astype(np.uint8)
    return f


def main():
    out = Path(sys.argv[1] if len(sys.argv) > 1 else '/tmp/fatiha_pilote')
    out.mkdir(parents=True, exist_ok=True)
    o = lambda nom: out / nom  # noqa: E731
    serrer_voix(out / 'voix')
    ambiances(out / 'ambiances')
    img = {k: IMG / os.environ.get(k.upper(), f'{k}-v3-5.jpg') for k in ('p01', 'p02', 'p05', 'p06', 'p13')}
    clip01 = CLIP / 'p01-v3--kling-video.mp4'

    # ---------------------------------------------------------------- Partie 1 : jusqu'à la question
    if clip01.exists():
        clip(clip01, [(v('01'), 0.1, 0, None)], o('a01.mp4'), 3.6)
    else:
        fixe(img['p01'], (1.0, 1.06, 0, 0.02, 0, 0.01), [(v('01'), 0.1, 0, None)], o('a01.mp4'), 3.6)
    fixe(img['p02'], (1.05, 1.0, 0, 0, 0, 0), [(v('02'), 0.1, 0, None)], o('a02.mp4'), 3.4)
    fixe(mushaf.couverture(), (1.0, 1.10, 0, 0, 0, 0), [(v('03'), 0.1, 0, None)], o('a03.mp4'), 2.6)
    # « C'est la première sourate du Coran. » : le titre s'éclaire ; « Elle a sept versets. » : les sept versets
    # s'allument un à un, une ligne toutes les 0,42 s, avec un petit « tic » ; la dernière image (les sept versets
    # éclairés) est l'image figée de la question.
    d04, d05 = duree_audio(v('04')), duree_audio(v('05'))
    debut_lignes = 0.1 + d04 + 0.15
    pages = [lire(mushaf.page(allumes=k)) for k in range(8)]
    halo = np.zeros_like(pages[0])
    cv2.rectangle(halo, (440, 76), (840, 150), (255, 214, 120), -1)
    halo = cv2.GaussianBlur(halo, (0, 0), 14)
    duree4 = round(debut_lignes + max(d05 + 0.2, 7 * PAS_LIGNE) + 0.35, 2)

    def page_f(_t, s):
        if s < debut_lignes:        # le titre « سورة الفاتحة » s'éclaire : un halo doré autour du cartouche
            a = min(1.0, max(0.0, (s - 0.3) / 0.4))
            return cv2.addWeighted(pages[0], 1.0, halo, 0.45 * a, 0)
        return pages[min(7, int((s - debut_lignes) / PAS_LIGNE) + 1)]
    pistes4 = [(v('04'), 0.1, 0, None), (v('05'), debut_lignes, 0, None)]
    pistes4 += [(AMB['tic'], debut_lignes + PAS_LIGNE * k, 0, None) for k in range(7)]
    encoder(camera(page_f, (1.0, 1.04, 0, 0, 0, 0)), duree4, pistes4, o('a04.mp4'))
    p1 = [o(f'a0{i}.mp4') for i in range(1, 5)]

    # ---------------------------------------------------------------- Partie 2
    d06 = duree_audio(v('06'))
    encoder(camera(soleil(lire(img['p05'])), (1.0, 1.05, -0.02, 0.02, 0, 0)), round(max(2.6, 0.1 + d06 + MARGE), 2),
            [(v('06'), 0.1, 0, None)], o('b01.mp4'))
    # « Et voici un secret… » : on revient à l'enfant qui regarde Papa (plus de vie que des tapis vides).
    fixe(img['p01'], (1.0, 1.18, 0, -0.08, 0, 0.06), [(v('07'), 0.1, 0, None)], o('b02.mp4'), 3.0)
    # Le verset 2 : la page s'approche du verset surligné, un trait doré suit la récitation de droite à gauche.
    # Pas d'ambiance sous la récitation.
    d08, d_rec = duree_audio(v('08')), duree_audio(RECITATION)
    debut_rec = 0.1 + d08 + 0.3
    p8 = lire(mushaf.page(surligne=2))
    y2 = int(round((18 + 146 + 47) * mushaf.S / 2))     # la ligne du verset 2 sur la page 1280×720
    x_d, x_g = 760, 520

    def verset2(_t, s):
        a = min(1.0, max(0.0, (s - debut_rec) / d_rec))
        if a <= 0:
            return p8
        im = p8.copy()
        cv2.line(im, (x_d, y2 + 10), (int(x_d - (x_d - x_g) * a), y2 + 10), (214, 160, 60), 4, cv2.LINE_AA)
        return im
    encoder(camera(verset2, (1.55, 1.62, 0, -0.01, -0.14, -0.14)), round(debut_rec + d_rec + 0.3, 2),
            [(v('08'), 0.1, 0, None), (RECITATION, debut_rec, 0, None)], o('b03.mp4'), ambiance=None)
    clip(CLIP / 'p09-univers--minimax.mp4', [(v('09'), 0.1, 0, None)], o('b04.mp4'), 3.6, ambiance='nature',
         texte=texte_filtre('Louange à Allah, Seigneur de l’Univers.|(Coran, 1:2)'), video_f=FONDU)
    # 2 s de pièce calme (pas un silence numérique), puis la réponse d'Allah, sans texte, sans lumière, sans effet.
    fixe(img['p06'], (1.0, 1.10, 0, 0.03, 0, 0.03), [(v('10'), 2.0, 0, None)], o('b05.mp4'), 4.2, video_f=FONDU)
    clip(CLIP / 'p11-allee-droite--minimax.mp4', [(v('11'), 0.1, 0, None)], o('b06.mp4'), 3.6, ambiance='nature',
         texte=texte_filtre('Guide-nous dans le droit chemin,|(Coran, 1:6)'), video_f=FONDU)
    # « Il aura ce qu'il a demandé » : sur le chemin et les fleurs (la première image du clip : l'arche reste loin).
    fixe(image_de(CLIP / 'p11-allee-droite--minimax.mp4', o('b06-debut.jpg'), fin=False),
         (1.05, 1.12, 0, 0, 0.12, 0.14), [(v('12'), 0.1, 0, None)], o('b07.mp4'), 3.0, ambiance='nature')
    # La fin : l'enfant prie derrière Papa ; plan fixe qui avance lentement (aucun risque que l'IA fasse s'incliner).
    fixe(img['p13'], (1.0, 1.08, 0, 0, 0, 0.02), [(v('13'), 0.1, 0, None)], o('b08.mp4'), 2.8, video_f=FONDU)
    fixe(img['p13'], (1.08, 1.12, 0, 0, 0.02, 0.03), [(v('14'), 0.1, 0, None)], o('b09.mp4'), 2.8, apres=0.6,
         texte=texte_filtre('=Avec al-Fatiha,|je parle à Allah.', haut=True, violet=True))
    p2 = [o(f'b0{i}.mp4') for i in range(1, 10)]

    assembler(p1, o('partie1.mp4'))
    assembler(p2, o('partie2.mp4'))
    brut = o('complet.mp4')
    assembler([o('partie1.mp4'), o('partie2.mp4')], brut)
    video = o('coran-al-fatiha-v2.mp4')
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', str(brut), '-c:v', 'libx264', '-preset', 'slow', '-crf', '24',
                    '-maxrate', '420k', '-bufsize', '840k', '-pix_fmt', 'yuv420p', '-c:a', 'aac', '-b:a', '80k',
                    '-movflags', '+faststart', str(video)], check=True)
    image_de(o('partie1.mp4'), o('coran-al-fatiha-v2-pause.jpg'))
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-ss', '2', '-i', str(o('partie1.mp4')), '-frames:v', '1',
                    '-q:v', '4', str(o('coran-al-fatiha-v2.jpg'))], check=True)
    # L'arrêt tombe un peu avant la fin de l'image de la partie 1, pour ne jamais montrer la suite.
    t_video = float(subprocess.run(['ffprobe', '-v', '0', '-select_streams', 'v', '-show_entries', 'stream=duration',
                                    '-of', 'csv=p=0', str(o('partie1.mp4'))], capture_output=True, text=True).stdout)
    print(f'pause_question.t = {t_video - 0.08:.2f} ; total {duree_audio(video):.1f} s')


if __name__ == '__main__':
    main()
