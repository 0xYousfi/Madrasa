"""Montage d'al-Fatiha en film vivant (storyboard : docs/conception/pilote-video/coran-al-fatiha-v4.md).

    python3 tools/videos/coran_al_fatiha_v4.py [dossier_sortie]

Narrateur (voix n° 10) et Papa (Imposing_Manner). Clips Kling (essais/fal/fatiha-v4/clips), lèvres de Papa (essais/fal/fatiha-v4/levres, Kling LipSync sur les pistes
de essais/fal/fatiha-v4/pistes), voix de Papa (n° 10) et de l'enfant (Lively_Girl) dans essais/fal/fatiha-v4/voix,
récitation humaine (al-Hudhaify, 001002), mushaf dessiné par nos outils. Les outils de montage (sons d'ambiance,
sous-titres, mushaf qui s'éclaire, trait doré) viennent de coran_al_fatiha_pilote.py.
Produit partie1.mp4 (jusqu'à la question), partie2.mp4 et coran-al-fatiha-v2.mp4 (≤ 4 Mo), son affiche et
l'image figée de la question. 1280×720, 30 i/s.
"""
import subprocess
import sys
from pathlib import Path

import cv2
import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import coran_al_fatiha_pilote as k  # noqa: E402
import fatiha_mushaf as mushaf  # noqa: E402
from hijra_pilote import assembler, duree_audio  # noqa: E402

RACINE = Path(__file__).resolve().parents[2]
F = RACINE / 'essais' / 'fal' / 'fatiha-v4'
CLIP, LEV, PIST = F / 'clips', F / 'levres', F / 'pistes'
RECITATION = RACINE / 'assets' / 'audio' / 'quran' / '001002.mp3'
PAS = k.PAS_LIGNE


def serrer(dossier):
    """Les silences de la voix ramenés à 0,3 s (comme pour les pistes des lèvres). Narrateur et enfant :
    essais/fal/fatiha-v4/voix (narrateur = voix n° 10) ; Papa : essais/fal/fatiha-v4/voix-papa (Imposing_Manner)."""
    dossier.mkdir(parents=True, exist_ok=True)
    # voix-papa en dernier : ses fichiers remplacent ceux du même nom (Papa dit le mushaf, « chaque prière »,
    # « Tu dis : » ; le narrateur garde l'ouverture et la question)
    for f in sorted((F / 'voix').glob('*.mp3')) + sorted((F / 'voix-papa').glob('*.mp3')):
        subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', str(f), '-af',
                        'silenceremove=start_periods=1:start_threshold=-40dB:stop_periods=-1:stop_duration=0.3:'
                        'stop_threshold=-40dB:stop_silence=0.3', str(dossier / (f.stem + '.wav'))], check=True)
    return lambda n: dossier / f'{n}.wav'


def image_de(video, sortie, t=0.0):
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-ss', str(t), '-i', str(video), '-frames:v', '1', '-q:v', '2',
                    str(sortie)], check=True)
    return sortie


def bas_volume(f, db, sortie):
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', str(f), '-af', f'volume={db}dB', str(sortie)], check=True)
    return sortie


def main():
    out = Path(sys.argv[1] if len(sys.argv) > 1 else '/tmp/fatiha_v4')
    out.mkdir(parents=True, exist_ok=True)
    o = lambda nom: out / nom  # noqa: E731
    v = serrer(out / 'voix')
    k.ambiances(out / 'ambiances')
    rec_bas = bas_volume(RECITATION, -14, o('recitation-bas.wav'))

    # ---------------------------------------------------------------- Partie 1
    # 1. Le narrateur : « Tu joues près de Papa, qui prie. » Puis on entend Papa réciter doucement ; l'enfant
    #    s'arrête et écoute. (Le clip est coupé avant 9,2 s : plus loin, l'enfant se tourne et on devinerait sa joue.)
    d1 = duree_audio(v('narr-01'))
    # le clip s'arrête à 9 s (avant que l'enfant se tourne) ; la dernière image, l'enfant qui écoute, est tenue
    p1_coupe = o('p1-jeu-9s.mp4')
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', str(CLIP / 'p1-jeu--kling-video.mp4'), '-t', '9.0', '-an',
                    '-c:v', 'libx264', '-preset', 'veryfast', '-crf', '18', str(p1_coupe)], check=True)
    k.clip(p1_coupe, [(v('narr-01'), 0.15, 0, None), (rec_bas, 0.25 + d1, 0, None)],
           o('a1.mp4'), duree_min=6.0, apres=0.05)
    # 2. « Papa, qu'est-ce que tu disais ? » puis Papa répond (lèvres).
    p2 = LEV / 'p2-v6-levres.mp4'
    k.fixe(image_de(p2, o('p2-debut.jpg')), (1.0, 1.02, 0, 0, 0, 0), [(v('enfant-02'), 0.1, 0, None)], o('a2a.mp4'),
           duree_min=2.1, apres=0.05)
    k.clip(p2, [(PIST / 'p2.mp3', 0.0, 0, 2.75)], o('a2b.mp4'), duree_min=2.75, apres=0.05)
    # 3. Le mushaf : la couverture, la page ; le titre s'éclaire ; « Elle a sept versets » : les versets s'allument.
    k.fixe(mushaf.couverture(), (1.0, 1.06, 0, 0, 0, 0), [(v('papa-03a'), 0.1, 0, 0.7)], o('a3a.mp4'), duree_min=0.8,
           apres=0.0)
    d3a, d3b = duree_audio(v('papa-03a')), duree_audio(v('papa-03b'))
    pages = [k.lire(mushaf.page(allumes=i)) for i in range(8)]
    debut = (d3a - 0.7) + 0.15
    duree3 = round(debut + max(d3b + 0.2, 7 * PAS) + 0.2, 2)

    def page_f(_t, s):
        return pages[0] if s < debut else pages[min(7, int((s - debut) / PAS) + 1)]
    pistes3 = [(v('papa-03a'), 0.0, 0.7, None), (v('papa-03b'), debut, 0, None)]
    pistes3 += [(k.AMB['tic'], debut + PAS * i, 0, None) for i in range(7)]
    k.encoder(k.camera(page_f, (1.0, 1.04, 0, 0, 0, 0)), duree3, pistes3, o('a3b.mp4'))
    p1 = [o(n) for n in ('a1.mp4', 'a2a.mp4', 'a2b.mp4', 'a3a.mp4', 'a3b.mp4')]

    # ---------------------------------------------------------------- Partie 2
    # 4. La réponse : Papa prie pendant que le soleil passe sur le tapis.
    k.clip(CLIP / 'p4-soleil--kling-video.mp4', [(v('papa-04'), 0.1, 0, None)], o('b1.mp4'), duree_min=3.0)
    # 5. Le secret (lèvres) ; l'enfant se redresse. « Il me répond ? » est coupé pour tenir dans la minute
    #    (premier choix de coupe du storyboard).
    k.clip(LEV / 'p5a-v6-levres.mp4', [(PIST / 'p5a.mp3', 0.0, 0, 5.0)], o('b2.mp4'), duree_min=5.0, apres=0.05)
    # 6. Le verset 2 : « Tu dis : » puis la récitation entière, un trait doré suit le verset. Pas d'ambiance.
    # Papa : « Tu dis : » (on garde la fin de « Écoute. Tu dis : » pour tenir dans la minute)
    d_rec = duree_audio(RECITATION)
    d6 = duree_audio(v('papa-06')) - 1.15
    debut_rec = 0.1 + d6 + 0.1
    p8 = k.lire(mushaf.page(surligne=2))
    y2 = int(round((18 + 146 + 47) * mushaf.S / 2))

    def verset2(_t, s):
        a = min(1.0, max(0.0, (s - debut_rec) / d_rec))
        if a <= 0:
            return p8
        im = p8.copy()
        cv2.line(im, (760, y2 + 10), (int(760 - 240 * a), y2 + 10), (214, 160, 60), 4, cv2.LINE_AA)
        return im
    k.encoder(k.camera(verset2, (1.55, 1.62, 0, -0.01, -0.14, -0.14)), round(debut_rec + d_rec + 0.1, 2),
              [(v('papa-06'), 0.1, 1.15, None), (RECITATION, debut_rec, 0, None)], o('b3.mp4'), ambiance=None)
    # 7. Le sens (lèvres), avec la traduction Hamidullah mot pour mot.
    k.clip(LEV / 'p5b-v6-levres.mp4', [(PIST / 'p5b.mp3', 0.0, 0, 4.62)], o('b4.mp4'), duree_min=4.6, apres=0.05,
           texte=k.texte_filtre('Louange à Allah, Seigneur de l’Univers.|(Coran, 1:2)'))
    # 8. ★ La main sur l'épaule : 1,7 s de pièce calme, puis la réponse d'Allah, rapportée par Papa (lèvres).
    p8v = LEV / 'p8-v6-levres.mp4'
    k.fixe(image_de(p8v, o('p8-debut.jpg')), (1.0, 1.0, 0, 0, 0, 0), [(k.AMB['salon'], 0.0, 0, 0.1)], o('b5a.mp4'),
           duree_min=0.1, apres=0.0)
    k.clip(p8v, [(PIST / 'p8.mp3', 0.0, 0, 4.95)], o('b5b.mp4'), duree_min=4.95, apres=0.05)
    # 9. Le droit chemin (lèvres) ; « Et Allah répond encore ? » ; « Oui : il aura ce qu'il a demandé. »
    sous_titre = k.texte_filtre('Guide-nous dans le droit chemin,|(Coran, 1:6)').replace(
        "alpha='min(1,max(0,(t-0.3)/0.5))'", "alpha='min(1,max(0,(t-0.3)/0.5))':enable='lt(t,4.1)'")
    k.clip(LEV / 'p9-v6-levres.mp4', [(PIST / 'p9.mp3', 0.0, 0, 7.65), (v('enfant-09'), 4.15, 0, None)], o('b6.mp4'),
           duree_min=7.6, apres=0.1, texte=sous_titre)
    # 10. « Moi aussi, je veux parler à Allah ! » « Viens, on prie ensemble. » Ils marchent vers le mur.
    d10 = duree_audio(v('enfant-10'))
    k.clip(CLIP / 'p10-marche--kling-video.mp4', [(v('enfant-10'), 0.1, 0, None), (v('papa-10'), 0.25 + d10, 0, None)],
           o('b7.mp4'), duree_min=3.8, apres=0.1)
    # 11. Ils prient ensemble ; l'enfant dit la phrase à retenir, qui s'écrit sur le bandeau violet.
    k.clip(CLIP / 'p11-prier--kling-video.mp4', [(v('enfant-11'), 0.3, 0, None)], o('b8.mp4'), duree_min=2.9, apres=0.3,
           texte=k.texte_filtre('=Avec al-Fatiha,|je parle à Allah.', violet=True))
    p2_ = [o(f'b{i}.mp4') for i in (1, 2, 3, 4)] + [o('b5a.mp4'), o('b5b.mp4'), o('b6.mp4'), o('b7.mp4'), o('b8.mp4')]

    assembler(p1, o('partie1.mp4'))
    assembler(p2_, o('partie2.mp4'))
    brut = o('complet.mp4')
    assembler([o('partie1.mp4'), o('partie2.mp4')], brut)
    video = o('coran-al-fatiha-v2.mp4')
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', str(brut), '-c:v', 'libx264', '-preset', 'slow', '-crf', '24',
                    '-maxrate', '420k', '-bufsize', '840k', '-pix_fmt', 'yuv420p', '-c:a', 'aac', '-b:a', '80k',
                    '-movflags', '+faststart', str(video)], check=True)
    k.image_de(o('partie1.mp4'), o('coran-al-fatiha-v2-pause.jpg'))
    image_de(o('partie1.mp4'), o('coran-al-fatiha-v2.jpg'), 3.0)
    t_video = float(subprocess.run(['ffprobe', '-v', '0', '-select_streams', 'v', '-show_entries', 'stream=duration',
                                    '-of', 'csv=p=0', str(o('partie1.mp4'))], capture_output=True, text=True).stdout)
    print(f'pause_question.t = {t_video - 0.08:.2f} ; total {duree_audio(video):.1f} s')


if __name__ == '__main__':
    main()
