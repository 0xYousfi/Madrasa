"""Montage commun des vidéos : minutage sur la voix, rendu, mixage.

Chaque vidéo décrit ses plans : [(nom, dessin, [répliques], pause avant, fin, options)].
dessin(c, t, d, m) : t = temps dans le plan, d = durée du plan,
m = {id de réplique: (début, fin)} dans le plan, pour caler l'animation sur la voix.
"""
import functools
import glob
import json
import re
import os
import subprocess
import wave

from kit import Scene, caption, captions_at, encode

DEPOT = os.environ.get('DEPOT', '/tmp/mad')
GAP = 0.6         # silence entre deux répliques
GAP_VERSET = 0.3  # silence autour d'un verset récité


@functools.lru_cache(maxsize=None)   # appelée à chaque image par certains plans : on ne relit pas le fichier
def duree_fichier(p):
    if p.endswith('.wav'):
        with wave.open(p) as w:
            return w.getnframes() / w.getframerate()
    return float(subprocess.check_output(['ffprobe', '-v', 'error', '-show_entries', 'format=duration',
                                          '-of', 'csv=p=0', p]).decode())


class Film:
    def __init__(self, video):
        self.video = video
        d = json.load(open(os.path.join(DEPOT, 'tools', 'voix', f'{video}.json')))
        self.rep = {r['id']: r for r in d['repliques']}
        self.voix = os.path.join(DEPOT, 'tools', 'voix', 'sortie', video)

    def morceaux(self, rid):
        """Fichiers audio d'une réplique, dans l'ordre : voix, et versets récités."""
        dit = self.rep[rid]['dit']
        segs = dit if isinstance(dit, list) else [['fr', dit]]
        if not any(s[0] == 'coran' for s in segs):
            p = os.path.join(self.voix, f'{rid}.wav')
            return [p] if os.path.exists(p) else []
        out, k = [], 0
        cur = False
        for s in segs + [['fin']]:
            if s[0] in ('coran', 'fin'):
                if cur:
                    p = os.path.join(self.voix, f"{rid}_{'abcdef'[k]}.wav")
                    if os.path.exists(p):
                        out.append(p)
                k += 1
                cur = False
                if s[0] == 'coran':
                    out.append(os.path.join(DEPOT, 'assets', 'audio', 'quran', f'{s[1]}.mp3'))
            else:
                cur = True
        return out

    def duree(self, rid):
        ps = self.morceaux(rid)
        if not ps:   # pas encore de voix : estimation
            return len(self.rep[rid]['ecrit']) / 13.0 + 0.4
        return sum(duree_fichier(p) for p in ps) + GAP_VERSET * (len(ps) - 1)

    def build(self, plan):
        scenes, events, offset = [], [], 0.0
        for name, draw, ids, lead, tail, opts in plan:
            opts = dict(opts)
            top = opts.pop('top', False)
            no_caption = opts.pop('no_caption', False)
            items, marks, cur = [], {}, lead
            for i in ids:
                d = self.duree(i)
                # une longue réplique s'affiche phrase par phrase, au rythme de la voix
                parts = [p for p in re.split(r'(?<=[.!?…])\s+(?=[A-ZÀÂÉÈÎÔÙÇ«])', self.rep[i]['ecrit']) if p]
                if len(parts) > 1 and len(self.rep[i]['ecrit']) > 70:
                    tot = sum(len(p) for p in parts)
                    t0 = cur
                    for k, p in enumerate(parts):
                        t1 = t0 + d * len(p) / tot
                        items.append((t0, (t1 if k < len(parts) - 1 else cur + d + 0.25), p))
                        t0 = t1
                else:
                    items.append((cur, cur + d + 0.25, self.rep[i]['ecrit']))
                marks[i] = (cur, cur + d)
                t = offset + cur
                for p in self.morceaux(i):
                    events.append((p, t))
                    t += duree_fichier(p) + GAP_VERSET
                cur += d + GAP
            dur = cur - GAP + tail

            def make(draw=draw, items=items, dur=dur, marks=marks, top=top, no_caption=no_caption):
                def f(c, t):
                    draw(c, t, dur, marks)
                    if not no_caption:
                        txt, a, age = captions_at(t, items)
                        caption(c, txt, a, top=top, age=age)
                return f

            scenes.append(Scene(name, dur, make(), **opts))
            offset += dur
        self.scenes, self.events = scenes, events
        return scenes

    def render(self, outdir, final, ambiance=()):
        """ambiance : [(début, fin)] en secondes, pour un léger vent."""
        os.makedirs(outdir, exist_ok=True)
        for s in self.scenes:
            encode(s, os.path.join(outdir, f'{s.name}.mp4'))
            print('ok', s.name, flush=True)
        names = [os.path.join(outdir, f'{s.name}.mp4') for s in self.scenes]
        lst = os.path.join(outdir, 'list.txt')
        open(lst, 'w').write(''.join(f"file '{n}'\n" for n in names))
        video = os.path.join(outdir, 'video.mp4')
        subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-f', 'concat', '-safe', '0', '-i', lst,
                        '-c', 'copy', video], check=True)
        total = sum(s.duration for s in self.scenes)
        inputs = ['-f', 'lavfi', '-i', f'anoisesrc=color=brown:amplitude=0.25:duration={total}:seed=7']
        vol = '+'.join(f'between(t,{a},{b})' for a, b in ambiance) or '0'
        filt = [f"[0:a]lowpass=f=380,highpass=f=70,volume='0.8*min(1,{vol})':eval=frame[w]"]
        labels = ['[w]']
        for k, (p, t) in enumerate(self.events, 1):
            inputs += ['-i', p]
            ms = int(t * 1000)
            gain = 1.0 if '/quran/' in p else 0.85
            filt.append(f'[{k}:a]aresample=44100,aformat=channel_layouts=mono,volume={gain},adelay={ms}|{ms}[v{k}]')
            labels.append(f'[v{k}]')
        filt.append(''.join(labels) + f'amix=inputs={len(labels)}:normalize=0:duration=first[a]')
        audio = os.path.join(outdir, 'audio.m4a')
        subprocess.run(['ffmpeg', '-y', '-loglevel', 'error'] + inputs + ['-filter_complex', ';'.join(filt),
                        '-map', '[a]', '-c:a', 'aac', '-b:a', '64k', '-ac', '1', audio], check=True)
        subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', video, '-i', audio, '-map', '0:v', '-map', '1:a',
                        '-c:v', 'copy', '-c:a', 'copy', '-shortest', '-movflags', '+faststart', final], check=True)
        print('vidéo', final, round(total, 1), 's')
        return total
