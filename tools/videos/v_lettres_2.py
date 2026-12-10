"""Lettres arabes, niveau 3 : ر ز س ش (et la suite). Mêmes outils que v_lettres.py.
Usage : python3 v_lettres_2.py <id de la leçon> frames|render"""
import math
import sys

import skia

import v_lettres as V
from decors import appear, question_card, refrain
from film import Film
from kit import W, H, INK, blink_at, clamp01, ease, kid, mix, paint, poly, pop, vgrad
from v_pousse_1 import question_mark
from v_lettres import ORANGE, PECHE, draw_word, label, pair_letter, peach, repeat, shape, word_card, fig_lina

# Chaque famille : la lettre sans point, et sa sœur avec ses points (pris dans la police).
V.PAIR.update({'ra': ('ر', 'ر'), 'zay': ('ر', 'ز'), 'sin': ('س', 'س'), 'shin': ('س', 'ش'),
               'sad': ('ص', 'ص'), 'dad': ('ص', 'ض'), 'tta': ('ط', 'ط'), 'dha': ('ط', 'ظ')})
NAMES = {'ra': 'ra', 'zay': 'zay', 'sin': 'sine', 'shin': 'chine', 'sad': 'sad', 'dad': 'dad', 'tta': 'ta', 'dha': 'dha'}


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


def box(c, t):
    c.drawRect(skia.Rect(-80, -40, 80, 60), paint(0xB98E62))
    poly(c, [(-90, -40), (90, -40), (70, -70), (-70, -70)], 0xD9A97A)
    c.drawRect(skia.Rect(-10, -70, 10, 60), paint(0xE8705F))


def frog(c, t):
    j = abs(math.sin(t * 3)) * 16
    c.save(); c.translate(0, -j)
    c.drawOval(skia.Rect(-80, -40, 80, 60), paint(0x5FA36B))
    for x in (-40, 40):
        c.drawCircle(x, -44, 24, paint(0x5FA36B)); c.drawCircle(x, -46, 12, paint(0xFFFFFF)); c.drawCircle(x, -46, 6, paint(INK))
    m = skia.Path(); m.addArc(skia.Rect(-40, -10, 40, 30), 20, 140)
    c.drawPath(m, paint(INK, stroke=4))
    c.restore()


def drum(c, t):
    c.drawRect(skia.Rect(-80, -30, 80, 60), paint(0xC0504D))
    c.drawOval(skia.Rect(-80, -55, 80, -5), paint(0xF4E3C2))
    for k in range(5):
        c.drawLine(-80 + k * 40, -30, -60 + k * 40, 60, paint(0xF2C14E, stroke=4))
    hit = abs(math.sin(t * 4))
    c.drawLine(60, -120 + 30 * hit, 10, -40, paint(0x8B6B47, stroke=8))


def envelope(c, t):
    c.drawRect(skia.Rect(-100, -60, 100, 60), paint(0xFFFFFF))
    c.drawRect(skia.Rect(-100, -60, 100, 60), paint(0xB8C2CC, stroke=4))
    poly(c, [(-100, -60), (0, 10), (100, -60)], 0xE6EBEF)
    c.drawLine(-100, -60, 0, 10, paint(0xB8C2CC, stroke=4)); c.drawLine(100, -60, 0, 10, paint(0xB8C2CC, stroke=4))


def sit_livre(c, t, d, m):
    """Un livre d'images ouvert : une grenouille, un tambour, une boîte ; Lina regarde."""
    vgrad(c, 0xFFF6E6, 0xFBEBD0, 0, 430)
    c.drawRect(skia.Rect(0, 430, W, H), paint(0xB5804D))
    c.save(); c.translate(560, 440)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-380, -230, 380, 160), 16, 16), paint(0xFFFFFF))
    c.drawLine(0, -230, 0, 160, paint(0xD9D0C0, stroke=4))
    for k, (pic, x, y) in enumerate(((frog, -190, -60), (drum, 190, -60), (box, -190, 110))):
        c.save(); c.translate(x, y); c.scale(0.7, 0.7); pic(c, t); c.restore()
    c.restore()
    kid(c, 1120, 680, 1.0, look=-0.8, blink=blink_at(t, 0.5), bob=math.sin(t * 2),
        skin=0xC99A73, hair=0x2B1D14, shirt=0x8E6CC9, pants=0x4A3F7A, hair_style='long')


def heavy_families(c, t, d, m):
    """Les lettres lourdes : la boucle et la dent (ص ض), la boucle et le bâton (ط ظ). Une grosse voix !"""
    peach(c)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(700, 170, 1220, 720), 40, 40), paint(0xFFFFFF, 120))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(60, 170, 640, 720), 40, 40), paint(0xFFFFFF, 120))
    for k, (key, x) in enumerate((('sad', 1090), ('dad', 830), ('tta', 500), ('dha', 220))):
        sc = pop(t, 0.3 + k * 0.4)
        if sc <= 0:
            continue
        c.save(); c.translate(x, 420); c.scale(sc, sc); c.translate(-x, -420)
        pair_letter(c, key, x, 470, 200)
        c.restore()
        label(c, NAMES[key], x, 650, 46)
    for r in range(3):   # la grosse voix
        rr = 40 + r * 26 + ((t * 40) % 26)
        q = skia.Path(); q.addArc(skia.Rect(W / 2 - rr, 120 - rr, W / 2 + rr, 120 + rr), 200, 140)
        c.drawPath(q, paint(ORANGE, int(160 * (1 - r / 3)), stroke=6))


def plan_lourdes(film):
    return [
        ('01_situation', sit_livre, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_familles', heavy_families, ['02'], 0.6, 0.8, dict(iris=True, top=True)),
        ('03_sad', pair_word('sad', '03', '05', 'صُنْدُوق', box), ['03'], 0.6, 0.6, dict(top=True)),
        ('04_sad_repeter', repeat('sad', '04'), ['04'], 0.4, 3.0, dict(top=True)),
        ('05_sad_mot', pair_word('sad', '03', '05', 'صُنْدُوق', box), ['05'], 0.4, 1.0, dict(top=True)),
        ('06_dad', pair_word('dad', '06', '08', 'ضِفْدَع', frog), ['06'], 0.6, 0.6, dict(top=True)),
        ('07_dad_repeter', repeat('dad', '07'), ['07'], 0.4, 3.0, dict(top=True)),
        ('08_dad_mot', pair_word('dad', '06', '08', 'ضِفْدَع', frog), ['08'], 0.4, 1.0, dict(top=True)),
        ('09_ta', pair_word('tta', '09', '11', 'طَبْل', drum), ['09'], 0.6, 0.6, dict(top=True)),
        ('10_ta_repeter', repeat('tta', '10'), ['10'], 0.4, 3.0, dict(top=True)),
        ('11_ta_mot', pair_word('tta', '09', '11', 'طَبْل', drum), ['11'], 0.4, 1.0, dict(top=True)),
        ('12_dha', pair_word('dha', '12', '14', 'ظَرْف', envelope), ['12'], 0.6, 0.6, dict(top=True)),
        ('13_dha_repeter', repeat('dha', '13'), ['13'], 0.4, 3.0, dict(top=True)),
        ('14_dha_mot', pair_word('dha', '12', '14', 'ظَرْف', envelope), ['14'], 0.4, 1.2, dict(top=True)),
        ('15_retenir', lambda c, t, d, m: refrain(c, t, 'Une boucle et une dent, une boucle et un bâton.', color=ORANGE,
                                                  bg=(PECHE, 0xFFF8F1), arabic='ص ض     ط ظ'), ['15'], 0.6, 1.8, dict(no_caption=True)),
        ('16_question', lambda c, t, d, m: question_card(c, t, ['Quel mot veut dire', '« la grenouille » en arabe ?'], fig_lina),
         ['16'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


# ---------- Les voyelles ----------

def sit_coran(c, t, d, m):
    vgrad(c, 0xFFF6E6, 0xFBEBD0, 0, 430)
    c.drawRect(skia.Rect(0, 430, W, H), paint(0xB5804D))
    c.save(); c.translate(560, 420)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-300, -200, 300, 160), 14, 14), paint(0xFFFDF5))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-286, -186, 286, 146), 12, 12), paint(0xC9A24A, stroke=4))
    draw_word(c, 'بِسْمِ اللَّهِ', 0, -40, 80, INK)
    c.restore()
    g = 0.6 + 0.4 * math.sin(t * 2)
    c.drawCircle(700, 360, 90, paint(0x8B6B47, stroke=10))   # une loupe sur les petits signes
    c.drawLine(764, 424, 840, 500, paint(0x8B6B47, stroke=16))
    c.drawCircle(700, 360, 84, paint(0xFFFFFF, int(60 * g)))
    kid(c, 1120, 680, 1.0, look=-0.8, blink=blink_at(t, 0.5), bob=math.sin(t * 2),
        skin=0xC99A73, hair=0x2B1D14, shirt=0x8E6CC9, pants=0x4A3F7A, hair_style='long')


def vowel(word, sound, rid, x=W / 2, size=300):
    """La lettre avec sa voyelle (en couleur), et le son en dessous."""
    def draw(c, t, d, m):
        peach(c)
        a = appear(t, m, rid, 0.2)
        draw_word(c, word, x, 440, size, INK, hi=ORANGE)
        label(c, sound, x, 700, 70, a=int(255 * a))
    return draw


def kasra_hamza(c, t, d, m):
    """بِ, bi ; puis (06b) la hamza de l'alif passe aussi dessous : إِ, i."""
    peach(c)
    k = appear(t, m, '06b', 0.2) if '06b' in m else 0.0
    x = V.lerp(W / 2, 880, k)
    draw_word(c, 'بِ', x, 440, 300, INK, hi=ORANGE)
    label(c, 'bi', x, 700, 70, a=int(255 * appear(t, m, '06', 0.2)))
    if k > 0:
        draw_word(c, 'إِ', 400, 440, 300, 0x26A05E, a=int(255 * k))
        label(c, 'i', 400, 700, 70, a=int(255 * k))


def mute_ba(c, t, d, m):
    peach(c)
    draw_word(c, 'ب', W / 2, 470, 300, mix(INK, 0xFFFFFF, 0.4))
    question_mark(c, 860, 220, pop(t, 0.8))


def three_rows(word_list, rid):
    def draw(c, t, d, m):
        peach(c)
        for k, (w, s) in enumerate(word_list):
            x = 980 - k * 340
            a = appear(t, m, rid, 0.3 + k * 0.6)
            draw_word(c, w, x, 430, 220, INK, hi=ORANGE)
            label(c, s, x, 620, 60, a=int(255 * a))
    return draw


def plan_voyelles(film):
    return [
        ('01_situation', sit_coran, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_muette', mute_ba, ['02'], 0.6, 0.8, dict(iris=True, top=True)),
        ('03_fatha', vowel('بَ', 'ba', '04'), ['03', '04'], 0.6, 0.8, dict(top=True)),
        ('04_kasra', kasra_hamza, ['05', '06', '06b'], 0.6, 0.8, dict(top=True)),
        ('05_damma', vowel('بُ', 'bou', '08'), ['07', '08'], 0.6, 0.8, dict(top=True)),
        ('06_lire', three_rows([('بَ', 'ba'), ('بِ', 'bi'), ('بُ', 'bou')], '09'), ['09', '10'], 0.6, 0.8, dict(top=True)),
        ('07_essaie', three_rows([('تَ', 'ta'), ('تِ', 'ti'), ('تُ', 'tou')], '11'), ['11'], 0.4, 3.0, dict(top=True)),
        ('08_retenir', lambda c, t, d, m: refrain(c, t, 'Fatha « a », kasra « i », damma « ou ».', color=ORANGE,
                                                  bg=(PECHE, 0xFFF8F1), arabic='بَ   بِ   بُ'), ['12'], 0.6, 1.8, dict(no_caption=True)),
        ('09_question', lambda c, t, d, m: question_card(c, t, ['Comment se lit', 'بِ ?'], fig_lina),
         ['13'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


def plan(video):
    film = Film(video)
    V.faconner(video)
    if video == 'arabe-lettres-sad-dad-ta-dha':
        return film, plan_lourdes(film)
    if video == 'arabe-voyelles':
        return film, plan_voyelles(film)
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
