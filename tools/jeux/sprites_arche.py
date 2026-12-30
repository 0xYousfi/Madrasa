"""Les animaux animés du jeu « Deux par deux » (leçon de Nouh) : des clips de l'IA aux planches d'images.

    python3 tools/jeux/sprites_arche.py [animal …]

Pour chaque animal : les 3 clips Kling sur fond vert (essais/fal/jeu-arche/clips/<animal>-<mouvement>--kling-video.mp4)
sont découpés à 12 images/s, détourés image par image (rembg, modèle isnet-general-use, gratuit, sur notre machine),
débarrassés du reflet vert, recadrés dans une même boîte (les pattes sur la même ligne), puis rangés en planches
WebP : assets/jeux/arche/<animal>-<mouvement>.webp (embarquées dans l'appli : elles marchent hors ligne et sur le
site sans réglage du serveur ; quelques Mo en tout). Les mesures des planches vont dans assets/jeux/arche.json.
"""
import json
import subprocess
import sys
import tempfile
from pathlib import Path

import numpy as np
from PIL import Image

RACINE = Path(__file__).resolve().parents[2]
CLIPS = RACINE / 'essais' / 'fal' / 'jeu-arche' / 'clips'
SORTIE = RACINE / 'assets' / 'jeux' / 'arche'
META = RACINE / 'assets' / 'jeux' / 'arche.json'
ANIMAUX = ['mouton', 'canard', 'lapin', 'chameau', 'elephant', 'girafe']
FPS = 12
HAUT = 220            # hauteur d'une image de la planche (pixels)
COLS = 8
# Les morceaux gardés de chaque clip (début, durée en secondes) : la marche une fois lancée, l'attente, la joie.
MORCEAUX = {'marche': (0.7, 2.0), 'attend': (0.0, 2.5), 'joie': (0.3, 3.0)}


def images(clip, debut, duree, dossier):
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-ss', str(debut), '-t', str(duree), '-i', str(clip), '-vf',
                    f'fps={FPS},scale=480:-1', str(dossier / 'f%03d.png')], check=True)
    return sorted(dossier.glob('f*.png'))


def detourer(fichiers, session):
    from rembg import remove
    out = []
    for f in fichiers:
        a = np.array(remove(Image.open(f).convert('RGB'), session=session)).astype(np.int16)
        a[..., 1] = np.minimum(a[..., 1], np.maximum(a[..., 0], a[..., 2]))   # le reflet vert du fond
        a[..., 3] = np.where(a[..., 3] < 24, 0, a[..., 3])                    # les poussières du détourage
        out.append(Image.fromarray(a.clip(0, 255).astype(np.uint8), 'RGBA'))
    return out


def boite(ims):
    b = None
    for im in ims:
        x = im.getchannel('A').point(lambda v: 255 if v > 40 else 0).getbbox()
        if x:
            b = x if b is None else (min(b[0], x[0]), min(b[1], x[1]), max(b[2], x[2]), max(b[3], x[3]))
    return b


def main():
    from rembg import new_session
    session = new_session('isnet-general-use')
    SORTIE.mkdir(parents=True, exist_ok=True)
    META.parent.mkdir(parents=True, exist_ok=True)
    meta = json.loads(META.read_text()) if META.exists() else {'fps': FPS, 'cols': COLS, 'animaux': {}}
    for animal in (sys.argv[1:] or ANIMAUX):
        mvts = {}
        for m, (debut, duree) in MORCEAUX.items():
            with tempfile.TemporaryDirectory() as t:
                mvts[m] = detourer(images(CLIPS / f'{animal}-{m}--kling-video.mp4', debut, duree, Path(t)), session)
        # Une seule boîte pour les 3 mouvements de l'animal : la même échelle, les pattes sur la même ligne.
        b = boite([im for ims in mvts.values() for im in ims])
        k = HAUT / (b[3] - b[1])
        w = int(round((b[2] - b[0]) * k))
        info = {'w': w, 'h': HAUT, 'mouvements': {}}
        for m, ims in mvts.items():
            n = len(ims)
            rows = (n + COLS - 1) // COLS
            planche = Image.new('RGBA', (w * COLS, HAUT * rows), (0, 0, 0, 0))
            for i, im in enumerate(ims):
                planche.paste(im.crop(b).resize((w, HAUT), Image.LANCZOS), ((i % COLS) * w, (i // COLS) * HAUT))
            planche.save(SORTIE / f'{animal}-{m}.webp', 'WEBP', quality=82, method=6)
            info['mouvements'][m] = n
        meta['animaux'][animal] = info
        META.write_text(json.dumps(meta, ensure_ascii=False, indent=1) + '\n')
        print(animal, info, flush=True)


if __name__ == '__main__':
    main()
