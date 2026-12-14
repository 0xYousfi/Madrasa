"""L'orphelin de La Mecque : la vidéo (version 2, plus vivante, calée sur la voix).
D'après docs/storyboards/sira-01-orphelin.md. Aucune personne de l'histoire n'est montrée :
seulement les lieux et les objets. Seuls les enfants de la classe sont dessinés, dont le nouveau ;
l'enfant qui regarde (« tu ») reste hors champ : la caméra s'approche du banc à sa place
(docs/histoire/famille.md).

Usage : python3 orphelin.py frames|render <dossier des voix>   (voix : <id>.wav, facultatif)
render écrit /tmp/vid/sira-01-orphelin.mp4 (plans, voix et mixage par film.py).
"""
import json
import math
import os
import sys
import wave

import skia

from kit import (W, H, FPS, Scene, birds, blink_at, caption, captions_at, clamp01, clouds, draw_text, ease,
                 encode, hills, kid, lerp, measure, mix, motes, paint, palm, poly, pop, save_png, vgrad, wrap,
                 TF_TITLE, INK, C)

HERE = os.path.dirname(os.path.abspath(__file__))
# Dans le dépôt : le texte est dans tools/voix/, la voix dans tools/voix/sortie/<video>/.
_DEPOT = os.path.join(HERE, '..', 'voix')
_JSON = next(p for p in (os.path.join(_DEPOT, 'sira-01-orphelin.json'), os.path.join(HERE, 'sira-01-orphelin.json'))
             if os.path.exists(p))
VOIX = sys.argv[2] if len(sys.argv) > 2 else next(
    (p for p in (os.path.join(_DEPOT, 'sortie', 'sira-01-orphelin'), os.path.join(HERE, 'voix')) if os.path.isdir(p)),
    os.path.join(HERE, 'voix'))
TEXTES = {r['id']: r for r in json.load(open(_JSON))['repliques']}


def duree(i):
    """Durée de la réplique : celle du fichier de voix, sinon une estimation."""
    p = os.path.join(VOIX, f'{i}.wav')
    if os.path.exists(p):
        with wave.open(p) as w:
            return w.getnframes() / w.getframerate()
    return len(TEXTES[i]['dit']) / 13.0 + 0.4


ADAM = dict(skin=0xE7B48C, hair=0x3B2A20, shirt=0x2F7D5B, pants=0x2E4A66)
SAMI = dict(skin=0xA8754F, hair=0x1E1611, shirt=0xE0893A, pants=0x3D4F6B)
HOUSE, HOUSE_SH, WIN = 0xF0DDB8, 0xD9BD8E, 0x8C6A44


# ---------- Décors ----------

def classroom(c, t):
    vgrad(c, 0xF7F0E3, 0xF1E6D2, 0, 470)
    c.drawRect(skia.Rect(0, 470, W, H), paint(0xD8C09B))
    c.drawRect(skia.Rect(0, 462, W, 474), paint(0xC7AC82))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(250, 70, 830, 300), 10, 10), paint(0x9C7A52))
    c.drawRect(skia.Rect(264, 84, 816, 286), paint(0x2F5D50))
    draw_text(c, 'Lundi', 300, 150, 40, 0xF4F1E8, tf=TF_TITLE)
    c.drawLine(300, 175, 470, 175, paint(0xF4F1E8, 200, stroke=3))
    for x, col in ((880, 0xF2C14E), (940, 0xE8705F)):   # dessins d'enfants au mur
        c.drawRect(skia.Rect(x, 120, x + 46, 170), paint(col, 170))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(40, 90, 200, 300), 8, 8), paint(0xFFFFFF))
    vgrad(c, 0xBFE3F2, 0xE7F5FA, 100, 290, 50, 190)
    c.save()
    c.clipRect(skia.Rect(50, 100, 190, 290))
    clouds(c, t, [(60, 160, 0.35, 12)], a=240)
    c.restore()
    c.drawLine(120, 100, 120, 290, paint(0xFFFFFF, stroke=6))
    open_ = ease((t - 0.6) / 1.2)   # la porte s'ouvre
    c.drawRect(skia.Rect(1030, 150, 1180, 470), paint(0x5E4630))
    dw = 150 * (1 - 0.75 * open_)
    c.drawRect(skia.Rect(1030, 150, 1030 + dw, 470), paint(0xB98A58))
    c.drawCircle(1030 + dw - 18, 320, 6, paint(0xE7C36A))
    for x in (300, 560, 820):   # chaises du fond
        s = 0.8
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(x - 40 * s, 430 - 70 * s, x + 40 * s, 430 - 52 * s), 6, 6), paint(0x6C8FB3))
        c.drawRect(skia.Rect(x - 34 * s, 430 - 52 * s, x - 26 * s, 430 + 20 * s), paint(0x55728F))
        c.drawRect(skia.Rect(x + 26 * s, 430 - 52 * s, x + 34 * s, 430 + 20 * s), paint(0x55728F))
    # Sami entre, traverse la classe et s'assoit à la place vide ; les autres le suivent des yeux
    walk_t = clamp01((t - 1.6) / 3.0)
    sx = lerp(1110, 560, ease(walk_t))
    kid(c, 300, 430, 0.8, 0xF1C9A5, 0x6B4423, 0x4C7BD0, sitting=True, look=1.0 if walk_t < 1 else 0.6,
        blink=blink_at(t, 0.3), bob=math.sin(t * 2) * 1.2)
    kid(c, 820, 430, 0.8, 0x8D5A3B, 0x16100C, 0xC84C6A, sitting=True, look=(sx - 820) / 300,
        hair_style='long', blink=blink_at(t, 1.1), bob=math.sin(t * 2 + 1) * 1.2)
    if 1.6 <= t and walk_t < 1:
        kid(c, sx, 470, 0.82, walk=t * 9, look=-0.8, blink=blink_at(t, 2.0), **SAMI)
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(sx + 14, 470 - 148, sx + 44, 470 - 98), 8, 8), paint(0xD8553F))
    elif walk_t >= 1:
        kid(c, 560, 430, 0.8, sitting=True, look=0.1, blink=blink_at(t, 2.0), mood='sad', head_down=0.3,
            bob=math.sin(t * 2) * 1.2, **SAMI)
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(592, 394, 626, 430), 8, 8), paint(0xD8553F))
    for x in (300, 560, 820):   # pupitres de devant
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(x - 70, 470, x + 70, 492), 6, 6), paint(0xC9A272))
        c.drawRect(skia.Rect(x - 60, 492, x - 50, 600), paint(0x8D6E4A))
        c.drawRect(skia.Rect(x + 50, 492, x + 60, 600), paint(0x8D6E4A))


def schoolyard(c, t, zoom=1.0, focus=(990, 400), adam=False, adam_step=0.0, sami_up=0.0):
    c.save()
    fx, fy = focus
    c.translate(fx, fy)
    c.scale(zoom, zoom)
    c.translate(-fx, -fy)
    vgrad(c, 0xBFE6F5, 0xEAF7FB, 0, 300)
    clouds(c, t, [(100, 70, 0.6, 14), (700, 110, 0.45, 10)])
    birds(c, t, n=3, y=120, speed=70, seed=1)
    c.drawRect(skia.Rect(0, 230, W, 330), paint(0xE6CDA8))
    for x in range(0, W, 60):
        c.drawRect(skia.Rect(x, 230, x + 56, 236), paint(0xD3B58B))
    c.drawRect(skia.Rect(0, 330, W, H), paint(0xE3E0D6))
    p = skia.Path()
    p.addCircle(640, 540, 110)
    c.drawPath(p, paint(0xFFFFFF, 160, stroke=6))
    c.drawRect(skia.Rect(150, 200, 180, 400), paint(0x8B6B47))
    for k, (dx, dy, r) in enumerate(((-40, 190, 70), (40, 180, 75), (0, 140, 80))):
        c.drawCircle(165 + dx + 3 * math.sin(t * 1.5 + k), dy, r, paint(0x6DAA5C))
    for i, (x0, sh, sk) in enumerate(((420, 0x4C7BD0, 0xE2AE85), (560, 0xC84C6A, 0x9B6A45), (720, 0x7A58B5, 0xF0C7A0))):
        x = x0 + 60 * math.sin(t * 1.6 + i * 2)
        vx = math.cos(t * 1.6 + i * 2)
        kid(c, x, 470, 0.55, sk, 0x2C1E15, sh, walk=t * 10 + i, look=0.8 if vx > 0 else -0.8,
            blink=blink_at(t, i), mood='happy')
    bx = 570 + 150 * math.sin(t * 1.6)
    c.drawCircle(bx, 470, 10, paint(0x000000, 30))
    c.drawCircle(bx, 462 - abs(math.sin(t * 4.8)) * 70, 13, paint(0xF2C14E))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(900, 392, 1080, 406), 5, 5), paint(0x9C7A52))
    c.drawRect(skia.Rect(912, 406, 922, 440), paint(0x7A5E3E))
    c.drawRect(skia.Rect(1058, 406, 1068, 440), paint(0x7A5E3E))
    kid(c, 990, 440, 0.62, sitting=True, look=-0.6 - 0.4 * sami_up, mood='sad', head_down=0.8 * (1 - sami_up),
        blink=blink_at(t, 0.7), swing=t * 2.2, bob=math.sin(t * 1.8), **SAMI)
    c.restore()
    # « Tu » vas vers le banc : c'est la caméra qui s'approche (l'enfant reste hors champ).


def mecca(c, t, pan=0.0, warm=0.0):
    vgrad(c, mix(0x9FD0E6, 0xF2C98A, warm * 0.6), mix(0xFBE6C2, 0xFFD9A0, warm), 0, 470)
    sx = 980 - pan * 0.2
    for k in range(10):   # rayons de soleil qui tournent doucement
        a = math.radians(k * 36 + t * 6)
        r1, r2 = 70, 260 + 60 * warm
        p = skia.Path()
        p.moveTo(sx + math.cos(a - 0.08) * r1, 170 + math.sin(a - 0.08) * r1)
        p.lineTo(sx + math.cos(a) * r2, 170 + math.sin(a) * r2)
        p.lineTo(sx + math.cos(a + 0.08) * r1, 170 + math.sin(a + 0.08) * r1)
        c.drawPath(p, paint(0xFFF3CF, int(40 + 50 * warm)))
    g = skia.Paint(AntiAlias=True)
    g.setShader(skia.GradientShader.MakeRadial(skia.Point(sx, 170), 190, [C(0xFFF2C6, int(140 + 100 * warm)), C(0xFFF2C6, 0)]))
    c.drawCircle(sx, 170, 190, g)
    c.drawCircle(sx, 170, 46 + 10 * warm + 2 * math.sin(t * 2), paint(0xFFF4D2))
    clouds(c, t, [(200, 90, 0.7, 9), (900, 60, 0.5, 6)], a=200)
    birds(c, t, n=4, y=150, speed=45, color=0x7A5A3A, seed=3)
    c.save(); c.translate(-pan * 0.3, 0)
    hills(c, 330, 120, 0xE9C391, phase=0.4, n=2)
    c.restore()
    c.save(); c.translate(-pan * 0.6, 0)
    hills(c, 400, 90, 0xDDB079, phase=1.7, n=3)
    c.restore()
    c.save(); c.translate(-pan, 0)
    c.drawRect(skia.Rect(-200, 430, W + 400, H), paint(0xEFD7AE))
    for i, x in enumerate([40, 150, 240, 330, 760, 860, 960, 1080, 1180, 1290]):
        h = 70 + (i * 37) % 50
        w = 90 + (i * 23) % 30
        c.drawRect(skia.Rect(x, 450 - h, x + w, 452), paint(HOUSE))
        c.drawRect(skia.Rect(x + w - 16, 450 - h, x + w, 452), paint(HOUSE_SH))
        c.drawRect(skia.Rect(x + 20, 450 - h + 22, x + 34, 450 - h + 40), paint(WIN))
    kx, ky = 560, 452
    c.drawRect(skia.Rect(kx, ky - 92, kx + 110, ky), paint(0x232323))
    c.drawRect(skia.Rect(kx + 80, ky - 92, kx + 110, ky), paint(0x111111))
    c.drawRect(skia.Rect(kx, ky - 72, kx + 110, ky - 64), paint(0xC9A24A))
    for k, x in enumerate((400, 720, 1010)):
        palm(c, x, 458, 120 + 20 * (k % 2), t, seed=k)
    c.restore()
    c.drawRect(skia.Rect(0, 560, W, H), paint(0xE8CB98))
    poly(c, [(0, 600), (200, 575), (420, 590), (640, 570), (900, 592), (W, 578), (W, H), (0, H)], 0xDDB984)
    palm(c, 90, 640, 230, t, seed=5, leaf=0x4F8A49)
    palm(c, 1200, 650, 200, t, seed=8, leaf=0x4F8A49)
    motes(c, t, (0, 200, W, 560), n=26, color=0xFFF4D0, seed=0.3)
    if warm > 0:
        c.drawRect(skia.Rect(0, 0, W, H), paint(0xFFB84D, int(40 * warm)))


def kaaba_shade(c, t, dur):
    s = 1.0 + 0.10 * ease(t / dur)
    c.save()
    c.translate(820, 330)
    c.scale(s, s)
    c.translate(-820, -330)
    vgrad(c, 0xF6D79F, 0xFCEBC9, 0, 400)
    birds(c, t, n=2, y=40, speed=40, color=0x8A6A4A, seed=2)
    c.drawRect(skia.Rect(0, 400, W, H), paint(0xF1DCB2))
    c.drawRect(skia.Rect(110, 60, 470, 410), paint(0x232323))
    c.drawRect(skia.Rect(380, 60, 470, 410), paint(0x141414))
    c.drawRect(skia.Rect(110, 125, 470, 153), paint(0xC9A24A))
    for x in range(130, 460, 36):
        c.drawCircle(x, 139, 5, paint(0xE6C873))
    poly(c, [(470, 410), (470, 360), (1080, 410), (1160, 520), (520, 520)], 0xD7BC8E)
    # le tapis se déroule, puis les coussins apparaissent un par un (tous vides)
    unroll = ease((t - 1.0) / 1.6)
    if unroll > 0:
        x1 = 700 + 290 * unroll
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(700, 420, x1, 482), 8, 8), paint(0x9E3B2F))
        if unroll > 0.15:
            c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(710, 428, x1 - 10, 474), 6, 6), paint(0xE2B45A, stroke=4))
        for x in range(734, 950, 36):
            if x + 24 < x1 - 12:
                poly(c, [(x, 451), (x + 12, 439), (x + 24, 451), (x + 12, 463)], 0xE2B45A)
        if unroll < 1:
            c.drawCircle(x1, 451, 32, paint(0x8A3329))
            c.drawCircle(x1, 451, 20, paint(0xB24A3D))
    for k, (cx, cy) in enumerate(((655, 455), (1035, 455), (745, 506), (845, 510), (945, 506))):
        sc = pop(t, 2.8 + k * 0.35)
        if sc > 0:
            c.save(); c.translate(cx, cy); c.scale(sc, sc)
            c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-34, -13, 34, 13), 13, 13), paint(0x3F7E8C))
            c.drawLine(-20, 0, 20, 0, paint(0x2F6470, stroke=2))
            c.restore()
    motes(c, t, (520, 200, 1150, 520), n=34, color=0xFFF7DA, seed=0.8)
    c.restore()


def alley(c, t, dur):
    k = ease(t / dur)
    vgrad(c, mix(0xA9D4EA, 0xF0A86A, k), mix(0xF7E3C0, 0xF6C98F, k), 0, 400)
    birds(c, t, n=3, y=90, speed=50, color=0x6A4A3A, seed=4)
    c.drawRect(skia.Rect(0, 520, W, H), paint(0xE2C595))
    poly(c, [(0, 0), (330, 120), (330, 560), (0, H)], 0xE8D0A6)
    poly(c, [(W, 0), (950, 120), (950, 560), (W, H)], 0xDCBF92)
    c.drawRect(skia.Rect(330, 150, 950, 560), paint(HOUSE))
    c.drawRect(skia.Rect(330, 140, 950, 160), paint(HOUSE_SH))
    o = ease((t - 0.5) / 1.4)   # la porte s'ouvre et la lumière chaude se répand
    c.drawRect(skia.Rect(560, 330, 720, 560), paint(mix(0x6E5034, 0xFFD27A, o)))
    g = skia.Paint(AntiAlias=True)
    g.setShader(skia.GradientShader.MakeRadial(skia.Point(640, 480), 260, [C(0xFFE4A3, int(170 * o)), C(0xFFE4A3, 0)]))
    c.drawCircle(640, 480, 260, g)
    poly(c, [(560, 330), (lerp(720, 520, o), lerp(330, 345, o)), (lerp(720, 520, o), lerp(560, 575, o)), (560, 560)], 0x8A6440)
    lit = clamp01((t - dur * 0.55) / 1.2)   # les fenêtres s'allument
    for x in (420, 810):
        c.drawRect(skia.Rect(x, 240, x + 50, 290), paint(mix(WIN, 0xFFD27A, lit)))
    palm(c, 1080, 600, 260, t, seed=2, leaf=0x4F8A49)


def open_sky(c, t, dur):
    k = ease(t / dur)
    sky = mix(0x7DB6DA, 0x2C3E6B, k)
    vgrad(c, sky, mix(0xF8DDB0, 0xC98E6A, k), 0, 520)
    for i in range(40):
        x = (i * 211 + 37) % W
        y = 30 + (i * 97) % 340
        a = clamp01((t - dur * 0.3 - (i % 9) * 0.5) / 1.2) * (0.7 + 0.3 * math.sin(t * 3 + i))
        if a > 0:
            r = 1.6 + (i % 3) * 0.7
            c.drawCircle(x, y, r, paint(0xFFF7DD, int(230 * a)))
            if i % 7 == 0:
                c.drawLine(x - r * 3, y, x + r * 3, y, paint(0xFFF7DD, int(120 * a), stroke=1))
                c.drawLine(x, y - r * 3, x, y + r * 3, paint(0xFFF7DD, int(120 * a), stroke=1))
    moon = clamp01((t - dur * 0.4) / 2)
    if moon > 0:   # un fin croissant : décor du soir
        c.drawCircle(1050, 120, 34, paint(0xFFF4D2, int(240 * moon)))
        c.drawCircle(1064, 110, 30, paint(mix(sky, mix(0xF8DDB0, 0xC98E6A, k), 110 / 520)))
    clouds(c, t, [(300, 220, 0.6, 8)], a=int(160 * (1 - k)))
    hills(c, 520, 110, mix(0xD9A96E, 0x5B4A5E, k), phase=0.9, n=2)
    hills(c, 600, 80, mix(0xC8925A, 0x47394E, k), phase=2.2, n=3)
    palm(c, 180, 660, 220, t, seed=1, leaf=mix(0x4F8A49, 0x2E3B3A, k), trunk=mix(0x9B7650, 0x3A3036, k))


def refrain(c, t):
    vgrad(c, 0xE3F4E8, 0xF7FBF6)
    text = 'Celui qui est seul, je vais vers lui.'
    size = 64
    lines = wrap(text, size, W - 260, TF_TITLE)
    y = H / 2 - (len(lines) - 1) * size * 0.65 + 20
    idx = 0
    for ln in lines:
        x = (W - measure(ln, size, TF_TITLE)) / 2
        for ch in ln:
            sc = pop(t, 0.5 + idx * 0.06, 0.3)
            w = measure(ch, size, TF_TITLE)
            if sc > 0:
                c.save(); c.translate(x + w / 2, y - size * 0.35); c.scale(sc, sc)
                draw_text(c, ch, -w / 2, size * 0.35, size, 0x1F6F4A, tf=TF_TITLE)
                c.restore()
            x += w
            idx += 1
        y += size * 1.3
    for i in range(14):   # petites étincelles
        a = clamp01((t - 2.6 - i * 0.08) / 0.4) * (0.5 + 0.5 * math.sin(t * 4 + i))
        if a > 0:
            c.drawCircle(220 + (i * 137) % 840, 200 + (i * 71) % 300, 3, paint(0xF5A524, int(200 * a)))


def question(c, t):
    vgrad(c, 0xFFF1D6, 0xFFF9EC)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(470, 380, 810, 400), 6, 6), paint(0x9C7A52))
    c.drawRect(skia.Rect(490, 400, 504, 470), paint(0x7A5E3E))
    c.drawRect(skia.Rect(776, 400, 790, 470), paint(0x7A5E3E))
    kid(c, 640, 470, 0.95, sitting=True, look=-0.4, mood='sad', head_down=0.6, blink=blink_at(t, 0.4),
        swing=t * 2, bob=math.sin(t * 1.8), **SAMI)
    for i, ln in enumerate(('Le nouveau est seul sur son banc.', 'Que peux-tu faire ?')):
        sc = pop(t, 0.3 + i * 0.9)
        if sc <= 0:
            continue
        size = 54 if i else 42
        tw = measure(ln, size, TF_TITLE)
        c.save(); c.translate(W / 2, 130 + i * 75); c.scale(sc, sc)
        draw_text(c, ln, -tw / 2, 0, size, 0x8A4B00 if i else INK, tf=TF_TITLE)
        c.restore()
    for k in range(3):   # « … » de réflexion
        a = 0.4 + 0.6 * max(0, math.sin(t * 3 - k * 0.8))
        c.drawCircle(600 + k * 40, 300, 9, paint(0x8A4B00, int(255 * a * clamp01(t - 2))))


# ---------- Montage calé sur la voix ----------

def build():
    plan = [
        ('01_classe', lambda c, t, d: classroom(c, t), ['01', '02'], 2.2, 1.0, {}),
        ('02_cour', lambda c, t, d: schoolyard(c, t), ['03'], 0.8, 1.4, dict(iris=True)),
        ('03_mecque', lambda c, t, d: mecca(c, t, pan=ease(t / d) * 160), ['04', '05', '06'], 2.0, 0.8,
         dict(fade_in=1.0, fade_out=0)),
        ('04_lumiere', lambda c, t, d: mecca(c, t, pan=160, warm=ease(t / max(d - 1, 1))), ['07'], 1.6, 1.4,
         dict(fade_in=0)),
        ('05_kaaba', kaaba_shade, ['08', '09', '10', '11'], 1.0, 1.4, {}),
        ('06_ruelle', alley, ['12'], 1.0, 1.4, dict(iris=True)),
        ('07_ciel', open_sky, ['13', '14'], 1.6, 1.6, {}),
        ('08_banc', None, ['15', '16'], 0.8, 2.6, dict(iris=True)),
        ('09_retenir', lambda c, t, d: refrain(c, t), ['17'], 0.6, 1.8, {}),
        ('10_question', lambda c, t, d: question(c, t), ['18'], 0.5, 2.2, dict(fade_out=0.8)),
    ]
    scenes, voix, offset = [], [], 0.0
    for name, draw, ids, lead, tail, opts in plan:
        items, cur = [], lead
        for i in ids:
            d = duree(i)
            items.append((cur, cur + d + 0.25, TEXTES[i]['ecrit']))
            voix.append((i, offset + cur))
            cur += d + 0.6
        dur = cur - 0.6 + tail

        def make(draw=draw, items=items, dur=dur, name=name):
            def f(c, t):
                if name == '08_banc':
                    schoolyard(c, t, zoom=1 + 0.5 * ease(t / dur), adam=True,
                               adam_step=clamp01((t - (dur - 2.2)) / 1.0), sami_up=ease((t - (dur - 1.5)) / 0.8))
                else:
                    draw(c, t, dur)
                if name not in ('09_retenir', '10_question'):
                    txt, a, age = captions_at(t, items)
                    caption(c, txt, a, top=(name == '08_banc'), age=age)
            return f

        scenes.append(Scene(name, dur, make(), **opts))
        offset += dur
    return scenes, voix


if __name__ == '__main__':
    scenes, voix = build()
    cmd = sys.argv[1]
    if cmd == 'frames':
        os.makedirs(os.path.join(HERE, 'frames'), exist_ok=True)
        for s in scenes:
            for frac in (0.12, 0.5, 0.88):
                save_png(s, s.duration * frac, os.path.join(HERE, 'frames', f'{s.name}_{int(frac * 100):02d}.png'))
    elif cmd == 'render':
        # Même montage que les autres vidéos (film.py) : plans, puis la voix posée à son temps, sans vent.
        from film import Film
        film = Film('sira-01-orphelin')
        film.scenes = scenes
        film.events = [(os.path.join(VOIX, f'{i}.wav'), t) for i, t in voix]
        film.render('/tmp/vid/out_sira-01-orphelin', '/tmp/vid/sira-01-orphelin.mp4')
    print('durée totale', round(sum(s.duration for s in scenes), 1), 's')
