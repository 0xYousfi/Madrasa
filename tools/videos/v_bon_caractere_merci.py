"""Dire merci — d'après docs/storyboards/bon-caractere-merci.md.
Le merci « monte » : la caméra s'élève par la fenêtre. Rien ne représente Allah : seulement le ciel."""
import math
import sys

import skia

from decors import NOUR, adult, appear, kitchen, question_card, refrain
from film import Film
from kit import (F, W, H, C, TF_TITLE, birds, blink_at, clamp01, clouds, draw_arabic, draw_text, ease, kid, lerp,
                 measure, mix, motes, paint, poly, pop, vgrad)

ROUGE, ROSE = 0xB4232A, 0xFFE3E3
MAMIE = dict(skin=0xE7B48C, hair=0x9A8FA8, shirt=0x8E5A7A, pants=0x5A4A5E)
JAZAK = 'جَزَاكَ اللَّهُ خَيْرًا'


def cake(c, x, y, s=1.0, missing=0.0, bg=0xFBEBD0):
    """Gâteau au chocolat vu de face ; missing : une part en moins."""
    c.save(); c.translate(x, y); c.scale(s, s)
    c.drawOval(skia.Rect(-110, -6, 110, 16), paint(0xFFFFFF))   # assiette
    w = 40 * missing
    c.save()
    if missing > 0:   # la part manquante : on ne dessine pas cette partie
        c.clipRect(skia.Rect(80 - w, -90, 100, -2), skia.ClipOp.kDifference)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-80, -70, 80, 4), 10, 10), paint(0x6B3E26))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-80, -74, 80, -52), 10, 10), paint(0x4A2818))
    for k in range(5):
        c.drawCircle(-60 + k * 30, -74, 7, paint(0xF2D6B8))
    c.restore()
    if missing > 0:
        c.drawRect(skia.Rect(80 - w - 6, -72, 80 - w, -2), paint(0x8B5A3C))
    c.restore()


def scene_gateau(c, t, d, m):
    """Mamie pose le gâteau ; Nour prend une part et court jouer ; Mamie la regarde partir."""
    kitchen(c, t)
    t0, t1 = m['01']
    span = t1 - t0
    put = ease((t - t0) / (span * 0.2))
    grab = t0 + span * 0.45
    cake(c, 900, 440 - 40 * (1 - put), 1.0, missing=1.0 if t > grab else 0.0)
    look = -0.6 if t > grab + 0.6 else 0.2
    adult(c, 1060, 640, 1.0, MAMIE['skin'], MAMIE['hair'], MAMIE['shirt'], pants=MAMIE['pants'],
          scarf=0xB9A7C9, blink=blink_at(t, 0.3), look=look, bob=math.sin(t * 1.5) * 0.8,
          mood='happy' if t < grab else 'neutral')
    if t < grab + 0.4:
        kid(c, 780, 640, 0.95, look=0.6, blink=blink_at(t, 1.1), mood='happy', **NOUR)
    else:
        k = clamp01((t - grab - 0.4) / (span * 0.35))
        x = lerp(780, -120, k)
        kid(c, x, 640, 0.95, look=-0.8, walk=t * 12, mood='happy', **NOUR)
        c.save(); c.translate(x - 30, 520); c.rotate(-15)   # la part de gâteau dans la main
        poly(c, [(0, 0), (40, -10), (40, 20)], 0x6B3E26)
        c.restore()


def scene_table(c, t, d, m):
    """Plan fixe sur la table : la part manquante, la cuisine silencieuse."""
    vgrad(c, 0xFFF6E6, 0xFBEBD0, 0, 420)
    c.drawRect(skia.Rect(0, 420, W, H), paint(0xB5804D))
    c.drawRect(skia.Rect(0, 420, W, 440), paint(0x9C6B40))
    z = 1.6 + 0.08 * ease(t / d)
    cake(c, W / 2, 520, z, missing=1.0, bg=0xFBEBD0)
    for k in range(6):   # quelques miettes
        c.drawCircle(860 + k * 23, 560 + (k * 7) % 15, 4, paint(0x4A2818))
    c.drawRect(skia.Rect(0, 0, W, H), paint(0x000000, int(20 * (1 - ease(t / 2)))))


def scene_mots(c, t, d, m):
    """« جزاك الله خيرا » s'écrit mot par mot, puis « Jazak Allahu khayran », puis le sens."""
    vgrad(c, ROSE, 0xFFF5F5)
    words = JAZAK.split()
    s5 = m['05'][0] - 0.2
    for k in range(len(words)):   # de droite à gauche
        a = clamp01((t - s5 - k * 0.5) / 0.5)
        if a > 0:
            shown = ' '.join(words[:k + 1])
    a = clamp01((t - s5) / 0.5)
    if a > 0:
        n = min(len(words), 1 + int(max(0, t - s5) / 0.5))
        draw_arabic(c, ' '.join(words[:n]), W / 2, 270, 110, ROUGE, int(255 * a), path=F + 'amiri.ttf')
    b = appear(t, m, '05', 1.2)
    if b > 0:
        txt = 'Jazak Allahu khayran'
        tw = measure(txt, 56, TF_TITLE)
        draw_text(c, txt, (W - tw) / 2, 390, 56, ROUGE, tf=TF_TITLE, a=int(255 * b))
    e = appear(t, m, '06')
    if e > 0:
        txt = "qu'Allah te récompense par le bien"
        tw = measure(txt, 40)
        draw_text(c, txt, (W - tw) / 2, 470, 40, 0x7A2E33, a=int(255 * e))
    for i in range(10):
        a2 = b * (0.5 + 0.5 * math.sin(t * 3 + i))
        c.drawCircle(200 + (i * 151) % 880, 120 + (i * 83) % 420, 4, paint(0xF5A524, int(200 * a2)))


def heart(c, x, y, s, col, a):
    c.save(); c.translate(x, y); c.scale(s, s)
    p = skia.Path()
    p.moveTo(0, 12); p.cubicTo(-22, -2, -12, -18, 0, -8); p.cubicTo(12, -18, 22, -2, 0, 12)
    c.drawPath(p, paint(col, a))
    c.restore()


def roofs(c, y0):
    for i, x in enumerate(range(-40, W + 40, 150)):
        h = 70 + (i * 29) % 50
        c.drawRect(skia.Rect(x, y0 - h, x + 152, y0 + 400), paint((0xE8C9A0, 0xDDB98C, 0xF0D6B0)[i % 3]))
        poly(c, [(x - 6, y0 - h), (x + 76, y0 - h - 50), (x + 158, y0 - h)], (0xB4532A, 0xA0482A, 0xC2603A)[i % 3])


def scene_monte(c, t, d, m):
    """Par la fenêtre, la caméra monte vers le ciel ; de petits cœurs montent avec elle."""
    up = ease(t / d) * 640
    c.save(); c.translate(0, up)
    vgrad(c, 0x6FB3E0, 0xCFE9F7, -700, 300)
    clouds(c, t, [(100, -400, 0.8, 8), (800, -200, 0.6, 6), (400, 40, 0.5, 5)])
    roofs(c, 380)
    c.restore()
    # le cadre de la fenêtre, qui descend et sort de l'écran
    c.save(); c.translate(0, up * 1.3)
    p = skia.Path()
    p.setFillType(skia.PathFillType.kEvenOdd)
    p.addRect(skia.Rect(-10, -10, W + 10, H + 10))
    p.addRRect(skia.RRect.MakeRectXY(skia.Rect(240, 80, 1040, 600), 14, 14))
    c.drawPath(p, paint(0xFBEBD0))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(240, 80, 1040, 600), 14, 14), paint(0xFFFFFF, stroke=16))
    c.drawRect(skia.Rect(200, 600, 1080, 640), paint(0xC98E5A))
    c.restore()
    for i in range(12):
        f = ((t * 0.25 + i / 12) % 1)
        heart(c, 300 + (i * 97) % 680 + 20 * math.sin(t * 2 + i), H - f * (H + 60), 1.2, 0xE04B5A,
              int(220 * math.sin(math.pi * f)))


def scene_ciel(c, t, d, m):
    vgrad(c, 0x5DA8DB, 0xDDF0FA, 0, 560)
    clouds(c, t, [(80, 120, 0.9, 7), (700, 200, 0.7, 5), (1000, 90, 0.5, 4)])
    birds(c, t, n=4, y=260, speed=50, seed=1)
    roofs(c, 640)
    motes(c, t, (0, 100, W, 560), n=24, color=0xFFFFFF, seed=0.3)


def scene_retour(c, t, d, m):
    """Nour revient vers Mamie ; Mamie sourit."""
    kitchen(c, t)
    cake(c, 900, 440, 1.0, missing=1.0)
    k = ease(t / (d * 0.6))
    adult(c, 1060, 640, 1.0, MAMIE['skin'], MAMIE['hair'], MAMIE['shirt'], pants=MAMIE['pants'],
          scarf=0xB9A7C9, blink=blink_at(t, 0.3), look=-0.4, mood='happy', bob=math.sin(t * 1.5) * 0.8)
    kid(c, lerp(300, 930, k), 640, 0.95, look=0.8, walk=t * 12 if k < 1 else None, mood='happy',
        blink=blink_at(t, 0.8), **NOUR)
    if k >= 1:
        for i in range(5):
            f = ((t * 0.5 + i / 5) % 1)
            heart(c, 980 + 30 * math.sin(i * 2 + t), 420 - f * 160, 1.0, 0xE04B5A, int(220 * math.sin(math.pi * f)))


def figure_question(c, t):
    kid(c, 560, 680, 1.0, look=0.5, blink=blink_at(t, 0.4), bob=math.sin(t * 2), mood='happy', **NOUR)
    cake(c, 760, 640, 0.9, missing=1.0, bg=0xFFF6E6)


film = Film('bon-caractere-merci')
PLAN = [
    ('01_gateau', scene_gateau, ['01'], 0.8, 1.0, dict(top=True)),
    ('02_table', scene_table, ['02', '03'], 1.8, 1.0, {}),
    ('03_mots', scene_mots, ['04', '05', '06'], 0.6, 1.4, dict(iris=True)),
    ('04_monte', scene_monte, ['07', '08'], 0.6, 1.0, {}),
    ('05_ciel', scene_ciel, ['09'], 1.8, 1.2, dict(top=True)),
    ('06_retour', scene_retour, [], 0.6, 3.4, {}),
    ('07_retenir', lambda c, t, d, m: refrain(c, t, 'Merci aux gens, merci à Allah.', color=ROUGE,
                                              bg=(ROSE, 0xFFF5F5)), ['10'], 0.6, 1.8, dict(no_caption=True)),
    ('08_question', lambda c, t, d, m: question_card(c, t, ['Mamie a fait un gâteau pour Nour.', 'Que peut dire Nour ?'],
                                                     figure_question),
     ['11'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
]

if __name__ == '__main__':
    scenes = film.build(PLAN)
    film.render(f'/tmp/vid/out_{film.video}', f'/tmp/vid/{film.video}.mp4')
