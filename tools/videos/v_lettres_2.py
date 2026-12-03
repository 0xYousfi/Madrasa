"""Lettres arabes, niveau 3 : ر ز س ش (et la suite). Mêmes outils que v_lettres.py.
Usage : python3 v_lettres_2.py <id de la leçon> frames|render"""
import math
import sys

import skia

import v_lettres as V
from decors import appear, question_card, refrain
from film import Film
from kit import W, H, INK, blink_at, clamp01, ease, kid, paint, poly, pop, vgrad
from v_lettres import ORANGE, PECHE, draw_word, label, pair_letter, peach, repeat, shape, word_card, fig_lina

# Chaque famille : la lettre sans point, et sa sœur avec ses points (pris dans la police).
V.PAIR.update({'ra': ('ر', 'ر'), 'zay': ('ر', 'ز'), 'sin': ('س', 'س'), 'shin': ('س', 'ش')})
NAMES = {'ra': 'ra', 'zay': 'zay', 'sin': 'sine', 'shin': 'chine'}


def pomegranate(c, t):
    c.drawCircle(0, 0, 70, paint(0xC0392B))
    poly(c, [(-18, -66), (18, -66), (26, -90), (8, -78), (0, -94), (-8, -78), (-26, -90)], 0x8E2A20)
    c.drawCircle(-24, -20, 14, paint(0xE57361))


def olives(c, t):
    for k, (x, y) in enumerate(((-50, 10), (0, -14), (50, 10))):
        c.drawOval(skia.Rect(x - 26, y - 36, x + 26, y + 36), paint(0x6B8E23 if k != 1 else 0x55701C))
        c.drawCircle(x - 8, y - 14, 6, paint(0xA9C46C))
    c.drawLine(-80, -50, 80, -50, paint(0x7A5A3A, stroke=6))


def fish(c, t):
    w = math.sin(t * 4) * 8
    p = skia.Path()
    p.moveTo(-80, 0); p.cubicTo(-40, -60, 50, -50, 70, 0); p.cubicTo(50, 50, -40, 60, -80, 0); p.close()
    c.drawPath(p, paint(0x3E8FC4))
    poly(c, [(60, 0), (110, -40 + w), (110, 40 + w)], 0x2E6F99)
    c.drawCircle(-44, -10, 9, paint(0xFFFFFF)); c.drawCircle(-44, -10, 4, paint(INK))


def sun(c, t):
    for k in range(12):
        a = k * math.pi / 6 + t * 0.4
        c.drawLine(80 * math.cos(a), 80 * math.sin(a), 110 * math.cos(a), 110 * math.sin(a), paint(0xF5A524, stroke=10))
    c.drawCircle(0, 0, 64, paint(0xF7C948))


def sit_marche(c, t, d, m):
    """Un étal de marché : grenades, olives, poissons ; de petites étiquettes en arabe ; Yasmine regarde."""
    vgrad(c, 0xFFF1D6, 0xFFE2B0, 0, 430)
    c.drawRect(skia.Rect(0, 430, W, H), paint(0xC9A57A))
    z = 1 + 0.06 * ease(t / d)
    c.save(); c.translate(560, 470); c.scale(z, z)
    c.drawRect(skia.Rect(-420, -40, 420, 60), paint(0x8B5E3C))
    poly(c, [(-440, -250), (440, -250), (400, -200), (-400, -200)], 0xE8705F)
    for k, (pic, word) in enumerate(((pomegranate, 'رُمَّان'), (olives, 'زَيْتُون'), (fish, 'سَمَك'))):
        x = -270 + k * 270
        c.save(); c.translate(x, -90); c.scale(0.7, 0.7); pic(c, t); c.restore()
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(x - 90, 0, x + 90, 50), 10, 10), paint(0xFFFFFF))
        draw_word(c, word, x, 40, 40, INK)
    c.restore()
    kid(c, 1120, 680, 1.0, look=-0.8, blink=blink_at(t, 0.5), bob=math.sin(t * 2),
        skin=0xD9A47E, hair=0x2B1D14, shirt=0x3FA36B, pants=0x4A3F7A, hair_style='long')


def two_families(c, t, d, m):
    """Les deux familles côte à côte : la vague (ر ز) à droite, les dents (س ش) à gauche."""
    peach(c)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(700, 170, 1220, 720), 40, 40), paint(0xFFFFFF, 120))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(60, 170, 640, 720), 40, 40), paint(0xFFFFFF, 120))
    for k, (key, x) in enumerate((('ra', 1080), ('zay', 840), ('sin', 500), ('shin', 210))):
        sc = pop(t, 0.3 + k * 0.4)
        if sc <= 0:
            continue
        c.save(); c.translate(x, 420); c.scale(sc, sc); c.translate(-x, -420)
        pair_letter(c, key, x, 470, 220)
        c.restore()
        label(c, NAMES[key], x, 650, 46)


def pair_word(key, rid, rid_word, word, picture):
    def draw(c, t, d, m):
        peach(c)
        t0 = m[rid][0] if rid in m else -10.0
        fall = clamp01((t - t0 - 0.4) / 0.8)
        pair_letter(c, key, 340, 430, 330, dot_a=[clamp01(fall * 3)], drop=(1 - ease(fall)) * 260)
        label(c, NAMES[key], 340, 660, 60, a=int(255 * clamp01((t - t0) / 0.5)))
        if rid_word in m:
            word_card(word, rid_word, picture, cx=900, size=130)(c, t, d, m)
    return draw


def no_link(word, rid, who):
    """Après ر (ou ز), la lettre suivante ne s'y accroche pas : un petit espace s'allume."""
    def draw(c, t, d, m):
        peach(c)
        gl, w = shape(word, 200)
        draw_word(c, word, W / 2, 430, 200, INK, hi=ORANGE)
        a = appear(t, m, rid, 0.8)
        if a > 0:
            xs = [(x, x + adv) for g, x, yy, cl, adv in gl if cl == who and adv > 0]
            if xs:
                x0 = W / 2 - w / 2 + min(xa for xa, xb in xs)
                g = 0.5 + 0.5 * math.sin(t * 5)
                c.drawLine(x0 - 6, 230, x0 - 6, 470, paint(0x2F7D5B, int(255 * a * g), stroke=6))
                label(c, 'pas d\'attache !', W / 2, 620, 46, 0x2F7D5B, a=int(255 * a))
    return draw


def plan(video):
    film = Film(video)
    P = [
        ('01_situation', sit_marche, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_familles', two_families, ['02'], 0.6, 0.8, dict(iris=True, top=True)),
        ('03_ra', pair_word('ra', '03', '05', 'رُمَّان', pomegranate), ['03'], 0.6, 0.6, dict(top=True)),
        ('04_ra_repeter', repeat('ra', '04'), ['04'], 0.4, 3.0, dict(top=True)),
        ('05_ra_mot', pair_word('ra', '03', '05', 'رُمَّان', pomegranate), ['05'], 0.4, 1.0, dict(top=True)),
        ('06_zay', pair_word('zay', '06', '08', 'زَيْتُون', olives), ['06'], 0.6, 0.6, dict(top=True)),
        ('07_zay_repeter', repeat('zay', '07'), ['07'], 0.4, 3.0, dict(top=True)),
        ('08_zay_mot', pair_word('zay', '06', '08', 'زَيْتُون', olives), ['08'], 0.4, 1.0, dict(top=True)),
        ('09_attache', no_link('زَيْتُون', '09', 0), ['09'], 0.6, 1.4, dict(top=True)),
        ('10_sin', pair_word('sin', '10', '12', 'سَمَك', fish), ['10'], 0.6, 0.6, dict(top=True)),
        ('11_sin_repeter', repeat('sin', '11'), ['11'], 0.4, 3.0, dict(top=True)),
        ('12_sin_mot', pair_word('sin', '10', '12', 'سَمَك', fish), ['12'], 0.4, 1.0, dict(top=True)),
        ('13_shin', pair_word('shin', '13', '15', 'شَمْس', sun), ['13'], 0.6, 0.6, dict(top=True)),
        ('14_shin_repeter', repeat('shin', '14'), ['14'], 0.4, 3.0, dict(top=True)),
        ('15_shin_mot', pair_word('shin', '13', '15', 'شَمْس', sun), ['15'], 0.4, 1.2, dict(top=True)),
        ('16_retenir', lambda c, t, d, m: refrain(c, t, 'Une vague, et trois dents !', color=ORANGE,
                                                  bg=(PECHE, 0xFFF8F1), arabic='ر ز     س ش'), ['16'], 0.6, 1.8,
         dict(no_caption=True)),
        ('17_question', lambda c, t, d, m: question_card(c, t, ['Quel mot veut dire', '« le soleil » en arabe ?'], fig_lina),
         ['17'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]
    return film, P


if __name__ == '__main__' and len(sys.argv) > 2:
    film, PLAN = plan(sys.argv[1])
    scenes = film.build(PLAN)
    if sys.argv[2] == 'frames':
        import os
        from kit import save_png
        os.makedirs('/tmp/vid/frames', exist_ok=True)
        for s in scenes:
            save_png(s, s.duration * 0.85, f'/tmp/vid/frames/{film.video}_{s.name}_0.85.png')
        sys.exit()
    film.render(f'/tmp/vid/out_{film.video}', f'/tmp/vid/{film.video}.mp4')
