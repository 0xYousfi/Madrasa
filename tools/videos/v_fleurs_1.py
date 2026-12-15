"""Le niveau 4 (les fleurs), série 1 — d'après docs/storyboards/<id>.md.
Usage : python3 v_fleurs_1.py <id de la leçon> [frames|render]

Règle absolue : ni prophète, ni ange, ni compagnon, ni personne de l'histoire sainte n'est montré,
pas même une main ou une silhouette. L'enfant (« tu ») n'est pas dessiné non plus : seulement
les décors, les objets, les animaux et la lumière."""
import math
import os
import sys

import skia

from decors import appear, kitchen, mecca, question_card, refrain
from film import Film
from kit import W, H, C, INK, clamp01, draw_arabic, ease, hills, lerp, mix, motes, paint, poly, pop, vgrad
from v_croire_allah_unique import stars
from v_jeune_arbre_1 import FOI, glow, label
from v_jeune_arbre_2 import lantern
from v_jeune_arbre_3 import mountain_night, mushaf
from v_pousse_1 import VIOLET, LAV, SIRA, SIRA_BG, heart
from v_pousse_2 import BON, BON_BG, PRAT, PRAT_BG, medina

FOI_BG = (0xE4ECFA, 0xF6F9FE)


def R(txt, color, bg):
    return lambda c, t, d, m: refrain(c, t, txt, color=color, bg=bg)


def Q(lines):
    return lambda c, t, d, m: question_card(c, t, lines)


def rrect(c, l, t_, r, b, rad, color, a=255, stroke=None):
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(l, t_, r, b), rad, rad), paint(color, a, stroke=stroke))


# ======================= Ar-Rahman, ar-Rahim =======================
def night_room(c, t, d, m):
    vgrad(c, 0x1E2A4E, 0x3A4A78, 0, 500)
    c.drawRect(skia.Rect(0, 500, W, H), paint(0x2E3556))
    # fenêtre et lune
    rrect(c, 900, 70, 1160, 290, 10, 0x4A5A88)
    vgrad(c, 0x101A38, 0x22305A, 84, 276, 914, 1146)
    c.save(); c.clipRect(skia.Rect(914, 84, 1146, 276))
    stars(c, t, n=14, seed=3, ymax=276)
    c.drawCircle(1080, 140, 30, paint(0xFFF2C6))
    c.restore()
    # lit et couverture
    rrect(c, 120, 400, 760, 560, 24, 0x6B5A8E)
    rrect(c, 130, 360, 330, 430, 30, 0xF4F0FF)
    rrect(c, 300, 420, 760, 540, 30, 0x8E7CC3)
    # table de nuit, veilleuse, bol d'eau et linge plié
    rrect(c, 800, 430, 1010, 600, 10, 0x8A6A4E)
    glow(c, 860, 380, 160 + 10 * math.sin(t * 1.5), color=0xFFD9A0, a=170)
    poly(c, [(835, 400), (885, 400), (875, 360), (845, 360)], 0xFFE3A8)
    c.drawRect(skia.Rect(855, 400, 865, 430), paint(0x5A4632))
    poly(c, [(915, 410), (995, 410), (980, 430), (930, 430)], 0xBFE3F2)
    rrect(c, 920, 396, 990, 412, 6, 0xFFFFFF)
    # le linge frais posé sur l'oreiller
    rrect(c, 180, 352, 280, 372, 8, 0xFFFFFF, a=int(255 * ease(t / 1.5)))
    motes(c, t, (120, 300, 760, 560), n=12, color=0xFFE3A8, seed=2)


def bismillah(c, t, d, m):
    vgrad(c, *FOI_BG)
    glow(c, W / 2, 260, 360, color=0xFFF2C6, a=160)
    draw_arabic(c, 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ', W / 2, 300, 74, 0x1D2B24)
    a = appear(t, m, '02', 1.6)
    label(c, 'ar-Rahman', 430, 470, 54, FOI, a=a)
    label(c, 'ar-Rahim', 850, 470, 54, FOI, a=a)
    b = appear(t, m, '04')
    if b > 0:
        heart(c, W / 2, 560, 0.7 * b, 0xE26D8A)


def hundred(c, t, d, m):
    """Cent parts en cercle ; une seule descend vers la terre (réplique 07)."""
    vgrad(c, 0xE9F0FF, 0xFFF6E6)
    hills(c, 640, 30, 0x9BCB8A, phase=0.3)
    cx, cy, rad = W / 2, 390, 165
    down = appear(t, m, '07')
    kept = appear(t, m, '06')
    glow(c, cx, cy, 260, color=0xFFF2C6, a=120 + 80 * kept)
    for k in range(100):
        ang = -math.pi / 2 + 2 * math.pi * k / 100
        x, y = cx + rad * math.cos(ang), cy + rad * math.sin(ang)
        if k == 50:
            x, y = lerp(x, cx, down), lerp(y, 640, down)
            glow(c, x, y, 40 + 20 * down, color=0xFFE3A8, a=200)
            c.drawCircle(x, y, 11 + 4 * down, paint(0xF2B84B))
            continue
        sc = pop(t, 0.2 + k * 0.012)
        c.drawCircle(x, y, 9 * sc, paint(mix(0xF6D98A, 0xF2B84B, kept)))
    if down >= 1:
        motes(c, t, (380, 560, 900, 660), n=18, color=0xFFE3A8, seed=5)


def horse(c, x, y, s, coat, hoof_up=0.0):
    c.save(); c.translate(x, y); c.scale(s, s)
    legs = [(-70, 0.0), (-40, 0.0), (55, 0.0), (85, hoof_up)]
    for lx, up in legs:
        p = paint(mix(coat, 0x000000, 0.15), stroke=18)
        c.save(); c.translate(lx, 20); c.rotate(-55 * up)
        c.drawLine(0, 0, 0, 90 - 30 * up, p)
        c.drawCircle(0, 92 - 30 * up, 11, paint(0x3A2A20))
        c.restore()
    c.drawOval(skia.Rect(-110, -60, 120, 40), paint(coat))
    poly(c, [(80, -40), (130, -130), (160, -120), (120, -20)], coat)
    c.save(); c.translate(150, -130); c.rotate(30)
    c.drawOval(skia.Rect(-26, -20, 60, 22), paint(coat))
    c.restore()
    poly(c, [(130, -150), (138, -180), (148, -150)], coat)
    c.drawCircle(160, -128, 5, paint(0x1D1D1D))
    poly(c, [(85, -60), (125, -140), (110, -60)], mix(coat, 0x000000, 0.35))
    c.drawLine(-110, -40, -150, 30, paint(mix(coat, 0x000000, 0.35), stroke=14))
    c.restore()


def meadow(c, t, d, m):
    vgrad(c, 0x9FD0E6, 0xF2F8E6, 0, 470)
    c.drawRect(skia.Rect(0, 470, W, H), paint(0x8CC27A))
    hills(c, 470, 26, 0x7DB56B, phase=1.0)
    up = appear(t, m, '09')
    horse(c, 560, 470, 1.3, 0x8A5A3A, hoof_up=up)
    horse(c, 830, 560, 0.62, 0xB07A50)
    if up > 0:
        heart(c, 820, 360, 0.45 * up, 0xE26D8A, a=int(220 * up))
    motes(c, t, (0, 300, W, 700), n=14, color=0xFFF4D0, seed=7)


def immense(c, t, d, m):
    vgrad(c, 0x1E2A4E, 0x5A6AA8)
    stars(c, t, n=80, seed=9, ymax=H)
    g = ease(t / 3)
    glow(c, W / 2, H / 2, 200 + 300 * g, color=0xFFF2C6, a=200)
    for k in range(99):
        ang = 2 * math.pi * k / 99 + t * 0.05
        r = 150 + 140 * g + 18 * math.sin(k * 1.7)
        c.drawCircle(W / 2 + r * math.cos(ang), H / 2 + r * math.sin(ang) * 0.75, 8, paint(0xF6D98A))


def plan_rahman(film):
    return [
        ('01_nuit', night_room, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_bismillah', bismillah, ['02', '03', '04'], 0.6, 0.8, dict(top=True)),
        ('03_cent_parts', hundred, ['05', '06', '07', '08'], 0.6, 0.8, dict(top=True)),
        ('04_jument', meadow, ['09'], 0.5, 1.0, dict(top=True)),
        ('05_immense', immense, ['10'], 0.5, 1.2, dict(top=True)),
        ('06_retenir', R('Allah est ar-Rahman, ar-Rahim : Sa miséricorde est immense.', FOI, FOI_BG), ['11'], 0.6, 1.8,
         dict(no_caption=True)),
        ('07_question', Q(['Allah a gardé auprès de Lui', 'quatre-vingt-dix-neuf parts de miséricorde.', 'Est-ce vrai ?']),
         ['12'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Le Ramadan =======================
def clock(c, x, y, r, t):
    c.drawCircle(x, y, r, paint(0xFFFFFF))
    c.drawCircle(x, y, r, paint(0x5A4632, stroke=6))
    mi = -math.pi / 2 + 2 * math.pi * (55 + t * 0.4) / 60
    c.drawLine(x, y, x + r * 0.8 * math.cos(mi), y + r * 0.8 * math.sin(mi), paint(INK, stroke=5))
    c.drawLine(x, y, x + r * 0.5 * math.cos(math.radians(165)), y + r * 0.5 * math.sin(math.radians(165)), paint(INK, stroke=7))


def pot(c, x, y, t):
    rrect(c, x - 110, y - 70, x + 110, y + 60, 26, 0xC8503C)
    rrect(c, x - 130, y - 84, x + 130, y - 62, 10, 0xA8402E)
    for k in range(3):
        ph = (t * 0.6 + k / 3) % 1
        c.drawCircle(x - 50 + 50 * k + 12 * math.sin(t * 2 + k), y - 100 - 120 * ph, 18 + 10 * ph,
                     paint(0xFFFFFF, int(150 * (1 - ph))))


def iftar_kitchen(c, t, d, m):
    kitchen(c, t, morning=False)
    clock(c, 1000, 380, 56, t)
    rrect(c, 300, 470, 980, 500, 8, 0x9C7A52)
    pot(c, 640, 400, t)


def crescent_sky(c, t, d, m):
    vgrad(c, 0x16244A, 0x3A4F86)
    stars(c, t, n=70, seed=4)
    hills(c, 600, 30, 0x1E2A40, phase=0.7)
    x, y = 640, 300
    glow(c, x, y, 220, color=0xFFF2C6, a=120)
    a, b = skia.Path(), skia.Path()
    a.addCircle(x, y, 100); b.addCircle(x + 42, y - 22, 92)
    c.drawPath(skia.Op(a, b, skia.PathOp.kDifference_PathOp), paint(0xFFF2C6))


def day_sky(c, t, d, m):
    """De l'aube au coucher du soleil, au rythme de la réplique 04."""
    s = clamp01((t - m['04'][0]) / max(0.1, m['04'][1] - m['04'][0])) if '04' in m else 0.5
    top = mix(mix(0x7C86B8, 0x9FD0E6, min(1, s * 3)), 0xF08A5D, max(0, s * 3 - 2))
    vgrad(c, top, mix(0xFFE2B5, 0xFFD9A0, s), 0, 520)
    c.drawRect(skia.Rect(0, 520, W, H), paint(0xE8CB98))
    ang = math.pi * (1 - s)
    sx, sy = W / 2 + 480 * math.cos(ang), 520 - 360 * math.sin(ang)
    glow(c, sx, sy, 140, color=0xFFE3A8, a=200)
    c.drawCircle(sx, sy, 52, paint(mix(0xFFD25A, 0xF07A4A, max(0, s * 2 - 1))))
    hills(c, 520, 22, 0xD9B98A, phase=0.2)
    label(c, 'aube', 160, 600, 36, INK, a=1 - s)
    label(c, 'coucher du soleil', 1080, 600, 36, INK, a=s)


def book_light(c, t, d, m):
    vgrad(c, *PRAT_BG)
    glow(c, W / 2, 340, 300, color=0xFFF2C6, a=200)
    c.drawCircle(980, 150, 60, paint(0xFFF2C6))
    c.drawCircle(1004, 138, 54, paint(PRAT_BG[0]))
    rrect(c, 500, 260, 780, 480, 14, 0x1F6F4A)
    rrect(c, 520, 280, 760, 460, 10, 0xE2B45A, stroke=5)
    draw_arabic(c, 'القُرْآن', W / 2, 390, 56, 0xFFF2C6)
    motes(c, t, (380, 160, 900, 520), n=20, color=0xFFE3A8, seed=3)


def dates(c, x, y, s, fresh, a=1.0):
    col = 0xC8662E if fresh else 0x6A3A22
    for k in range(3):
        c.save(); c.translate(x + (k - 1) * 46 * s, y + (k % 2) * 8 * s); c.rotate(-20 + 20 * k)
        c.drawOval(skia.Rect(-20 * s, -32 * s, 20 * s, 32 * s), paint(col, int(255 * a)))
        if not fresh:
            c.drawLine(-6 * s, -18 * s, 4 * s, 16 * s, paint(0x4A2614, int(255 * a), stroke=3))
        c.restore()


def iftar_table(c, t, d, m):
    vgrad(c, 0xF6B26B, 0xFBD9A0, 0, 420)
    c.drawRect(skia.Rect(0, 420, W, H), paint(0xE9D6B8))
    c.drawCircle(1050, 300, 70, paint(0xF07A4A))
    hills(c, 420, 20, 0xD99A6A, phase=0.4)
    rrect(c, 120, 470, 1160, 520, 10, 0x9C7A52)
    for k, (rid, x) in enumerate((('08', 340), ('09', 640), ('10', 940))):
        a = appear(t, m, rid)
        if a <= 0:
            continue
        c.drawOval(skia.Rect(x - 120, 440, x + 120, 485), paint(0xFFFFFF, int(255 * a)))
        if rid == '10':
            poly(c, [(x - 40, 300), (x + 40, 300), (x + 30, 460), (x - 30, 460)], 0xCFE9F5, int(230 * a))
            poly(c, [(x - 36, 340), (x + 36, 340), (x + 30, 456), (x - 30, 456)], 0x8CC8E6, int(230 * a))
        else:
            dates(c, x, 420, 1.3, fresh=(rid == '08'), a=a)
        label(c, ('dattes fraîches', 'dattes sèches', "de l'eau")[k], x, 580, 38, PRAT, a=a)


def two_lights(c, t, d, m):
    vgrad(c, 0x1E2A4E, 0x3A4F86)
    stars(c, t, n=50, seed=6)
    for rid, x, txt in (('12', 380, 'rompre le jeûne'), ('13', 900, 'rencontrer son Seigneur')):
        a = appear(t, m, rid)
        lantern(c, x, 330, 1.6, a)
        label(c, txt, x, 520, 34, 0xFFF2C6, a=a)
    label(c, '2', W / 2, 200, 90, 0xFFF2C6, a=appear(t, m, '11'))


def plan_ramadan(film):
    return [
        ('01_cuisine', iftar_kitchen, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_croissant', crescent_sky, ['02', '03'], 0.6, 0.6, dict(top=True)),
        ('03_journee', day_sky, ['04', '05'], 0.4, 0.6, dict(top=True)),
        ('04_coran', book_light, ['06'], 0.5, 0.6, dict(top=True)),
        ('05_iftar', iftar_table, ['07', '08', '09', '10'], 0.5, 0.8, dict(top=True)),
        ('06_deux_joies', two_lights, ['11', '12', '13'], 0.5, 1.0, dict(top=True)),
        ('07_retenir', R('Au Ramadan, j\'apprends la patience.', PRAT, PRAT_BG), ['14'], 0.6, 1.8, dict(no_caption=True)),
        ('08_question', Q(["À l'iftar, le Prophète ﷺ", 'commençait par des dattes.', 'Est-ce vrai ?']), ['15'], 0.5, 2.2,
         dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= An-Nasr =======================
def finish_line(c, t, d, m):
    vgrad(c, 0x9FD0E6, 0xE7F5FA, 0, 430)
    c.drawRect(skia.Rect(0, 430, W, H), paint(0x7DB56B))
    poly(c, [(560, 430), (720, 430), (1000, H), (280, H)], 0xD9825A)
    for k in range(1, 4):
        x0, x1 = lerp(560, 280, 0), lerp(720, 1000, 0)
        c.drawLine(lerp(560, 280, 0) + (x1 - x0) * k / 4, 430, lerp(280, 1000, k / 4), H, paint(0xFFFFFF, 200, stroke=4))
    # banderole d'arrivée
    c.drawLine(380, 200, 380, 520, paint(0x5A4632, stroke=10))
    c.drawLine(900, 200, 900, 520, paint(0x5A4632, stroke=10))
    rrect(c, 380, 200, 900, 270, 6, 0xFFFFFF)
    for k in range(13):
        c.drawRect(skia.Rect(380 + k * 40, 200 + (k % 2) * 35, 420 + k * 40, 235 + (k % 2) * 35), paint(INK))
    for k in range(24):
        ph = (t * 0.5 + k * 0.137) % 1
        x = (k * 173) % W
        c.drawRect(skia.Rect(x, ph * H, x + 12, ph * H + 18), paint((0xF2C14E, 0xE26D8A, 0x4C7BD0, 0x3FA36B)[k % 4]))
    sc = pop(t, 0.8)
    if sc > 0:
        c.save(); c.translate(640, 400); c.scale(sc, sc)
        poly(c, [(-40, -110), (0, -40), (40, -110)], 0x4C7BD0)
        c.drawCircle(0, 0, 54, paint(0xF2C14E)); c.drawCircle(0, 0, 40, paint(0xE2A63A, stroke=5))
        c.restore()


def open_city(c, t, d, m):
    """La Mecque, portes ouvertes ; des chemins de lumière arrivent de partout (aucune personne)."""
    mecca(c, t, warm=0.4)
    crowd = appear(t, m, '05')
    for k in range(5):
        x0 = (100, 300, 640, 980, 1180)[k]
        p = skia.Path(); p.moveTo(x0, H); p.quadTo((x0 + 640) / 2, 600, 640, 470)
        c.drawPath(p, paint(0xFFE3A8, int(140 * appear(t, m, '04')), stroke=10))
        for j in range(int(10 * crowd)):
            u = (t * 0.25 + j / 10 + k * 0.07) % 1
            x = (1 - u) ** 2 * x0 + 2 * (1 - u) * u * (x0 + 640) / 2 + u * u * 640
            y = (1 - u) ** 2 * H + 2 * (1 - u) * u * 600 + u * u * 470
            glow(c, x, y, 18, color=0xFFF2C6, a=220)


def three_words(c, t, d, m):
    vgrad(c, LAV, 0xF8F4FF)
    q = appear(t, m, '06') * (1 - appear(t, m, '09'))
    if q > 0:
        label(c, '?', W / 2, 330, 160, VIOLET, a=q)
        no = appear(t, m, '08')
        label(c, 'Se vanter', W / 2, 470, 56, INK, a=appear(t, m, '07') * q)
        if no > 0:
            c.drawLine(470, 452, 470 + 340 * no, 452, paint(0xC84C6A, int(255 * q), stroke=8))
    for k, (txt, ar) in enumerate((('glorifier', 'سُبْحَانَ اللَّهِ'), ('louer', 'الحَمْدُ لِلَّهِ'),
                                  ('demander pardon', 'أَسْتَغْفِرُ اللَّهَ'))):
        a = appear(t, m, '09', 0.8 * k)
        if a <= 0:
            continue
        x = 300 + 340 * k
        glow(c, x, 300, 150, color=0xFFF2C6, a=200 * a)
        draw_arabic(c, ar, x, 320, 44, VIOLET, a=int(255 * a))
        label(c, txt, x, 420, 40, INK, a=a)
    motes(c, t, (0, 100, W, 600), n=16, color=0xE9DDFF, seed=8)


def plan_nasr(film):
    return [
        ('01_course', finish_line, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_sourate', mushaf(film, 110, '02'), ['02'], 0.6, 0.8, dict(top=True)),
        ('03_victoire', open_city, ['03', '04', '05'], 0.6, 0.8, dict(top=True)),
        ('04_que_faire', three_words, ['06', '07', '08', '09', '10'], 0.5, 1.0, dict(top=True)),
        ('05_retenir', R('Quand je réussis, je dis : al-hamdu lillah !', VIOLET, (LAV, 0xF8F4FF)), ['11'], 0.6, 1.8,
         dict(no_caption=True)),
        ('06_question', Q(['Dans an-Nasr, Allah demande au Prophète ﷺ', "de célébrer Sa gloire et d'implorer Son pardon.", 'Est-ce vrai ?']), ['12'], 0.5, 2.2,
         dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= La colère =======================
BRICKS = (0xE24C4C, 0x4C7BD0, 0xF2C14E, 0x3FA36B, 0x8E6CC9)


def broken_tower(c, t, d, m):
    vgrad(c, 0xFFF1E6, 0xFBE3D0, 0, 500)
    c.drawRect(skia.Rect(0, 500, W, H), paint(0xC9A27A))
    rrect(c, 0, 520, W, 540, 0, 0xB08A62)
    fall = ease(t / 1.2)
    for k in range(12):
        x0, y0 = 640 - 40, 480 - k * 42
        x1, y1 = 320 + (k * 97) % 640, 560 + (k * 37) % 120
        x, y = lerp(x0, x1, fall), lerp(y0, y1, fall)
        c.save(); c.translate(x, y); c.rotate(fall * ((k * 47) % 90 - 45))
        rrect(c, -40, -20, 40, 20, 4, BRICKS[k % 5])
        c.restore()
    red = clamp01((t - 1.5) / 3)
    c.drawRect(skia.Rect(0, 0, W, H), paint(0xFF3B3B, int(70 * red)))


def advice_street(c, t, d, m):
    medina(c, t)
    n = sum(1 for rid, dl in (('04', 1.2), ('06', 0.0), ('06', 1.5)) if appear(t, m, rid, dl) > 0.5)
    for k in range(n):
        y = 250 + k * 90
        a = 1.0
        rrect(c, 300, y - 50, 980, y + 20, 30, 0xFFFFFF, a=230)
        label(c, 'Ne te mets pas en colère.', W / 2, y, 46, BON, a=a)


def true_strong(c, t, d, m):
    vgrad(c, *BON_BG)
    a1, a2 = appear(t, m, '08'), appear(t, m, '09')
    if a1 > 0:
        rrect(c, 120, 220, 600, 480, 24, 0xFFFFFF, a=int(255 * a1))
        label(c, 'gagner la bagarre', 360, 360, 44, INK, a=a1)
        if a2 > 0:
            c.drawLine(160, 340, 160 + 400 * a2, 340, paint(0xC84C6A, stroke=8))
    if a2 > 0:
        rrect(c, 680, 220, 1160, 480, 24, 0xFFFFFF, a=int(255 * a2))
        glow(c, 920, 340, 200 * a2, color=0xFFF2C6, a=160)
        label(c, 'se maîtriser', 920, 360, 50, BON, a=a2)
        poly(c, [(880, 260), (900, 230), (920, 255), (940, 230), (960, 260)], 0xF2C14E, int(255 * a2))
    label(c, 'Le vrai fort ?', W / 2, 590, 60, BON, a=appear(t, m, '07'))


def flame(c, x, y, s, t, cool):
    col = mix(0xE8402E, 0x4C9BE0, cool)
    inner = mix(0xF6B53A, 0xBFE3F2, cool)
    w = 1 + 0.08 * math.sin(t * 9) * (1 - cool)
    for color, k in ((col, 1.0), (inner, 0.55)):
        p = skia.Path()
        p.moveTo(x, y - 200 * s * k * w)
        p.cubicTo(x + 110 * s * k, y - 90 * s * k, x + 90 * s * k, y, x, y)
        p.cubicTo(x - 90 * s * k, y, x - 110 * s * k, y - 90 * s * k, x, y - 200 * s * k * w)
        c.drawPath(p, paint(color))


def calm(c, t, d, m):
    cool = appear(t, m, '11')
    vgrad(c, mix(0xFFE3E3, 0xE4ECFA, cool), mix(0xFFF5F5, 0xF6F9FE, cool))
    sit = appear(t, m, '12')
    s = lerp(1.6, 0.8, cool)
    flame(c, 640, 470 - 60 * sit, s, t, cool)
    if cool > 0:
        label(c, "a'oudhou billahi mina ch-chaytani r-rajim", W / 2, 650, 40, 0x2F5DA8, a=cool)
    if sit > 0:
        rrect(c, 470, 470, 810, 560, 40, 0x8E6CC9, a=int(255 * sit))
        rrect(c, 500, 450, 780, 490, 30, 0xA98BDB, a=int(255 * sit))


def plan_colere(film):
    return [
        ('01_tour', broken_tower, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_medine', advice_street, ['02', '03', '04', '05', '06'], 0.6, 0.8, dict(top=True)),
        ('03_vrai_fort', true_strong, ['07', '08', '09'], 0.5, 0.8, dict(top=True)),
        ('04_calme', calm, ['10', '11', '12'], 0.5, 1.0, dict(top=True)),
        ('05_retenir', R('Le vrai fort, c\'est celui qui garde son calme.', BON, BON_BG), ['13'], 0.6, 1.8,
         dict(no_caption=True)),
        ('06_question', Q(['Ton cousin a cassé ta tour,', 'et la colère monte.', 'Que fais-tu ?']), ['14'], 0.5, 2.2,
         dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Les premiers musulmans =======================
def canteen(c, t, d, m):
    vgrad(c, 0xF3EBDD, 0xEADFCB, 0, 420)
    c.drawRect(skia.Rect(0, 420, W, H), paint(0xD9C3A0))
    for k in range(6):
        rrect(c, 60 + k * 200, 120, 220 + k * 200, 300, 8, 0xBFE3F2, a=150)
    rrect(c, 80, 430, 1200, 470, 8, 0x9C7A52)
    for k, mine in enumerate((False, True, False)):
        x = 280 + k * 360
        sc = 1.15 if mine else 0.9
        c.save(); c.translate(x, 520 if mine else 470); c.scale(sc, sc)
        rrect(c, -140, -60, 140, 60, 12, 0xF2F2F2)
        c.drawCircle(-60, 0, 40, paint(0xFFFFFF))
        if mine:
            c.drawOval(skia.Rect(-90, -20, -30, 20), paint(0xF2C14E))
            c.drawCircle(-60, 0, 14, paint(0x3FA36B))
        else:
            c.drawOval(skia.Rect(-90, -16, -30, 16), paint(0xC8503C))
        rrect(c, 20, -40, 120, -4, 8, 0xE26D8A if not mine else 0x8CC27A)
        rrect(c, 20, 6, 120, 40, 8, 0xF6D98A)
        c.restore()
    label(c, '?', 1040, 330, 120, 0x8A4B00, a=pop(t, 1.0))


def hira_then_town(c, t, d, m):
    mountain_night(c, t, d, m, cave_light=1.0)


NAMES = (('03', 'Khadija'), ('04', 'Ali'), ('06', 'Zayd'), ('07', 'Abou Bakr'))


def plaque(c, x, y, name, a):
    """Un nom écrit sur une petite tablette : seulement le nom, aucune lampe ni lumière à sa place
    (une lumière qui « jouerait » la personne est un symbole réservé au comité)."""
    if a <= 0:
        return
    c.save(); c.translate(x, y + 30 * (1 - a))
    rrect(c, -120, -55, 120, 55, 14, 0xF3E6C8, a=int(255 * a))
    rrect(c, -120, -55, 120, 55, 14, 0x9C7A4E, a=int(255 * a), stroke=4)
    c.restore()
    label(c, name, x, y + 30 * (1 - a) + 15, 42, 0x6B4A1E, a=a)


def four_lamps(c, t, d, m):
    """Les premiers croyants : leurs noms, l'un après l'autre, sur des tablettes."""
    vgrad(c, 0x16244A, 0x3A4F86)
    stars(c, t, n=50, seed=2)
    for k, (rid, name) in enumerate(NAMES):
        plaque(c, 220 + k * 280, 380, name, appear(t, m, rid))


def friends(c, t, d, m):
    four_lamps(c, t, d, {k: v for k, v in m.items()} | {'03': (-9, 0), '04': (-9, 0), '06': (-9, 0), '07': (-9, 0)})
    # « plusieurs sont devenus musulmans » : un trait d'encre relie peu à peu les noms
    p = appear(t, m, '08', 1.0)
    if p > 0:
        x0, x1 = 220, 220 + 3 * 280
        c.drawLine(x0, 470, lerp(x0, x1, ease(p)), 470, paint(0xF6D98A, int(220 * p), stroke=5))


def sandals(c, x, y, a):
    """Une paire de sandales posée devant la porte : un objet, jamais une personne."""
    for dx in (-9, 9):
        c.drawOval(skia.Rect(x + dx - 7, y - 16, x + dx + 7, y + 16), paint(0x8A5A32, int(255 * a)))
        c.drawLine(x + dx - 6, y - 4, x + dx + 6, y - 4, paint(0x5A3A1E, int(255 * a), stroke=3))


def arqam(c, t, d, m):
    medina(c, t, night=1.0, door=0.0)
    glow(c, 640, 330, 260, color=0xFFD27A, a=150)
    lantern(c, 640, 300, 1.2, 1.0)   # au-dessus de la porte, sans la toucher
    few = appear(t, m, '10')
    for k in range(5):   # « ils n'étaient pas nombreux » : quelques paires de sandales devant la porte
        sandals(c, 520 + k * 60, 640, few)
    kept = appear(t, m, '11')
    if kept > 0:
        glow(c, 640, 300, 200 + 80 * kept, color=0xFFF2C6, a=200 * kept)


def plan_premiers(film):
    return [
        ('01_cantine', canteen, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_hira', hira_then_town, ['02'], 0.6, 0.6, dict(top=True)),
        ('03_lampes', four_lamps, ['03', '04', '05', '06', '07'], 0.5, 0.8, dict(top=True)),
        ('04_amis', friends, ['08'], 0.4, 1.2, dict(top=True)),
        ('05_arqam', arqam, ['09', '10', '11'], 0.5, 1.0, dict(top=True)),
        ('06_retenir', R('Même peu nombreux, on garde sa foi.', SIRA, SIRA_BG), ['12'], 0.6, 1.8, dict(no_caption=True)),
        ('07_question', Q(['Qui a cru en premier', 'au Prophète ﷺ ?']), ['13'], 0.5, 2.2,
         dict(no_caption=True, fade_out=0.8)),
    ]


PLANS = {'croire-rahman-rahim': plan_rahman, 'pratique-ramadan': plan_ramadan, 'coran-an-nasr': plan_nasr,
         'bon-caractere-colere': plan_colere, 'sira-premiers-musulmans': plan_premiers}
DESERT = ('victoire', 'medine', 'hira', 'arqam')

if __name__ == '__main__':
    video = sys.argv[1]
    film = Film(video)
    scenes = film.build(PLANS[video](film))
    if sys.argv[2] == 'frames':
        from kit import save_png
        os.makedirs('/tmp/vid/frames', exist_ok=True)
        for s in scenes:
            for f in (0.35, 0.85):
                save_png(s, s.duration * f, f'/tmp/vid/frames/{video}_{s.name}_{f}.png')
        print(round(sum(s.duration for s in scenes), 1), 's')
    else:
        amb, t = [], 0
        for s in scenes:
            if any(k in s.name for k in DESERT):
                amb.append((t, t + s.duration))
            t += s.duration
        film.render(f'/tmp/vid/out_{video}', f'/tmp/vid/{video}.mp4', ambiance=amb)
