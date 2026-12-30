"""Al-Ikhlas en film vivant, racontée par le narrateur seul (voix n° 10, ton sur les questions et les exclamations).

    python3 tools/videos/coran_al_ikhlas.py [dossier_sortie]

Images et clips : essais/fal/ikhlas (storyboard accepté le 30 décembre 2026). Aucun compagnon ni personne de la
Sira : lieux vides ; Papa et l'enfant de dos dans la voiture. La page du mushaf est dessinée par nos outils
(fatiha_mushaf.page_sourate, texte exact de assets/quran/112.json) ; récitation humaine (al-Hudhaify) ; traduction
Hamidullah mot pour mot. Produit coran-al-ikhlas-v2.mp4 (≤ 4 Mo), son affiche et l'image figée de la question.
"""
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import coran_al_fatiha_pilote as k  # noqa: E402
import fatiha_mushaf as mushaf  # noqa: E402
from hijra_pilote import assembler, duree_audio  # noqa: E402
from sira_naissance import couper  # noqa: E402

RACINE = Path(__file__).resolve().parents[2]
I = RACINE / 'essais' / 'fal' / 'ikhlas'
IMG, CLIP = I / 'images', I / 'clips'
VERSETS = [RACINE / 'assets' / 'audio' / 'quran' / f'11200{i}.mp3' for i in range(1, 5)]
TITRE = 'سُورَةُ الإِخْلَاصِ'
SERRE = ('silenceremove=start_periods=1:start_threshold=-40dB:stop_periods=-1:stop_duration=0.3:'
         'stop_threshold=-40dB:stop_silence=0.25,atempo=1.07')
NUIT = ',eq=brightness=-0.16:saturation=0.75,colorbalance=bs=0.18:bm=0.06'


def boucle(src, fois, sortie, fondu=0.8):
    """Le clip mis bout à bout `fois` fois, avec un fondu enchaîné à chaque raccord (la route ne s'arrête pas)."""
    d = float(subprocess.run(['ffprobe', '-v', '0', '-show_entries', 'format=duration', '-of', 'csv=p=0', str(src)],
                             capture_output=True, text=True).stdout)
    entrees, f, prec = [], [], '[0:v]'
    for i in range(fois):
        entrees += ['-i', str(src)]
    for i in range(1, fois):
        f.append(f'{prec}[{i}:v]xfade=transition=fade:duration={fondu}:offset={i * (d - fondu):.3f}[x{i}]')
        prec = f'[x{i}]'
    subprocess.run(['ffmpeg', '-v', 'error', '-y', *entrees, '-filter_complex', ';'.join(f), '-map', prec, '-an',
                    '-c:v', 'libx264', '-preset', 'veryfast', '-crf', '18', '-pix_fmt', 'yuv420p', str(sortie)],
                   check=True)
    return sortie


def main():
    out = Path(sys.argv[1] if len(sys.argv) > 1 else '/tmp/ikhlas')
    out.mkdir(parents=True, exist_ok=True)
    o = lambda nom: out / nom  # noqa: E731
    (out / 'voix').mkdir(exist_ok=True)
    for f in sorted((I / 'voix').glob('*.mp3')):
        subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', str(f), '-af', SERRE, str(out / 'voix' / f'{f.stem}.wav')],
                       check=True)
    v = lambda n: out / 'voix' / f'{n}.wav'  # noqa: E731
    d = lambda n: duree_audio(v(n))  # noqa: E731
    k.ambiances(out / 'ambiances')
    # La sourate entière (4 versets, al-Hudhaify), les silences des fichiers retirés, 0,3 s entre les versets, un peu plus bas que la voix.
    rec = o('sourate.wav')
    entrees = sum((['-i', str(f)] for f in VERSETS), [])
    # Le silence au début et à la fin de chaque fichier est retiré (sous -40 dB, avec 0,08 s de marge : aucun son de
    # la récitation n'est coupé), puis 0,3 s de pause entre les versets.
    net = ('silenceremove=start_periods=1:start_threshold=-40dB:start_silence=0.08,areverse,'
           'silenceremove=start_periods=1:start_threshold=-40dB:start_silence=0.08,areverse')
    chaine = ''.join(f'[{i}:a]aresample=44100,aformat=channel_layouts=stereo,{net}'
                     f'{",apad=pad_dur=0.3" if i < 3 else ""}[a{i}];' for i in range(4))
    subprocess.run(['ffmpeg', '-v', 'error', '-y', *entrees, '-filter_complex',
                    chaine + '[a0][a1][a2][a3]concat=n=4:v=0:a=1,volume=-6dB[a]', '-map', '[a]', str(rec)], check=True)

    # 1. La voiture (clip ralenti, mis en boucle avec fondus) : « Papa récite une toute petite sourate. » La sourate
    #    entière. « Une fois, deux fois, trois fois. Pourquoi la répète-t-il ? »
    d_rec = duree_audio(rec)
    t_rec = 0.4 + d('w01a')
    lent = couper(CLIP / 'i1-voiture--kling-video.mp4', 0, 5.0, o('voiture-lent.mp4'), lent=1.8)
    k.clip(boucle(lent, 3, o('voiture.mp4')),
           [(v('w01a'), 0.2, 0, None), (rec, t_rec, 0, None), (v('w01b'), t_rec + d_rec + 0.3, 0, None)],
           o('a1.mp4'), apres=0.3, ambiance=None)
    # 2. La page du mushaf : « C'est al-Ikhlas, une sourate de quatre versets. » Les versets s'allument. ⏸
    pages = [k.lire(mushaf.page_sourate(112, TITRE, allumes=i)) for i in range(5)]
    debut = 0.2 + d('w02') - 1.2
    duree2 = round(max(0.2 + d('w02'), debut + 4 * k.PAS_LIGNE) + 0.6, 2)

    def page_f(_t, s):
        return pages[0] if s < debut else pages[min(4, int((s - debut) / k.PAS_LIGNE) + 1)]
    k.encoder(k.camera(page_f, (1.0, 1.05, 0, 0, 0, 0)), duree2,
              [(v('w02'), 0.2, 0, None)] + [(k.AMB['tic'], debut + k.PAS_LIGNE * i, 0, None) for i in range(4)],
              o('a2.mp4'))
    p1 = [o('a1.mp4'), o('a2.mp4')]

    # 3. Le grand ciel : « Elle parle d'Allah : Il est Un, et rien ne Lui est égal. » Hamidullah 112:1 puis 112:4.
    duree3 = max(6.4, 0.3 + d('w03') + 1.4)
    moitie = duree3 / 2
    st1 = k.texte_filtre('Dis : Il est Allah, Unique.|(Coran, 112:1)').replace(
        "alpha='min(1,max(0,(t-0.3)/0.5))'", f"alpha='min(1,max(0,(t-0.3)/0.5))':enable='lt(t,{moitie:.2f})'")
    st2 = k.texte_filtre('Et nul n’est égal à Lui.|(Coran, 112:4)').replace(
        "alpha='min(1,max(0,(t-0.3)/0.5))'", f"alpha='min(1,max(0,(t-{moitie + 0.1:.2f})/0.5))':"
                                            f"enable='gte(t,{moitie:.2f})'")
    k.fixe(IMG / 'i5-ciel-23.jpg', (1.0, 1.08, 0, 0, 0.02, -0.02), [(v('w03'), 0.3, 0, None)], o('b1.mp4'),
           duree_min=duree3, texte=st1 + st2, ambiance='nature')
    # 4. Le mushaf fermé : « … elle vaut le tiers du Coran ! »
    k.fixe(mushaf.couverture(), (1.0, 1.07, 0, 0, 0, 0), [(v('w04'), 0.2, 0, None)], o('b2.mp4'), apres=0.4)
    # 5. La mosquée au soir (clip) : « Un jour, un compagnon dirigeait la prière de ses amis. »
    k.clip(CLIP / 'i2-mosquee--kling-video.mp4', [(v('w05'), 0.3, 0, None)], o('b3.mp4'), duree_min=3.5, apres=0.3,
           ambiance='nature')
    # 6. Les nattes : « À chaque prière, il terminait par al-Ikhlas. »
    k.fixe(IMG / 'i3-nattes-5.jpg', (1.0, 1.08, 0, 0, 0, 0), [(v('w06'), 0.2, 0, None)], o('b4.mp4'), apres=0.4,
           ambiance='nature')
    # 7. La palmeraie (au fond, un petit bâtiment de terre à coupole, sans signe religieux).
    k.fixe(IMG / 'i4-palmeraie-23.jpg', (1.0, 1.08, 0, 0, 0, 0),
           [(v('w07a'), 0.2, 0, None), (v('w07b'), 0.45 + d('w07a'), 0, None)], o('b5.mp4'), apres=0.3,
           ambiance='nature')
    # 8. La mosquée, la nuit : la réponse du compagnon.
    k.fixe(IMG / 'i2-mosquee-5.jpg', (1.08, 1.0, 0, 0, 0, 0), [(v('w08'), 0.3, 0, None)], o('b6.mp4'), apres=0.4,
           ambiance='nature', video_f=NUIT)
    # 9. Le ciel lumineux : « Que va dire le Prophète ﷺ ? » « … annoncez-lui qu'Allah l'aime ! »
    k.fixe(IMG / 'i5-ciel-5.jpg', (1.0, 1.1, 0, 0, 0, -0.03),
           [(v('w09a'), 0.2, 0, None), (v('w09b'), 0.9 + d('w09a'), 0, None)], o('b7.mp4'), apres=0.5,
           ambiance='nature')
    # 10. Retour dans la voiture, la phrase à retenir.
    k.clip(couper(CLIP / 'i1-voiture--kling-video.mp4', 2.0, 3.0, o('voiture2.mp4'), lent=1.6),
           [(v('w10'), 0.3, 0, None)], o('b8.mp4'), duree_min=4.2, apres=1.3, ambiance=None,
           texte=k.texte_filtre('=Al-Ikhlas :|je la récite avec amour.', violet=True).replace(
               "alpha='min(1,max(0,(t-0.3)/0.5))'", f"alpha='min(1,max(0,(t-{0.4 + d('w10'):.2f})/0.5))'"))
    p2 = [o(f'b{i}.mp4') for i in range(1, 9)]

    assembler(p1, o('partie1.mp4'))
    assembler(p2, o('partie2.mp4'))
    assembler([o('partie1.mp4'), o('partie2.mp4')], o('complet.mp4'))
    video = o('coran-al-ikhlas-v2.mp4')
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', str(o('complet.mp4')), '-c:v', 'libx264', '-preset', 'slow',
                    '-crf', '25', '-maxrate', '380k', '-bufsize', '760k', '-pix_fmt', 'yuv420p', '-c:a', 'aac',
                    '-b:a', '80k', '-movflags', '+faststart', str(video)], check=True)
    k.image_de(o('partie1.mp4'), o('coran-al-ikhlas-v2-pause.jpg'))
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-ss', '2', '-i', str(o('partie1.mp4')), '-frames:v', '1', '-q:v', '4',
                    str(o('coran-al-ikhlas-v2.jpg'))], check=True)
    t = float(subprocess.run(['ffprobe', '-v', '0', '-select_streams', 'v', '-show_entries', 'stream=duration', '-of',
                              'csv=p=0', str(o('partie1.mp4'))], capture_output=True, text=True).stdout)
    print(f'pause_question.t = {t - 0.08:.2f} ; total {duree_audio(video):.1f} s')


if __name__ == '__main__':
    main()
