"""Allah est Unique — d'après docs/storyboards/croire-allah-unique.md.
Ibrahim n'est jamais montré : la caméra regarde le ciel à sa place. Au plan « ciel et terre »,
aucune lumière ni aucun rayon au centre : seulement la création."""
import math
import sys

import skia

from decors import ADAM, adult, appear, question_card, refrain
from film import Film
from kit import (W, H, C, birds, blink_at, clamp01, clouds, ease, hills, kid, lerp, mix, motes, paint, poly,
                 pop, vgrad)

OR, JAUNE = 0x8A6100, 0xFFF4D1
NUIT = (0x0E1A3A, 0x2A3F6E)


def stars(c, t, n=60, a=1.0, seed=0, ymax=430):
    for i in range(n):
        x = (i * 211 + seed * 97) % W
        y = 20 + (i * 137 + seed * 53) % ymax
        tw = 0.55 + 0.45 * math.sin(t * (1.5 + i % 4 * 0.4) + i)
        c.drawCircle(x, y, 1.2 + (i % 3) * 0.6, paint(0xFFFFFF, int(200 * tw * a)))


def bright_star(c, x, y, a, t, size=1.0):
    """L'étoile qui brille très fort : un cœur blanc et quatre branches."""
    if a <= 0:
        return
    g = skia.Paint(AntiAlias=True)
    g.setShader(skia.GradientShader.MakeRadial(skia.Point(x, y), 70 * size,
                                               [C(0xFFF6D8, int(160 * a)), C(0xFFF6D8, 0)]))
    c.drawCircle(x, y, 70 * size, g)
    s = size * (1 + 0.12 * math.sin(t * 3))
    p = skia.Path()
    for k in range(8):
        r = (34 if k % 2 == 0 else 7) * s
        ang = math.radians(k * 45 - 90)
        (p.moveTo if k == 0 else p.lineTo)(x + math.cos(ang) * r, y + math.sin(ang) * r)
    p.close()
    c.drawPath(p, paint(0xFFFBEA, int(255 * a)))
    c.drawCircle(x, y, 7 * s, paint(0xFFFFFF, int(255 * a)))


def city_night(c, t, d, m):
    """Un balcon le soir, Adam et papa de dos ; une étoile brille au-dessus des toits."""
    vgrad(c, *NUIT, 0, 520)
    stars(c, t, n=40, a=0.7)
    bright_star(c, 960, 210, 1.0, t, 1.2)
    # immeubles au loin, fenêtres allumées
    for i, x in enumerate(range(-20, W, 110)):
        h = 140 + (i * 53) % 120
        c.drawRect(skia.Rect(x, 520 - h, x + 96, 530), paint(0x1B2A4E))
        for r in range(int(h / 34)):
            for k in range(3):
                if (i * 7 + r * 3 + k) % 4 == 0:
                    c.drawRect(skia.Rect(x + 12 + k * 28, 530 - h + 18 + r * 34, x + 28 + k * 28, 530 - h + 34 + r * 34),
                               paint(0xFFD27A, 200))
    # rambarde (derrière eux), puis Adam et papa de dos, accoudés
    c.drawRect(skia.Rect(0, 470, W, 482), paint(0x5A5470))
    for x in range(20, W, 46):
        c.drawRect(skia.Rect(x, 482, x + 8, 600), paint(0x5A5470))
    c.drawRect(skia.Rect(0, 592, W, H), paint(0x3A3550))
    adult(c, 720, 760, 1.6, 0xE7B48C, 0x3B2A20, 0x4C7BD0, back=True, bob=math.sin(t * 1.5) * 0.8)
    kid(c, 520, 760, 1.45, back=True, bob=math.sin(t * 2) * 1.2, **ADAM)


def ancient_plain(c, t, d, m):
    """Une plaine d'autrefois au soir, sans personne."""
    k = ease(t / d)
    vgrad(c, mix(0xF0A868, 0x3A4A7A, k * 0.7), mix(0xFFD9A0, 0xE59A6A, k), 0, 470)
    c.drawCircle(980, 380 + 60 * k, 60, paint(0xFFE3A0, 230))
    clouds(c, t, [(150, 110, 0.7, 8), (700, 70, 0.5, 5)], color=0xFFE6CC, a=150)
    birds(c, t, n=3, y=170, speed=40, color=0x5A3A2A, seed=1)
    hills(c, 400, 90, 0xB9875E, phase=0.4, n=2)
    hills(c, 450, 70, 0x9C6E48, phase=1.9, n=3)
    c.drawRect(skia.Rect(0, 470, W, H), paint(0x8A5E3C))
    for i in range(22):   # herbes hautes qui ondulent au vent
        x = 40 + i * 58
        sw = 8 * math.sin(t * 1.6 + i * 0.7)
        c.drawLine(x, H, x + sw, 600 - (i * 37) % 60, paint(0x6E4B2E, stroke=4))
    motes(c, t, (0, 150, W, 560), n=18, color=0xFFE9C0, seed=0.4)


def sky(c, t, d, m):
    """Le même cadre de ciel : l'étoile, puis la lune, puis le soleil passent et disparaissent."""
    t_moon0, t_moon1 = m['07'][0], m['08'][1]
    t_day0, t_sun1 = m['09'][0] - 0.3, m['10'][1]
    day = clamp01((t - t_day0) / 1.5) * (1 - 0.55 * clamp01((t - m['10'][0]) / max(m['10'][1] - m['10'][0], 1)))
    top = mix(NUIT[0], 0x8CC6E6, day)
    bot = mix(NUIT[1], 0xF7D79C, day)
    vgrad(c, top, bot, 0, 560)
    stars(c, t, n=60, a=1 - day)
    # l'étoile : brille, puis s'efface pendant « Puis l'étoile a disparu »
    a_star = 1 - ease((t - m['05'][0]) / max(m['05'][1] - m['05'][0], 0.8))
    bright_star(c, 820, 170, a_star * (1 - day), t, 1.1)
    # la lune : se lève à gauche, traverse, se couche à droite
    if t_moon0 <= t <= t_moon1 + 0.5:
        k = clamp01((t - t_moon0) / (t_moon1 - t_moon0))
        mx, my = lerp(120, 1160, k), 560 - 420 * math.sin(math.pi * k)
        g = skia.Paint(AntiAlias=True)
        g.setShader(skia.GradientShader.MakeRadial(skia.Point(mx, my), 110, [C(0xEAF0FF, 90), C(0xEAF0FF, 0)]))
        c.drawCircle(mx, my, 110, g)
        c.drawCircle(mx, my, 46, paint(0xF4F1E4))
        c.drawCircle(mx - 12, my - 10, 9, paint(0xDCD7C4))
        c.drawCircle(mx + 14, my + 12, 6, paint(0xDCD7C4))
    # le soleil : se lève, grand et lumineux, puis se couche
    if t_day0 <= t <= t_sun1 + 0.5:
        k = clamp01((t - t_day0) / (t_sun1 - t_day0))
        sx, sy = lerp(160, 1120, k), 600 - 450 * math.sin(math.pi * k)
        g = skia.Paint(AntiAlias=True)
        g.setShader(skia.GradientShader.MakeRadial(skia.Point(sx, sy), 200, [C(0xFFE9A8, 170), C(0xFFE9A8, 0)]))
        c.drawCircle(sx, sy, 200, g)
        c.drawCircle(sx, sy, 70, paint(mix(0xFFE08A, 0xFF9E5E, clamp01((k - 0.6) / 0.4))))
    if day > 0:
        birds(c, t, n=3, y=200, speed=50, color=0x3A3A4A, seed=4)
    # l'horizon reste : la terre
    hills(c, 560, 60, mix(0x1F2A45, 0x7FA86A, day), phase=0.8, n=3)
    c.drawRect(skia.Rect(0, 600, W, H), paint(mix(0x182238, 0x6E9A5C, day)))


def sky_and_earth(c, t, d, m):
    """Le ciel et la terre entiers. Aucun astre, aucune lumière au centre."""
    z = 1.25 - 0.25 * ease(t / d)
    c.save(); c.translate(W / 2, H / 2); c.scale(z, z); c.translate(-W / 2, -H / 2)
    vgrad(c, 0x7DBBE3, 0xE4F3FA, -100, 470)
    clouds(c, t, [(60, 110, 0.8, 6), (1000, 150, 0.7, 5), (380, 60, 0.5, 4)], a=230)
    birds(c, t, n=4, y=160, speed=55, seed=2)
    hills(c, 400, 80, 0xA9CF8E, phase=0.3, n=2)
    hills(c, 440, 70, 0x8CC37A, phase=1.4, n=3)
    c.drawRect(skia.Rect(-200, 470, W + 200, H + 200), paint(0x7DB66A))
    p = skia.Path()   # une rivière
    p.moveTo(-100, 640); p.cubicTo(300, 560, 500, 700, 800, 600); p.cubicTo(1000, 540, 1200, 620, W + 100, 580)
    c.drawPath(p, paint(0x7EC4E8, stroke=26))
    for k, x in enumerate((90, 230, 1040, 1190)):
        c.drawRect(skia.Rect(x - 8, 400, x + 8, 480), paint(0x8B6B47))
        c.drawCircle(x + 3 * math.sin(t + k), 390, 50, paint(0x5E9B57))
    for k in range(14):
        x = 60 + (k * 89) % 1160
        y = 520 + (k * 41) % 150
        c.drawCircle(x, y, 7, paint((0xF2C14E, 0xE8705F, 0xFFFFFF, 0xB98AE0)[k % 4]))
    c.restore()


def figure_question(c, t):
    kid(c, 640, 680, 1.05, look=0.2, blink=blink_at(t, 0.4), bob=math.sin(t * 2), **ADAM)


film = Film('croire-allah-unique')
PLAN = [
    ('01_balcon', city_night, ['01'], 0.8, 1.0, dict(top=True)),
    ('02_plaine', ancient_plain, ['02', '03'], 0.6, 1.2, dict(top=True)),
    ('03_ciel', sky, ['04', '05', '06', '07', '08', '09', '10'], 0.8, 1.6, dict(top=True)),
    ('04_ciel_terre', sky_and_earth, ['11', '12', '13'], 2.0, 1.4, dict(top=True)),
    ('05_retenir', lambda c, t, d, m: refrain(c, t, 'Allah est Un, Il ne disparaît jamais.', color=OR,
                                              bg=(JAUNE, 0xFFFBEB)), ['14'], 0.6, 1.8, dict(no_caption=True)),
    ('06_question', lambda c, t, d, m: question_card(c, t, ["Dans l'histoire d'Ibrahim, qu'ont fait", "l'étoile, la lune et le soleil ?"], figure_question),
     ['15'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
]

if __name__ == '__main__':
    scenes = film.build(PLAN)
    if sys.argv[1] == 'frames':
        from kit import save_png
        import os
        os.makedirs('/tmp/vid/frames', exist_ok=True)
        for s in scenes:
            for f in (0.3, 0.8):
                save_png(s, s.duration * f, f'/tmp/vid/frames/{film.video}_{s.name}_{f}.png')
    else:
        film.render(f'/tmp/vid/out_{film.video}', f'/tmp/vid/{film.video}.mp4')
