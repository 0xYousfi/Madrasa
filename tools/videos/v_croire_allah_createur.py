"""Allah m'a créé — d'après docs/storyboards/croire-allah-createur.md."""
import math
import sys

import skia

from decors import ADAM, NOUR, adult, appear, question_card, refrain
from film import Film
from kit import (W, H, birds, blink_at, clamp01, clouds, draw_arabic, ease, hills, kid, lerp, paint, palm, poly,
                 pop, vgrad)


def drawing_table(c, t, d, m):
    """Adam dessine ; le dessin apparaît trait par trait sur la grande feuille."""
    vgrad(c, 0xFFF6E6, 0xFBEBD0, 0, 470)
    c.drawRect(skia.Rect(0, 470, W, H), paint(0xE9D6B8))
    kid(c, 230, 520, 1.2, sitting=True, look=0.9, blink=blink_at(t, 0.2), bob=math.sin(t * 2) * 1.5, **ADAM)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(40, 430, 1240, 460), 10, 10), paint(0xB5804D))
    c.drawRect(skia.Rect(60, 460, 1220, 540), paint(0xA0703F))
    # crayon dans la main
    px, py = 320 + 10 * math.sin(t * 8), 400 + 6 * math.cos(t * 7)
    c.drawLine(px, py, px + 40, py - 30, paint(0xF2C14E, stroke=9))
    # la feuille
    c.save(); c.translate(600, 70); c.rotate(-3)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(0, 0, 520, 340), 6, 6), paint(0xFFFFFF))
    k = clamp01((t - 0.3) / max(m['01'][1] - 1.0, 1))
    ink = paint(0x3A3A3A, stroke=4)
    if k > 0.05:   # maison
        c.drawRect(skia.Rect(40, 170, 160, 280), paint(0xF5B971, stroke=5))
        poly(c, [(30, 175), (100, 110), (170, 175)], 0xE8705F)
    if k > 0.25:   # arbre
        c.drawLine(230, 280, 230, 200, paint(0x8B6B47, stroke=8))
        c.drawCircle(230, 180, 36, paint(0x6DAA5C))
    if k > 0.45:   # soleil
        c.drawCircle(450, 70, 30, paint(0xF2C14E))
        for a in range(0, 360, 45):
            r = math.radians(a + t * 20)
            c.drawLine(450 + math.cos(r) * 38, 70 + math.sin(r) * 38, 450 + math.cos(r) * 52, 70 + math.sin(r) * 52, paint(0xF2C14E, stroke=4))
    for j, (x, h) in enumerate(((300, 90), (350, 100), (400, 70), (440, 60))):   # la famille, en bâtons
        if k > 0.6 + j * 0.08:
            c.drawCircle(x, 280 - h, 12, ink)
            c.drawLine(x, 280 - h + 12, x, 250, ink)
            c.drawLine(x, 250, x - 10, 280, ink)
            c.drawLine(x, 250, x + 10, 280, ink)
            c.drawLine(x - 14, 280 - h + 30, x + 14, 280 - h + 30, ink)
    c.restore()
    # « ? » à la fin de la phrase
    q = pop(t, m['01'][1] - 1.4)
    if q > 0:
        c.save(); c.translate(300, 150); c.scale(q, q)
        c.drawCircle(0, 0, 42, paint(0xFFFFFF))
        from kit import draw_text, TF_TITLE
        draw_text(c, '?', -14, 20, 60, 0x8A4B00, tf=TF_TITLE)
        c.restore()


def blank_page(c, t, d, m):
    """« Tu n'existais pas encore » : une page blanche, une étiquette de nom vide."""
    vgrad(c, 0xFFFFFF, 0xF6F2EA)
    for i in range(18):
        a = 0.3 + 0.3 * math.sin(t * 1.5 + i)
        c.drawCircle((i * 173) % W, 80 + (i * 97) % 420, 2.5, paint(0xD8CBB4, int(255 * a)))
    k = appear(t, m, '03')
    c.save(); c.translate(W / 2, 300); c.scale(0.9 + 0.1 * k, 0.9 + 0.1 * k)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-220, -60, 220, 60), 18, 18), paint(0xFFFFFF))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-220, -60, 220, 60), 18, 18), paint(0xD8CBB4, int(255 * k), stroke=4))
    if int(t * 2) % 2 == 0:
        c.drawLine(-120, 25, -120, -25, paint(0x9C8A6E, int(255 * k), stroke=4))
    c.drawLine(-120, 32, 160, 32, paint(0xD8CBB4, int(255 * k), stroke=3))
    c.restore()


def world_blooms(c, t, d, m):
    """« Puis Allah t'a créé… le Créateur de toute chose » : le monde fleurit, puis la famille."""
    g = ease(t / 4)
    vgrad(c, lerp_col(0xFFFFFF, 0x9FD0E6, g), lerp_col(0xFFFFFF, 0xEAF7FB, g), 0, 470)
    sun = ease((t - 0.5) / 2)
    c.drawCircle(1050, 500 - 360 * sun, 52, paint(0xFFE08A))
    clouds(c, t, [(100, 90, 0.6, 12), (700, 140, 0.45, 9)], a=int(230 * g))
    birds(c, t, n=3, y=130, speed=60, seed=2)
    hills(c, 470, 70 * g + 1, 0x8CC37A, phase=0.5, n=2)
    c.drawRect(skia.Rect(0, 470, W, H), paint(lerp_col(0xFFFFFF, 0x7DB66A, g)))
    for k, x in enumerate((140, 360, 980, 1160)):   # les arbres poussent
        gr = ease((t - 1.0 - k * 0.4) / 1.5)
        if gr > 0:
            c.drawRect(skia.Rect(x - 8, 470 - 120 * gr, x + 8, 470), paint(0x8B6B47))
            c.drawCircle(x + 3 * math.sin(t + k), 470 - 130 * gr, 55 * gr, paint(0x5E9B57))
    for k in range(16):   # les fleurs éclosent
        sc = pop(t, 2.0 + k * 0.12)
        if sc > 0:
            x = 60 + (k * 79) % 1160
            y = 520 + (k * 37) % 120
            for a in range(0, 360, 72):
                r = math.radians(a)
                c.drawCircle(x + math.cos(r) * 8 * sc, y + math.sin(r) * 8 * sc, 6 * sc, paint((0xF2C14E, 0xE8705F, 0xFFFFFF, 0xB98AE0)[k % 4]))
            c.drawCircle(x, y, 5 * sc, paint(0xF5A524))
    # la famille d'Adam apparaît sur « papa, maman », puis Adam saute sur « Et toi aussi ! »
    f = appear(t, m, '06')
    if f > 0:
        lay = c.saveLayerAlpha(None, int(255 * f))
        adult(c, 520, 620, 1.05, 0xE7B48C, 0x3B2A20, 0x4C7BD0, beard=True, blink=blink_at(t, 0.5), mood='happy')
        adult(c, 640, 620, 1.0, 0xE7B48C, 0x3B2A20, 0xC84C6A, scarf=0x7A58B5, blink=blink_at(t, 1.2), mood='happy')
        kid(c, 740, 620, 0.85, blink=blink_at(t, 2.1), mood='happy', **NOUR)
        c.restoreToCount(lay)
    jump = appear(t, m, '07')
    if jump > 0:
        hop = abs(math.sin((t - m['07'][0]) * 6)) * 30 * clamp01(1 - (t - m['07'][0]) / 2)
        kid(c, 410, 620 - hop, 0.9, look=0.6, mood='happy', blink=blink_at(t, 3.0), **ADAM)


def lerp_col(a, b, k):
    from kit import mix
    return mix(a, b, k)


def senses(c, t, d, m):
    """« Allah t'a donné des oreilles, des yeux, et un cœur » : trois cases de BD."""
    vgrad(c, 0xFDF6EC, 0xF5E9D6)
    t0 = m['09'][0]
    span = m['09'][1] - t0
    for k, (x, col) in enumerate(((60, 0xDDF3F1), (460, 0xE1EEFF), (860, 0xFFE3E3))):
        sc = pop(t, t0 + k * span / 3.2)
        if sc <= 0:
            continue
        c.save(); c.translate(x + 180, 300); c.scale(sc, sc); c.translate(-180, -170)
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(0, 0, 360, 340), 22, 22), paint(col))
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(0, 0, 360, 340), 22, 22), paint(0x1D2B24, 60, stroke=4))
        if k == 0:   # une oreille et des ondes de son
            p = skia.Path()
            p.addArc(skia.Rect(90, 80, 210, 260), 100, 260)
            c.drawPath(p, paint(0xE7B48C, stroke=26))
            for r in range(3):
                rr = 40 + r * 34 + ((t * 40) % 34)
                q = skia.Path()
                q.addArc(skia.Rect(230 - rr, 170 - rr, 230 + rr, 170 + rr), -40, 80)
                c.drawPath(q, paint(0x0F6B63, int(200 * (1 - rr / 150)), stroke=5))
        elif k == 1:   # un œil et un papillon
            c.drawOval(skia.Rect(90, 120, 270, 220), paint(0xFFFFFF))
            c.drawOval(skia.Rect(90, 120, 270, 220), paint(0x1D2B24, stroke=5))
            c.drawCircle(180 + 14 * math.sin(t * 2), 170, 34, paint(0x6A4C3A))
            c.drawCircle(180 + 14 * math.sin(t * 2), 170, 16, paint(0x1D2B24))
            bx, by = 260 + 40 * math.sin(t * 1.3), 80 + 20 * math.cos(t * 1.7)
            fl = abs(math.sin(t * 10))
            c.drawOval(skia.Rect(bx - 22 * fl, by - 14, bx, by + 10), paint(0xF5A524))
            c.drawOval(skia.Rect(bx, by - 14, bx + 22 * fl, by + 10), paint(0xF5A524))
        else:   # un cœur qui bat
            b = 1 + 0.08 * max(0, math.sin(t * 7))
            c.save(); c.translate(180, 180); c.scale(b, b)
            p = skia.Path()
            p.moveTo(0, 60)
            p.cubicTo(-110, -10, -60, -90, 0, -40)
            p.cubicTo(60, -90, 110, -10, 0, 60)
            c.drawPath(p, paint(0xE04B5A))
            c.restore()
        c.restore()


def thanks(c, t, d, m):
    """« Pourquoi ? … On dit : Al-hamdu lillah ! »"""
    vgrad(c, 0xE3F4E8, 0xF7FBF6)
    from kit import draw_text, TF_TITLE
    q = pop(t, m['10'][0])
    if q > 0 and t < m['13'][0]:
        c.save(); c.translate(W / 2, 300 + 8 * math.sin(t * 3)); c.scale(q, q)
        draw_text(c, '?', -40, 60, 200, 0xF5A524, tf=TF_TITLE)
        c.restore()
    a = appear(t, m, '13')
    if a > 0:
        sc = pop(t, m['13'][0])
        c.save(); c.translate(W / 2, 290); c.scale(sc, sc)
        draw_arabic(c, 'الْحَمْدُ لِلَّهِ', 0, 40, 120, 0x1F6F4A, int(255 * a))
        c.restore()
        for i in range(16):
            r = math.radians(i * 22.5 + t * 30)
            rr = 220 + 20 * math.sin(t * 3 + i)
            c.drawCircle(W / 2 + math.cos(r) * rr * 1.4, 290 + math.sin(r) * rr * 0.6, 4, paint(0xF5A524, int(200 * a)))


def figure_question(c, t):
    kid(c, 640, 660, 1.15, look=0.3, blink=blink_at(t, 0.4), bob=math.sin(t * 2) * 1.5, **ADAM)
    for k in range(2):   # ses yeux brillent
        pass


film = Film('croire-allah-createur')
PLAN = [
    ('01_dessin', drawing_table, ['01'], 0.8, 1.0, {}),
    ('02_page', blank_page, ['02', '03'], 0.6, 0.8, dict(iris=True)),
    ('03_monde', world_blooms, ['04', '05', '06', '07'], 0.8, 1.2, dict(top=True)),
    ('04_sens', senses, ['08', '09'], 0.6, 1.4, dict(iris=True)),
    ('05_merci', thanks, ['10', '11', '12', '13'], 0.6, 1.2, {}),
    ('06_retenir', lambda c, t, d, m: refrain(c, t, "Allah m'a créé : Al-hamdu lillah !", arabic='الْحَمْدُ لِلَّهِ'),
     ['14'], 0.6, 1.8, dict(no_caption=True)),
    ('07_question', lambda c, t, d, m: question_card(c, t, ['Adam veut remercier Allah', 'pour ses yeux.', 'Que peut-il dire ?'], figure_question),
     ['15'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
]

if __name__ == '__main__':
    scenes = film.build(PLAN)
    if sys.argv[1] == 'frames':
        from kit import save_png
        for s in scenes:
            save_png(s, s.duration * 0.7, f'/tmp/vid/frames/{film.video}_{s.name}.png')
    else:
        film.render(f'/tmp/vid/out_{film.video}', f'/tmp/vid/{film.video}.mp4')
