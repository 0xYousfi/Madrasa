"""Al-Fatiha en film vivant, version « narrateur seul » (choix du propriétaire, 30 décembre 2026).

    python3 tools/videos/coran_al_fatiha_narrateur.py [dossier_sortie]

Les clips animés (essais/fal/fatiha-v4/clips) sont racontés par le narrateur seul (voix n° 10) : ni Papa ni
l'enfant ne parlent. Voix : essais/fal/fatiha-v4/voix (voix n° 10) et essais/fal/fatiha-v4/voix-narrateur.
Récitation humaine (al-Hudhaify), mushaf dessiné par nos outils, outils de montage de coran_al_fatiha_pilote.py.
Produit coran-al-fatiha-v2.mp4 (≤ 4 Mo, ≤ 60 s), son affiche et l'image figée de la question.
"""
import subprocess
import sys
from pathlib import Path

import cv2

sys.path.insert(0, str(Path(__file__).resolve().parent))
import coran_al_fatiha_pilote as k  # noqa: E402
import fatiha_mushaf as mushaf  # noqa: E402
from hijra_pilote import assembler, duree_audio  # noqa: E402

RACINE = Path(__file__).resolve().parents[2]
F = RACINE / 'essais' / 'fal' / 'fatiha-v4'
CLIP = F / 'clips'
RECITATION = RACINE / 'assets' / 'audio' / 'quran' / '001002.mp3'
PAS = k.PAS_LIGNE
PAPA_P1 = (0.22, 0.03, 0.44, 0.97)  # la zone de Papa dans p1-jeu (fractions de l'image)


def serrer(dossier):
    """Les silences de la voix ramenés à 0,3 s."""
    dossier.mkdir(parents=True, exist_ok=True)
    v2 = RACINE / 'essais' / 'fal' / 'fatiha' / 'voix'  # storyboard v2, voix n° 10 : 12 « Et Allah répond… », 14 la fin
    sources = [(f, f.stem) for f in sorted((F / 'voix').glob('*.mp3')) + sorted((F / 'voix-narrateur').glob('*.mp3'))
               + sorted((F / 'voix-narrateur-2').glob('*.mp3'))]
    sources += [(v2 / '12.mp3', 'n09b'), (v2 / '14.mp3', 'n11')]
    # m02a a été refusée par le filtre de fal (422) : on garde n02, « Après la prière, tu lui demandes ce qu'il disait. »
    if not (F / 'voix-narrateur-2' / 'm02a.mp3').exists():
        sources.append((F / 'voix-narrateur' / 'n02.mp3', 'm02a'))
    for f, nom in sources:
        subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', str(f), '-af',
                        'silenceremove=start_periods=1:start_threshold=-40dB:stop_periods=-1:stop_duration=0.3:'
                        'stop_threshold=-40dB:stop_silence=0.25,atempo=1.07', str(dossier / (nom + '.wav'))], check=True)
    return lambda n: dossier / f'{n}.wav'


def couper(src, debut, duree, sortie, lent=1.0):
    a = ['-ss', str(debut)] if debut else []
    subprocess.run(['ffmpeg', '-v', 'error', '-y', *a, '-i', str(src), '-t', str(duree), '-an', '-vf',
                    f'setpts=PTS*{lent}', '-c:v', 'libx264', '-preset', 'veryfast', '-crf', '18', str(sortie)],
                   check=True)
    return sortie


def figer(src, sortie, boite, flou=61):
    """Fige une zone du clip sur sa première image (Papa ne bouge pas pendant la prière), bords adoucis."""
    import numpy as np
    lec = cv2.VideoCapture(str(src))
    fps = lec.get(cv2.CAP_PROP_FPS)
    ok, im = lec.read()
    h, w = im.shape[:2]
    x0, y0, x1, y1 = (int(c * d) for c, d in zip(boite, (w, h, w, h)))
    masque = np.zeros((h, w), np.float32)
    masque[y0:y1, x0:x1] = 1.0
    masque = cv2.GaussianBlur(masque, (flou, flou), 0)[..., None]
    fixe = im.astype(np.float32) * masque
    tmp = sortie.with_suffix('.brut.mp4')
    ecr = cv2.VideoWriter(str(tmp), cv2.VideoWriter_fourcc(*'mp4v'), fps, (w, h))
    while ok:
        ecr.write((fixe + im.astype(np.float32) * (1 - masque)).astype(np.uint8))
        ok, im = lec.read()
    ecr.release()
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', str(tmp), '-c:v', 'libx264', '-preset', 'veryfast', '-crf', '18',
                    '-pix_fmt', 'yuv420p', str(sortie)], check=True)
    return sortie


def main():
    out = Path(sys.argv[1] if len(sys.argv) > 1 else '/tmp/fatiha_narrateur')
    out.mkdir(parents=True, exist_ok=True)
    o = lambda nom: out / nom  # noqa: E731
    v = serrer(out / 'voix')
    k.ambiances(out / 'ambiances')
    rec_bas = o('recitation-bas.wav')
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', str(RECITATION), '-af', 'volume=-14dB', str(rec_bas)], check=True)

    # ---------------------------------------------------------------- Partie 1
    # 1. « Tu joues avec ton petit chameau, pendant que Papa prie. » « Papa murmure des mots très doux. Tu t'arrêtes
    #    pour écouter. » Puis on entend Papa réciter, tout bas, le verset entier. Clip coupé à 9 s, dernière image tenue.
    d1a, d1b = duree_audio(v('m01a')), duree_audio(v('m01b'))
    # Papa est figé : on ne bouge pas pendant la prière (remarque du propriétaire).
    k.clip(figer(couper(CLIP / 'p1-jeu--kling-video.mp4', 0, 9.0, o('p1.mp4')), o('p1-fige.mp4'), PAPA_P1),
           [(v('m01a'), 0.15, 0, None), (v('m01b'), 0.25 + d1a, 0, None), (rec_bas, 0.4 + d1a + d1b, 0, None)],
           o('a1.mp4'), duree_min=6.0, apres=0.05)
    # 2. Assis face à Papa : « Quand Papa a fini, tu lui demandes ce qu'il disait. » « Il te sourit : c'était al-Fatiha… »
    d2 = duree_audio(v('m02a'))
    k.clip(F / 'levres' / 'plan2-clip.mp4', [(v('m02a'), 0.1, 0, None), (v('m02b'), 0.25 + d2, 0, None)], o('a2.mp4'),
           duree_min=4.0, apres=0.2)
    # 3. Le mushaf : « Elle ouvre le Coran : c'est la toute première sourate. » « Regarde, elle a sept versets. » ⏸
    k.fixe(mushaf.couverture(), (1.0, 1.06, 0, 0, 0, 0), [(v('m03a'), 0.1, 0, 0.8)], o('a3a.mp4'), duree_min=0.9,
           apres=0.0)
    d3a, d3b = duree_audio(v('m03a')), duree_audio(v('m03b'))
    pages = [k.lire(mushaf.page(allumes=i)) for i in range(8)]
    debut = (d3a - 0.8) + 0.15
    duree3 = round(debut + max(d3b + 0.2, 7 * PAS) + 0.2, 2)

    def page_f(_t, s):
        return pages[0] if s < debut else pages[min(7, int((s - debut) / PAS) + 1)]
    pistes3 = [(v('m03a'), 0.0, 0.8, None), (v('m03b'), debut, 0, None)]
    pistes3 += [(k.AMB['tic'], debut + PAS * i, 0, None) for i in range(7)]
    k.encoder(k.camera(page_f, (1.0, 1.04, 0, 0, 0, 0)), duree3, pistes3, o('a3b.mp4'))
    p1 = [o(n) for n in ('a1.mp4', 'a2.mp4', 'a3a.mp4', 'a3b.mp4')]

    # ---------------------------------------------------------------- Partie 2
    # Le soleil passe sur le tapis, sans voix : la réponse de la pause vient de le dire (« du matin au soir… »).
    k.clip(couper(CLIP / 'p4-soleil--kling-video.mp4', 0, 2.4, o('p4.mp4')), [(k.AMB['tic'], 0.0, 0.0, 0.01)], o('b1.mp4'), duree_min=2.4, apres=0.0)
    d5a = duree_audio(v('m05a'))
    k.clip(couper(CLIP / 'p5-secret--kling-video.mp4', 0, 5.4, o('p5a.mp4')),
           [(v('m05a'), 0.1, 0, None), (v('m05b'), 0.3 + d5a, 0, None)], o('b2.mp4'), duree_min=5.0, apres=0.15)
    d6, d_rec = duree_audio(v('m06')), duree_audio(RECITATION)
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
              [(v('m06'), 0.1, 0, None), (RECITATION, debut_rec, 0, None)], o('b3.mp4'), ambiance=None)
    k.clip(couper(CLIP / 'p5-secret--kling-video.mp4', 5.4, 4.6, o('p5b.mp4')), [(v('papa-07'), 0.1, 0, None)],
           o('b4.mp4'), duree_min=4.0, apres=0.15,
           texte=k.texte_filtre('Louange à Allah, Seigneur de l’Univers.|(Coran, 1:2)'))
    # La main sur l'épaule : un temps de calme, puis la réponse d'Allah, rapportée par le narrateur, sans effet.
    k.clip(CLIP / 'p8-epaule--kling-video.mp4', [(v('papa-08'), 0.7, 0, None)], o('b5.mp4'), duree_min=4.5, apres=0.2)
    d9a = duree_audio(v('papa-09a'))
    sous_titre = k.texte_filtre('Guide-nous dans le droit chemin,|(Coran, 1:6)').replace(
        "alpha='min(1,max(0,(t-0.3)/0.5))'", f"alpha='min(1,max(0,(t-0.3)/0.5))':enable='lt(t,{d9a + 0.15:.2f})'")
    k.clip(CLIP / 'p9-chemin--kling-video.mp4', [(v('papa-09a'), 0.1, 0, None), (v('n09b'), 0.35 + d9a, 0, None)],
           o('b6.mp4'), duree_min=5.0, apres=0.15, texte=sous_titre)
    k.clip(CLIP / 'p10-marche--kling-video.mp4', [(v('m10'), 0.2, 0, None)], o('b7.mp4'), duree_min=3.0, apres=0.3)
    # La prière : dernière image du clip, tenue (on ne bouge pas pendant la prière), avec un lent rapprochement.
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-sseof', '-0.1', '-i', str(CLIP / 'p11-prier--kling-video.mp4'),
                    '-frames:v', '1', str(o('p11-fin.png'))], check=True)
    k.fixe(o('p11-fin.png'), (1.0, 1.05, 0, 0, 0, 0), [(v('m11b'), 0.3, 0, None)], o('b8.mp4'), duree_min=3.0, apres=0.6,
           texte=k.texte_filtre('=Avec al-Fatiha,|je parle à Allah.', violet=True))
    p2 = [o(f'b{i}.mp4') for i in range(1, 9)]

    assembler(p1, o('partie1.mp4'))
    assembler(p2, o('partie2.mp4'))
    brut = o('complet.mp4')
    assembler([o('partie1.mp4'), o('partie2.mp4')], brut)
    video = o('coran-al-fatiha-v2.mp4')
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', str(brut), '-c:v', 'libx264', '-preset', 'slow', '-crf', '24',
                    '-maxrate', '420k', '-bufsize', '840k', '-pix_fmt', 'yuv420p', '-c:a', 'aac', '-b:a', '80k',
                    '-movflags', '+faststart', str(video)], check=True)
    k.image_de(o('partie1.mp4'), o('coran-al-fatiha-v2-pause.jpg'))
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-ss', '3', '-i', str(o('partie1.mp4')), '-frames:v', '1', '-q:v', '4',
                    str(o('coran-al-fatiha-v2.jpg'))], check=True)
    t_video = float(subprocess.run(['ffprobe', '-v', '0', '-select_streams', 'v', '-show_entries', 'stream=duration',
                                    '-of', 'csv=p=0', str(o('partie1.mp4'))], capture_output=True, text=True).stdout)
    print(f'pause_question.t = {t_video - 0.08:.2f} ; total {duree_audio(video):.1f} s')


if __name__ == '__main__':
    main()
