"""Dire « Salam » — d'après docs/storyboards/bon-caractere-salam.md.
Ni Adam ni les anges ne sont montrés : seulement un jardin, le ciel, et une onde de lumière (le salut)."""
import math
import sys

import skia

from decors import ADAM, NOUR, adult, appear, kitchen, question_card, refrain
from film import Film
from kit import (W, H, birds, blink_at, clamp01, clouds, draw_arabic, ease, hills, kid, lerp, mix, motes, paint,
                 palm, poly, pop, vgrad)

SALAM = 'السَّلَامُ عَلَيْكُمْ'
REPONSE = 'السَّلَامُ عَلَيْكَ وَرَحْمَةُ اللَّهِ'
RAHMA = 'وَرَحْمَةُ اللَّهِ'


def morning(c, t, d, m):
    """Nour entre dans la cuisine en se frottant les yeux et s'assoit sans rien dire."""
    kitchen(c, t)
    adult(c, 360, 600, 1.15, 0xE7B48C, 0x3B2A20, 0x4C7BD0, back=True, bob=math.sin(t * 2))
    w = clamp01((t - 0.6) / 2.4)
    x = lerp(1240, 960, ease(w))
    if w < 1:
        kid(c, x, 600, 1.0, walk=t * 7, look=-0.6, blink=1.0 if int(t * 3) % 2 else 0.0, **NOUR)
    else:
        kid(c, 960, 560, 1.0, sitting=True, look=-0.4, blink=blink_at(t, 0.3) or (1.0 if t % 2.6 < 0.6 else 0.0),
            bob=math.sin(t * 1.5), **NOUR)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(680, 440, 1180, 462), 8, 8), paint(0xB5804D))


def garden(c, t, glow=0.0):
    vgrad(c, 0x8CC8EA, 0xF2FAFF, 0, 430)
    for k in range(12):   # grands rayons de lumière
        a = math.radians(k * 30 + t * 4)
        p = skia.Path()
        p.moveTo(W / 2, -40)
        p.lineTo(W / 2 + math.cos(a) * 1400, -40 + abs(math.sin(a)) * 900)
        p.lineTo(W / 2 + math.cos(a + 0.09) * 1400, -40 + abs(math.sin(a + 0.09)) * 900)
        c.drawPath(p, paint(0xFFFFFF, 40))
    clouds(c, t, [(150, 110, 0.7, 8), (800, 70, 0.55, 6)])
    birds(c, t, n=3, y=150, speed=40, seed=6)
    hills(c, 430, 90, 0x9ACB84, phase=0.3, n=2)
    c.drawRect(skia.Rect(0, 430, W, H), paint(0x86BF6E))
    for k, x in enumerate((120, 300, 1000, 1180)):
        c.drawRect(skia.Rect(x - 10, 300, x + 10, 440), paint(0x8B6B47))
        c.drawCircle(x + 4 * math.sin(t * 1.3 + k), 280, 70, paint(0x5E9B57))
        for f in range(4):   # fruits
            c.drawCircle(x - 30 + f * 20, 270 + (f % 2) * 30, 7, paint(0xE8705F))
    for k in range(20):
        x = 40 + (k * 67) % 1200
        y = 480 + (k * 41) % 180
        c.drawCircle(x, y, 6, paint((0xFFFFFF, 0xF2C14E, 0xE8705F)[k % 3]))
    c.drawLine(560, 640, 720, 420, paint(0xA8D7EE, 120, stroke=40))   # un ruisseau
    motes(c, t, (0, 150, W, 600), n=24, color=0xFFFFFF, seed=0.5)


def wave(c, cx, cy, r, color, a):
    for k in range(3):
        rr = r - k * 40
        if rr > 0:
            p = skia.Path()
            p.addCircle(cx, cy, rr)
            c.drawPath(p, paint(color, int(a * (1 - k * 0.3)), stroke=10 - k * 3))


def first_salam(c, t, d, m):
    """Le premier salam : deux ondes de lumière qui se répondent dans le jardin vide."""
    garden(c, t)
    if '05' in m and t > m['05'][0]:
        k = (t - m['05'][0]) / max(m['05'][1] - m['05'][0], 1)
        wave(c, 380, 420, 60 + 380 * ease(k), 0xFFF3B0, 220 * (1 - 0.5 * clamp01(k)))
        sc = pop(t, m['05'][0] + 0.4)
        c.save(); c.translate(380, 200); c.scale(sc, sc)
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-210, -50, 210, 40), 26, 26), paint(0xFFFFFF, 235))
        draw_arabic(c, SALAM, 0, 12, 44, 0x1F6F4A)
        c.restore()
    if '06' in m and t > m['06'][0]:
        k = (t - m['06'][0]) / max(m['06'][1] - m['06'][0], 1)
        wave(c, 900, 420, 60 + 480 * ease(k), 0xFFE08A, 230 * (1 - 0.4 * clamp01(k)))
        sc = pop(t, m['06'][0] + 0.4)
        c.save(); c.translate(900, 330); c.scale(sc, sc)
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-290, -50, 290, 40), 26, 26), paint(0xFFFFFF, 235))
        draw_arabic(c, REPONSE, 0, 12, 40, 0x8A4B00)
        c.restore()
    g = appear(t, m, '07')
    if g > 0:   # « un cadeau : la miséricorde d'Allah » : des étincelles autour de « wa rahmatullah »
        for i in range(18):
            r = math.radians(i * 20 + t * 40)
            c.drawCircle(820 + math.cos(r) * 160, 322 + math.sin(r) * 60, 4, paint(0xF5A524, int(230 * g)))


def journey(c, t, d, m):
    """« Le salut d'Adam et de tous ses enfants » : l'onde voyage à travers le monde jusqu'à la cuisine."""
    k = ease(t / d)
    pan = k * 2 * W
    vgrad(c, mix(0xF7D9A8, 0xBFE6F5, k), mix(0xFBEBCF, 0xEAF7FB, k), 0, 470)
    c.save(); c.translate(-pan, 0)
    # désert
    hills(c, 470, 100, 0xE9C391, phase=0.2, n=3)
    for x in (300, 700):
        palm(c, x, 480, 160, t, seed=x)
    # ville
    for i in range(10):
        x = W + 60 + i * 120
        h = 120 + (i * 53) % 160
        c.drawRect(skia.Rect(x, 470 - h, x + 100, 470), paint((0xD6E4F0, 0xE8DCCB, 0xCFE3D2)[i % 3]))
        for j in range(int(h / 40)):
            c.drawRect(skia.Rect(x + 20, 470 - h + 20 + j * 40, x + 40, 470 - h + 36 + j * 40), paint(0x8FB6D8))
    # école et maison
    c.drawRect(skia.Rect(2 * W + 200, 260, 2 * W + 700, 470), paint(0xF2C38B))
    poly(c, [(2 * W + 180, 270), (2 * W + 450, 160), (2 * W + 720, 270)], 0xC84C6A)
    c.drawRect(skia.Rect(2 * W + 380, 330, 2 * W + 520, 430), paint(0xBFE3F2))
    c.restore()
    c.drawRect(skia.Rect(0, 470, W, H), paint(mix(0xEFD7AE, 0xA6D08E, k)))
    birds(c, t, n=4, y=140, speed=80, seed=9)
    x = 200 + 880 * k   # l'onde suit le voyage
    wave(c, x, 380, 120 + 30 * math.sin(t * 4), 0xFFE08A, 200)
    draw_arabic(c, SALAM, x, 250, 40, 0x1F6F4A)


def answer(c, t, d, m):
    """Papa se retourne et dit salam ; Nour répond ; des cœurs flottent entre eux."""
    kitchen(c, t)
    turn = appear(t, m, '09')
    adult(c, 560, 600, 1.15, 0xE7B48C, 0x3B2A20, 0x4C7BD0, beard=True, back=turn < 0.5, look=0.8,
          blink=blink_at(t, 0.5), mood='happy', arm_up=ease((t - 0.8) / 0.6) * (1 - appear(t, m, '10', 1.5)),
          bob=math.sin(t * 2))
    kid(c, 960, 560, 1.0, sitting=True, look=-0.8, blink=blink_at(t, 1.4), mood='happy', bob=math.sin(t * 2), **NOUR)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(680, 440, 1180, 462), 8, 8), paint(0xB5804D))
    h = appear(t, m, '10')
    for i in range(7):   # cœurs qui montent
        if h <= 0:
            break
        ph = ((t - m['10'][0]) * 0.6 + i / 7) % 1
        x = lerp(640, 920, (i % 3) / 2) + 20 * math.sin(t * 2 + i)
        y = 420 - ph * 260
        s = 10 + 4 * (i % 2)
        p = skia.Path()
        p.moveTo(x, y + s)
        p.cubicTo(x - 2 * s, y - 0.2 * s, x - s, y - 1.6 * s, x, y - 0.7 * s)
        p.cubicTo(x + s, y - 1.6 * s, x + 2 * s, y - 0.2 * s, x, y + s)
        c.drawPath(p, paint(0xE04B5A, int(230 * h * (1 - ph))))


def figure_question(c, t):
    adult(c, 520, 690, 1.0, 0xE7B48C, 0x3B2A20, 0x4C7BD0, beard=True, look=0.6, blink=blink_at(t, 0.5),
          mood='happy', arm_up=ease(t / 0.8))
    kid(c, 760, 690, 0.95, look=-0.6, blink=blink_at(t, 1.1), bob=math.sin(t * 2), **NOUR)


film = Film('bon-caractere-salam')
PLAN = [
    ('01_matin', morning, ['01'], 0.6, 0.8, {}),
    ('02_premier_salam', first_salam, ['02', '03', '04', '05', '06', '07'], 1.0, 1.2, dict(iris=True)),
    ('03_voyage', journey, ['08'], 0.4, 1.4, {}),
    ('04_reponse', answer, ['09', '10'], 0.8, 1.4, dict(iris=True)),
    ('05_retenir', lambda c, t, d, m: refrain(c, t, 'Je dis salam, je réponds encore mieux.', arabic=SALAM),
     ['11'], 0.6, 1.8, dict(no_caption=True)),
    ('06_question', lambda c, t, d, m: question_card(c, t, ['Papa dit à Nour : « As-salamu \'alaykum ! »', 'Que peut-elle répondre ?'], figure_question),
     ['12'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
]

if __name__ == '__main__':
    scenes = film.build(PLAN)
    if sys.argv[1] == 'frames':
        from kit import save_png
        for s in scenes:
            save_png(s, s.duration * 0.8, f'/tmp/vid/frames/{film.video}_{s.name}.png')
    else:
        film.render(f'/tmp/vid/out_{film.video}', f'/tmp/vid/{film.video}.mp4')
