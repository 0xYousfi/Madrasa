"""La naissance du Prophète ﷺ en film vivant, racontée par le narrateur seul (voix n° 10).

    python3 tools/videos/sira_naissance.py [dossier_sortie]

Images et clips : essais/fal/naissance (storyboard accepté le 30 décembre 2026). Personne de la Sira n'est montré,
ni aucune lumière qui le représente : décors, objets, et la famille (Maman, l'enfant de dos). Le nom محمد et le mot
« Lundi » sont écrits par nos outils. Outils de montage de coran_al_fatiha_pilote.py.
Produit sira-naissance-v2.mp4 (≤ 4 Mo), son affiche et l'image figée de la question.
"""
import subprocess
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

sys.path.insert(0, str(Path(__file__).resolve().parent))
import coran_al_fatiha_pilote as k  # noqa: E402
from hijra_pilote import assembler, duree_audio  # noqa: E402

RACINE = Path(__file__).resolve().parents[2]
N = RACINE / 'essais' / 'fal' / 'naissance'
IMG, CLIP = N / 'images', N / 'clips'
AMIRI = '/tmp/fonts/Amiri-Bold.ttf'
SERRE = ('silenceremove=start_periods=1:start_threshold=-40dB:stop_periods=-1:stop_duration=0.3:'
         'stop_threshold=-40dB:stop_silence=0.25,atempo=1.07')


def serrer(dossier):
    dossier.mkdir(parents=True, exist_ok=True)
    # voix-ton : les questions (« surpris ») et les exclamations (« joyeux »), choisies par le propriétaire ; elles
    # remplacent les voix neutres du même nom.
    for f in sorted((N / 'voix').glob('*.mp3')) + sorted((N / 'voix-ton').glob('v*.mp3')):
        subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', str(f), '-af', SERRE, str(dossier / (f.stem + '.wav'))],
                       check=True)
    return lambda n: dossier / f'{n}.wav'


def couper(src, debut, duree, sortie, lent=1.0):
    # -t avant -i : la durée est prise sur la source, puis ralentie (sinon le ralenti est coupé à `duree`).
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-ss', str(debut), '-t', str(duree), '-i', str(src), '-an', '-vf',
                    f'setpts=PTS*{lent}', '-c:v', 'libx264', '-preset', 'veryfast', '-crf', '18', str(sortie)],
                   check=True)
    return sortie


def parchemin():
    """Le nom محمد ﷺ calligraphié à l'encre brune sur le parchemin vierge."""
    im = Image.open(IMG / 'n6-parchemin-23.jpg').convert('RGB')
    d = ImageDraw.Draw(im)
    w, h = im.size
    d.text((w * 0.50, h * 0.47), 'محمد', font=ImageFont.truetype(AMIRI, int(h * 0.26)), fill=(92, 52, 26),
           anchor='mm', direction='rtl')
    d.text((w * 0.50, h * 0.70), 'ﷺ', font=ImageFont.truetype(AMIRI, int(h * 0.09)), fill=(150, 104, 40),
           anchor='mm')
    return im


def calendrier():
    """Le calendrier vierge, ouvert sur « Lundi »."""
    im = Image.open(IMG / 'n7-calendrier-23.jpg').convert('RGB')
    d = ImageDraw.Draw(im)
    w, h = im.size
    cx = w * CAL[0]
    d.text((cx, h * CAL[1]), 'Lundi', font=ImageFont.truetype(AMIRI, int(h * 0.09)), fill=(176, 62, 48), anchor='mm')
    d.line((cx - w * 0.045, h * (CAL[1] + 0.08), cx + w * 0.045, h * (CAL[1] + 0.08)), fill=(176, 62, 48), width=3)
    return im


CAL = (0.776, 0.30)   # le milieu de la page du calendrier (fractions de l'image), relevé sur n7-calendrier-23


def main():
    out = Path(sys.argv[1] if len(sys.argv) > 1 else '/tmp/naissance')
    out.mkdir(parents=True, exist_ok=True)
    o = lambda nom: out / nom  # noqa: E731
    v = serrer(out / 'voix')
    k.ambiances(out / 'ambiances')
    d = lambda n: duree_audio(v(n))  # noqa: E731

    # 1. Le salon : Maman et l'album. Le clip est gardé jusqu'à 1,2 s (ensuite l'enfant tourne la tête), ralenti, tenu.
    k.clip(couper(CLIP / 'n1-album--kling-video.mp4', 0, 1.2, o('n1.mp4'), lent=2.5),
           [(v('v01a'), 0.2, 0, None), (v('v01b'), 0.4 + d('v01a'), 0, None),
            (v('v01c'), 0.7 + d('v01a') + d('v01b'), 0, None)], o('a1.mp4'), apres=0.3)
    # 2. La Mecque à l'aube.
    k.clip(CLIP / 'n2-mecque--kling-video.mp4', [(v('v02'), 0.4, 0, None)], o('a2.mp4'), duree_min=4.0, apres=0.3,
           ambiance='nature')
    # 3. La Kaaba, image fixe, lent rapprochement. ⏸ « La Kaaba, c'est la maison de qui ? »
    k.fixe(IMG / 'n3-kaaba-5.jpg', (1.0, 1.10, 0, 0, 0, 0.02), [(v('v03a'), 0.3, 0, None)], o('a3.mp4'),
           duree_min=3.0, apres=0.5, ambiance='nature')
    p1 = [o('a1.mp4'), o('a2.mp4'), o('a3.mp4')]

    # 4. La réponse, puis l'année de l'éléphant : la Kaaba calme et intacte, autre cadrage.
    k.fixe(IMG / 'n3-kaaba-5.jpg', (1.25, 1.18, 0.0, 0.0, 0.03, 0.03),
           [(v('v03b'), 0.2, 0, None), (v('v04a'), 0.5 + d('v03b'), 0, None),
            (v('v04b'), 0.75 + d('v03b') + d('v04a'), 0, None)], o('b1.mp4'), apres=0.4, ambiance='nature')
    # 5. La maison, un lundi à l'aube.
    k.fixe(IMG / 'n5-maison-23.jpg', (1.0, 1.08, 0, 0, 0, 0), [(v('v05a'), 0.3, 0, None),
                                                                 (v('v05b'), 0.55 + d('v05a'), 0, None)],
           o('b2.mp4'), apres=0.4, ambiance='nature')
    # 6. Le nom محمد ﷺ sur le parchemin.
    k.fixe(parchemin(), (1.08, 1.0, 0, 0, 0, 0), [(v('v06a'), 0.3, 0, None), (v('v06b'), 0.6 + d('v06a'), 0, None)],
           o('b3.mp4'), apres=0.5)
    # 7. Retour au salon : le calendrier sur « Lundi ».
    k.fixe(calendrier(), (1.0, 1.12, 0, 0.12, 0, 0), [(v('v07a'), 0.3, 0, None), (v('v07b'), 0.55 + d('v07a'), 0, None)],
           o('b4.mp4'), apres=0.3)
    # 8. Fin : Maman serre l'enfant contre elle ; la phrase à retenir sur le bandeau violet.
    k.clip(CLIP / 'n8-fin--kling-video.mp4', [(v('v08'), 0.4, 0, None)], o('b5.mp4'), duree_min=4.0, apres=1.2,
           texte=k.texte_filtre('=Un lundi, à La Mecque :|Muhammad ﷺ !', violet=True).replace(k.POLICE, AMIRI))  # ﷺ
    p2 = [o(f'b{i}.mp4') for i in range(1, 6)]

    assembler(p1, o('partie1.mp4'))
    assembler(p2, o('partie2.mp4'))
    assembler([o('partie1.mp4'), o('partie2.mp4')], o('complet.mp4'))
    video = o('sira-naissance-v2.mp4')
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', str(o('complet.mp4')), '-c:v', 'libx264', '-preset', 'slow',
                    '-crf', '24', '-maxrate', '420k', '-bufsize', '840k', '-pix_fmt', 'yuv420p', '-c:a', 'aac',
                    '-b:a', '80k', '-movflags', '+faststart', str(video)], check=True)
    k.image_de(o('partie1.mp4'), o('sira-naissance-v2-pause.jpg'))
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-ss', '2', '-i', str(o('partie1.mp4')), '-frames:v', '1', '-q:v', '4',
                    str(o('sira-naissance-v2.jpg'))], check=True)
    t = float(subprocess.run(['ffprobe', '-v', '0', '-select_streams', 'v', '-show_entries', 'stream=duration', '-of',
                              'csv=p=0', str(o('partie1.mp4'))], capture_output=True, text=True).stdout)
    print(f'pause_question.t = {t - 0.08:.2f} ; total {duree_audio(video):.1f} s')


if __name__ == '__main__':
    main()
