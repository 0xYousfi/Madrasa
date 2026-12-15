"""Le niveau 4 (les fleurs), série 4 — d'après docs/storyboards/<id>.md.
Usage : python3 v_fleurs_4.py <id de la leçon> [frames|render]

Règle absolue : ni prophète, ni ange, ni compagnon, ni personne de l'histoire sainte n'est montré,
pas même une main ou une silhouette. L'enfant (« tu ») n'est pas dessiné non plus : seulement
les décors, les objets, les animaux et la lumière."""
import math
import os
import sys

import skia

import v_lettres as VL
from decors import appear, kitchen, mecca, question_card, refrain
from film import Film
from kit import W, H, INK, clamp01, draw_arabic, ease, hills, lerp, mix, motes, paint, poly, pop, vgrad
from v_coran_al_ikhlas import desert
from v_croire_allah_unique import stars
from v_fleurs_1 import FOI_BG, Q, R, iftar_kitchen, rrect
from v_fleurs_2 import moon
from v_fleurs_3 import ap
from v_jeune_arbre_1 import glow, label
from v_jeune_arbre_2 import lantern
from v_jeune_arbre_3 import mushaf
from v_lettres import ORANGE, PECHE, pair_letter, peach, repeat, shape, _font
from v_lettres_2 import NAMES, pair_word
from v_pousse_1 import VIOLET, LAV, SIRA, SIRA_BG, heart
from v_pousse_2 import BON, BON_BG, PRAT, PRAT_BG, medina

VLAV = (LAV, 0xF8F4FF)
CREA, CREA_BG = 0x2F7D5B, (0xE3F4E1, 0xF6FBF5)


def word_hi(c, text, cx, y, size, hi_clusters=(), color=INK, hi=ORANGE, a=255):
    """Un mot arabe ; les lettres des groupes hi_clusters (index dans le texte) en couleur, surlignées."""
    gl, w = shape(text, size)
    font = skia.Font(_font()[2], size)
    for g, x, yy, cl, adv in gl:
        if cl in hi_clusters and adv > 0:
            c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(cx - w / 2 + x - size * 0.05, y - size * 0.95,
                                                         cx - w / 2 + x + adv + size * 0.05, y + size * 0.35),
                                              size * 0.12, size * 0.12), paint(0xF5A524, int(80 * a / 255)))
    for g, x, yy, cl, adv in gl:
        b = skia.TextBlobBuilder()
        b.allocRunPos(font, [g], [skia.Point(x, yy)])
        c.drawTextBlob(b.make(), cx - w / 2, y, paint(hi if cl in hi_clusters else color, a))


# ======================= La prière du vendredi =======================
def friday_bed(c, t, d, m):
    vgrad(c, 0xFFF6E6, 0xFBE3C6, 0, 480)
    c.drawRect(skia.Rect(0, 480, W, H), paint(0xE9D6B8))
    rrect(c, 100, 380, 700, 540, 24, 0x8E7CC3)
    rrect(c, 110, 340, 300, 410, 30, 0xF4F0FF)
    rrect(c, 360, 340, 620, 400, 10, 0xFFFFFF)   # une tenue blanche pliée
    c.save(); c.translate(900, 470)   # un flacon de parfum
    rrect(c, -40, -80, 40, 40, 14, 0xE8C9F0)
    rrect(c, -14, -110, 14, -80, 4, 0xC9A24A)
    c.restore()
    for k in range(6):
        u = (t * 0.4 + k / 6) % 1
        c.drawCircle(900 + 30 * math.sin(k + t), 360 - 140 * u, 6, paint(0xE8C9F0, int(200 * (1 - u))))


def mosque(c, t, d, m, noon=1.0, shoes=0.0):
    vgrad(c, 0x7FC3EA, 0xE7F5FA, 0, 470)
    c.drawRect(skia.Rect(0, 470, W, H), paint(0xE8DCC6))
    c.drawCircle(640, 70 + 40 * (1 - noon), 46, paint(0xFFD25A))
    rrect(c, 360, 250, 920, 470, 8, 0xF4ECDC)
    c.drawArc(skia.Rect(520, 130, 760, 370), 180, 180, True, paint(0x2F7D5B))
    rrect(c, 960, 120, 1010, 470, 6, 0xF4ECDC)
    c.drawArc(skia.Rect(950, 80, 1020, 150), 180, 180, True, paint(0x2F7D5B))
    rrect(c, 590, 340, 690, 470, 50, 0x8A6A4A)
    for k in range(int(8 * shoes)):   # des chaussures bien rangées
        x = 420 + k * 60
        rrect(c, x, 500, x + 22, 540, 8, (0x4C7BD0, 0x5A4632, 0xE26D8A, 0x3A3A4A)[k % 4])
        rrect(c, x + 26, 500, x + 48, 540, 8, (0x4C7BD0, 0x5A4632, 0xE26D8A, 0x3A3A4A)[k % 4])


def friday_noon(c, t, d, m):
    mosque(c, t, d, m)
    label(c, "Joumou'a", 640, 620, 60, PRAT, a=ap(t, m, '04'))


def toiletries(c, t, d, m):
    vgrad(c, 0xE7F5FA, 0xFFFFFF)
    rrect(c, 200, 470, 1080, 500, 8, 0xBFD6EA)
    for k, (x, rid) in enumerate(((380, 0.3), (640, 1.3), (900, 2.3))):
        sc = pop(t, rid)
        if sc <= 0:
            continue
        c.save(); c.translate(x, 400); c.scale(sc, sc)
        if k == 0:   # de l'eau et du savon
            c.drawOval(skia.Rect(-80, 20, 80, 70), paint(0xF2E6D0))
            for j in range(5):
                c.drawCircle(-40 + j * 20, 10 - 10 * math.sin(t * 3 + j), 8, paint(0xFFFFFF))
        elif k == 1:   # une brosse à dents
            c.save(); c.rotate(-20)
            rrect(c, -90, -10, 60, 10, 6, 0x4C9BE0); rrect(c, 40, -34, 90, -8, 4, 0xFFFFFF)
            c.restore()
        else:   # le parfum
            rrect(c, -40, -70, 40, 50, 14, 0xE8C9F0); rrect(c, -14, -100, 14, -70, 4, 0xC9A24A)
        c.restore()


def call(c, t, d, m):
    mosque(c, t, d, m)
    for k in range(4):
        r = 40 + ((t * 60 + k * 50) % 200)
        p = skia.Path(); p.addArc(skia.Rect(985 - r, 110 - r, 985 + r, 110 + r), 200, 140)
        c.drawPath(p, paint(PRAT, int(200 * (1 - r / 240)), stroke=5))


def khutba(c, t, d, m):
    mosque(c, t, d, m, shoes=clamp01(t / 2))
    shh = ap(t, m, '09')
    if shh > 0:
        rrect(c, 470, 570, 810, 680, 40, 0xFFFFFF, a=230)
        label(c, '« chut »', 640, 645, 54, INK, a=shh)
        c.drawLine(500, 625, 500 + 280 * ease(clamp01((t - m['09'][0] - 1.2) / 0.6)), 625, paint(0xC84C6A, stroke=8))


def answered_hour(c, t, d, m):
    vgrad(c, 0xF6B26B, 0xFBE3C6)
    hills(c, 560, 30, 0xD99A6A, phase=0.2)
    y = lerp(560, 120, ease(clamp01(t / 4)))
    glow(c, 640, y, 70, color=0xFFF2C6, a=240)
    glow(c, 640, 120, 260 * clamp01((t - 3) / 2), color=0xFFF2C6, a=150)


def plan_vendredi(film):
    return [
        ('01_preparer', friday_bed, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_mosquee', friday_noon, ['02', '03', '04'], 0.6, 0.6, dict(top=True)),
        ('03_se_laver', toiletries, ['05'], 0.4, 0.8, dict(top=True)),
        ('04_appel', call, ['06'], 0.4, 0.6, dict(top=True)),
        ('05_khoutba', khutba, ['07', '08', '09'], 0.5, 1.0, dict(top=True)),
        ('06_heure', answered_hour, ['10'], 0.5, 1.2, dict(top=True)),
        ('07_retenir', R('Le vendredi, je me prépare et j\'écoute en silence.', PRAT, PRAT_BG), ['11'], 0.6, 1.8,
         dict(no_caption=True)),
        ('08_question', Q(['Que fait-on', 'pendant la khoutba ?']), ['12'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Al-Masad =======================
def school_brag(c, t, d, m):
    vgrad(c, 0x9FD0E6, 0xE7F5FA, 0, 420)
    c.drawRect(skia.Rect(0, 420, W, H), paint(0xC9B8A0))
    rrect(c, 200, 180, 1080, 420, 8, 0xE9D2A8)
    for k in range(6):
        rrect(c, 250 + k * 140, 230, 330 + k * 140, 310, 6, 0xBFE3F2)
    r = 60 + 90 * clamp01(t / 3)
    burst = clamp01((t - 3.2) / 0.3)
    if burst < 1:
        c.drawCircle(640, 560, r, paint(0xF2A0B5, int(200 * (1 - burst))))
    else:
        for k in range(10):
            a = 2 * math.pi * k / 10
            rr = 160 + 60 * clamp01((t - 3.5) / 0.6)
            c.drawCircle(640 + rr * math.cos(a), 560 + rr * math.sin(a) * 0.6, 8, paint(0xF2A0B5, 160))


def safa(c, t, d, m):
    mecca(c, t, dawn=0.6, warm=0.4)
    poly(c, [(820, 470), (980, 330), (1160, 340), (1280, 470)], 0xC9A27A)
    poly(c, [(980, 330), (1060, 300), (1160, 340)], 0xB08A62)
    label(c, 'as-Safa', 1060, 280, 40, VIOLET, a=ap(t, m, '02'))
    come = ap(t, m, '03')
    for k in range(int(14 * come)):   # des petites lumières qui s'approchent de la colline
        u = clamp01((t - m['03'][0]) * 0.15 - k * 0.03) if '03' in m else 1
        x = lerp(200 + k * 40, 900 + (k % 5) * 30, u)
        glow(c, x, 560 + (k % 3) * 25, 18, color=0xFFF2C6, a=220)
    trust = ap(t, m, '05')
    if trust > 0:
        label(c, '« Tu n\'as jamais menti ! »', 500, 680, 44, VIOLET, a=trust)


def gray_leaves(c, t, d, m):
    mecca(c, t, warm=0.1)
    poly(c, [(820, 470), (980, 330), (1160, 340), (1280, 470)], 0xC9A27A)
    g = ap(t, m, '07')
    c.drawRect(skia.Rect(0, 0, W, H), paint(0x5A6A8A, int(60 * g)))
    x = lerp(800, -200, clamp01((t - (m['08'][0] if '08' in m else 0)) / 3))
    for k in range(3):
        c.drawCircle(x + k * 60, 140, 50, paint(0x8A93A8, int(200 * g)))


def what_counts(c, t, d, m):
    vgrad(c, *VLAV)
    for k, (w, rid) in enumerate((('la famille', '11'), ('la richesse', '11'))):
        a = ap(t, m, rid, 0.6 * k)
        x = 330 + k * 620 * 0 + k * 0
        y = 260 + k * 110
        label(c, w, 360, y, 50, INK, a=a)
        if a > 0:
            c.drawLine(240, y - 16, 240 + 240 * ease(clamp01((t - m[rid][0] - 0.6 * k - 0.8) / 0.5)), y - 16,
                       paint(0xC84C6A, stroke=7))
    f = ap(t, m, '11', 1.6)
    if f > 0:
        heart(c, 920, 330, 0.9 * f, 0xE26D8A)
        label(c, 'la foi', 920, 470, 60, VIOLET, a=f)
        label(c, 'et les bonnes actions', 920, 540, 40, VIOLET, a=f)


def plan_masad(film):
    return [
        ('01_ecole', school_brag, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_safa', safa, ['02', '03', '04', '05', '06'], 0.6, 0.6, dict(top=True)),
        ('03_parole', gray_leaves, ['07', '08'], 0.4, 0.6, dict(top=True)),
        ('04_sourate', mushaf(film, 111, '09'), ['09', '10'], 0.6, 0.8, dict(top=True)),
        ('05_foi', what_counts, ['11'], 0.4, 2.0, dict(top=True)),
        ('06_retenir', R('Ce qui compte, c\'est la foi et les bonnes actions.', VIOLET, VLAV), ['12'], 0.6, 1.8,
         dict(no_caption=True)),
        ('07_question', Q(['Pourquoi Abou Lahab n\'a rien gagné,', 'même s\'il était l\'oncle du Prophète ﷺ ?']), ['13'],
         0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= La patience =======================
def oven(c, t, d, m):
    kitchen(c, t, morning=True)
    rrect(c, 440, 300, 840, 620, 14, 0x3A3A4A)
    rrect(c, 480, 360, 800, 580, 10, 0x1E1E28)
    glow(c, 640, 480, 140, color=0xF6B26B, a=200)
    rise = 20 * clamp01(t / 6)
    rrect(c, 540, 500 - rise, 740, 540, 20, 0xD9A05A)
    for k in range(3):
        u = (t * 0.5 + k / 3) % 1
        c.drawCircle(600 + k * 40, 290 - 100 * u, 8, paint(0xFFFFFF, int(120 * (1 - u))))
    rrect(c, 840, 220, 960, 280, 10, 0xFFFFFF)
    label(c, '20:00', 900, 262, 38, INK)


def hourglass(c, t, d, m, cx=640, cy=380, s=1.0, word=True):
    c.save(); c.translate(cx, cy); c.scale(s, s)
    u = clamp01(t / max(4.0, d - 1))
    rrect(c, -130, -200, 130, -180, 6, 0x8A6A4A); rrect(c, -130, 180, 130, 200, 6, 0x8A6A4A)
    p = skia.Path(); p.moveTo(-110, -180); p.lineTo(110, -180); p.lineTo(12, 0); p.lineTo(110, 180)
    p.lineTo(-110, 180); p.lineTo(-12, 0); p.close()
    c.drawPath(p, paint(0xEAF4FA))
    top = lerp(0, 150, u)
    poly(c, [(-110 + 98 * (top / 180), -180 + top), (110 - 98 * (top / 180), -180 + top), (12, -8), (-12, -8)], 0xF2C14E)
    h = 150 * u
    poly(c, [(-110, 180), (110, 180), (110 - 98 * (h / 180), 180 - h), (-110 + 98 * (h / 180), 180 - h)], 0xF2C14E)
    c.drawLine(0, -8, 0, 170, paint(0xF2C14E, stroke=3))
    c.drawPath(p, paint(0x8A6A4A, stroke=5))
    c.restore()


def sabr_word(c, t, d, m):
    vgrad(c, *BON_BG)
    hourglass(c, t, d, m, cx=900, cy=400, s=0.9)
    draw_arabic(c, 'صَبْر', 360, 360, 130, BON)
    label(c, 'sabr', 360, 470, 54, BON)


def big_hourglass(c, t, d, m):
    vgrad(c, *BON_BG)
    hourglass(c, t, d, m)
    g = ap(t, m, '06')
    if g > 0:
        glow(c, 640, 380, 300 * g, color=0xFFF2C6, a=150)
        poly(c, [(600, 600), (640, 570), (680, 600), (640, 640)], 0xF2C14E, int(255 * g))
        label(c, 'un cadeau', 640, 700, 48, BON, a=g)


def reminders(c, t, d, m):
    vgrad(c, *BON_BG)
    a1, a2 = ap(t, m, '08'), ap(t, m, '09')
    if a1 > 0:
        rrect(c, 140, 200, 600, 560, 24, 0xFFFFFF, a=int(255 * a1))
        for k in range(12):
            u = (t * 1.2 + k / 12) % 1
            c.drawCircle(370 + (u * 90) * (1 if k % 2 else -1), 470 - 180 * math.sin(u * math.pi), 9, paint(0x8CC8E6))
        label(c, 'Ayyoub', 370, 520, 44, VIOLET, a=a1)
    if a2 > 0:
        rrect(c, 680, 200, 1140, 560, 24, 0xFFFFFF, a=int(255 * a2))
        glow(c, 910, 360, 160, color=0xFFE3A8, a=200 * a2)
        draw_arabic(c, 'مُحَمَّد ﷺ', 910, 390, 80, SIRA, a=int(255 * a2))
        label(c, 'face aux moqueries', 910, 520, 38, SIRA, a=a2)


def breathe(c, t, d, m):
    vgrad(c, *BON_BG)
    for k in range(10):
        a = clamp01(t * 1.2 - k * 0.6)
        x = 190 + k * 100
        c.drawCircle(x, 360, 30 + 6 * math.sin(t * 2), paint(BON, int(60 + 180 * a)))
        if a > 0:
            label(c, str(k + 1), x, 375, 34, 0xFFFFFF, a=a)
    label(c, 'Allah est avec les patients', 640, 560, 52, BON, a=ap(t, m, '11'))


def plan_patience(film):
    return [
        ('01_four', oven, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_sabr', sabr_word, ['02', '03', '04'], 0.6, 0.6, dict(top=True)),
        ('03_sablier', big_hourglass, ['05', '06', '07'], 0.5, 0.8, dict(top=True)),
        ('04_rappels', reminders, ['08', '09'], 0.5, 0.8, dict(top=True)),
        ('05_respire', breathe, ['10', '11'], 0.5, 1.4, dict(top=True)),
        ('06_retenir', R('La patience, c\'est un cadeau d\'Allah.', BON, BON_BG), ['12'], 0.6, 1.8, dict(no_caption=True)),
        ('07_question', Q(['Que se passe-t-il quand', 'on s\'efforce d\'être patient ?']), ['13'], 0.5, 2.2,
         dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Les lettres ه و ي =======================
VL.PAIR.update({'ha2': ('ه', 'ه'), 'waw2': ('و', 'و'), 'ya': ('ى', 'ي')})
NAMES.update({'ha2': 'ha', 'waw2': 'waw', 'ya': 'ya'})


def crescent_pic(c, t):
    moon(c, t)


def rose(c, t):
    c.drawLine(0, 10, 0, 90, paint(0x3F7D3F, stroke=6))
    poly(c, [(0, 50), (30, 36), (14, 62)], 0x5E9B57)
    for k in range(6):
        a = 2 * math.pi * k / 6
        c.drawCircle(14 * math.cos(a), -10 + 14 * math.sin(a), 22, paint(0xD8405A))
    c.drawCircle(0, -10, 14, paint(0xB02E48))


def dove(c, t):
    c.drawOval(skia.Rect(-50, -24, 40, 24), paint(0xF4F4F8))
    c.drawCircle(44, -20, 20, paint(0xF4F4F8))
    poly(c, [(62, -22), (80, -16), (62, -12)], 0xF2A05A)
    c.drawCircle(48, -24, 3, paint(INK))
    w = 20 * math.sin(t * 6)
    poly(c, [(-20, -10), (20, -10), (-10, -60 - w)], 0xDADAE4)
    poly(c, [(-50, 0), (-90, -14), (-86, 14)], 0xDADAE4)


def sit_sky(c, t, d, m):
    vgrad(c, 0x2A3F6E, 0xF6B26B, 0, 480)
    c.drawRect(skia.Rect(0, 480, W, H), paint(0x6B8A5A))
    stars(c, t, n=30, seed=2, ymax=250)
    c.save(); c.translate(980, 160); c.scale(1.4, 1.4); moon(c, t); c.restore()
    c.save(); c.translate(420, 470); c.scale(1.6, 1.6); rose(c, t); c.restore()
    land = clamp01(t / 3)
    c.save(); c.translate(lerp(1300, 560, ease(land)), lerp(120, 430, ease(land))); c.scale(1.3, 1.3); dove(c, t); c.restore()


def three_letters(c, t, d, m):
    peach(c)
    for k, (key, x) in enumerate((('ha2', 1000), ('waw2', 640), ('ya', 280))):
        sc = pop(t, 0.3 + k * 0.4)
        if sc <= 0:
            continue
        c.save(); c.translate(x, 420); c.scale(sc, sc); c.translate(-x, -420)
        pair_letter(c, key, x, 470, 220)
        c.restore()
        VL.label(c, NAMES[key], x, 670, 46)


ALPHABET = 'ا ب ت ث ج ح خ د ذ ر ز س ش ص ض ط ظ ع غ ف ق ك ل م ن ه و ي'.split()


def garland(c, t, d, m):
    peach(c)
    for k, ch in enumerate(ALPHABET):
        sc = pop(t, 0.2 + 0.08 * k)
        if sc <= 0:
            continue
        row, col = divmod(k, 7)
        x = 1100 - col * 140
        y = 200 + row * 130 + 8 * math.sin(t * 2 + k)
        c.drawCircle(x, y - 30, 52 * sc, paint(0xFFFFFF))
        draw_arabic(c, ch, x, y, 64 * sc, ORANGE)
    motes(c, t, (0, 0, W, H), n=30, color=0xF5A524, seed=3)


def plan_lettres_hwy(film):
    return [
        ('01_situation', sit_sky, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_familles', three_letters, ['02'], 0.6, 1.0, dict(top=True)),
        ('03_ha', pair_word('ha2', '03', '05', 'هِلَال', crescent_pic), ['03'], 0.6, 0.6, dict(top=True)),
        ('04_ha_repeter', repeat('ha2', '04'), ['04'], 0.4, 3.0, dict(top=True)),
        ('05_ha_mot', pair_word('ha2', '03', '05', 'هِلَال', crescent_pic), ['05'], 0.4, 1.0, dict(top=True)),
        ('06_waw', pair_word('waw2', '06', '08', 'وَرْدَة', rose), ['06'], 0.6, 0.6, dict(top=True)),
        ('07_waw_repeter', repeat('waw2', '07'), ['07'], 0.4, 3.0, dict(top=True)),
        ('08_waw_mot', pair_word('waw2', '06', '08', 'وَرْدَة', rose), ['08'], 0.4, 1.0, dict(top=True)),
        ('09_ya', pair_word('ya', '09', '11', 'يَمَامَة', dove), ['09'], 0.6, 0.6, dict(top=True)),
        ('10_ya_repeter', repeat('ya', '10'), ['10'], 0.4, 3.0, dict(top=True)),
        ('11_ya_mot', pair_word('ya', '09', '11', 'يَمَامَة', dove), ['11'], 0.4, 1.0, dict(top=True)),
        ('12_alphabet', garland, ['12'], 0.4, 2.0, dict(top=True)),
        ('13_retenir', lambda c, t, d, m: refrain(c, t, 'De alif à ya, je connais tout l\'alphabet !', color=ORANGE,
                                                  bg=(PECHE, 0xFFF8F1), arabic='ا   ي'), ['13'], 0.6, 1.8,
         dict(no_caption=True)),
        ('14_question', Q(['Combien de points', 'a la lettre ي ?']), ['14'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Taïf =======================
def lonely_ball(c, t, d, m):
    vgrad(c, 0x9FD0E6, 0xE7F5FA, 0, 420)
    c.drawRect(skia.Rect(0, 420, W, H), paint(0x7DB56B))
    c.drawLine(0, 520, W, 520, paint(0xFFFFFF, 180, stroke=6))
    rrect(c, 1000, 260, 1020, 440, 4, 0xFFFFFF); rrect(c, 1180, 260, 1200, 440, 4, 0xFFFFFF)
    rrect(c, 1000, 260, 1200, 276, 4, 0xFFFFFF)
    x = 360 + 6 * math.sin(t)
    c.drawCircle(x, 600, 44, paint(0xFFFFFF)); c.drawCircle(x, 600, 44, paint(INK, stroke=3))
    poly(c, [(x - 14, 586), (x + 14, 586), (x + 20, 608), (x, 622), (x - 20, 608)], INK)


def taif_road(c, t, d, m):
    vgrad(c, 0x9FD0E6, 0xF2F8E6, 0, 460)
    c.drawRect(skia.Rect(0, 460, W, H), paint(0xD9C39A))
    poly(c, [(480, 460), (600, 330), (680, 360), (780, 200), (900, 330), (1000, 460)], 0x8A7A6A)
    poly(c, [(820, 460), (940, 330), (1040, 250), (1160, 340), (1280, 460)], 0x9A8A7A)
    for k in range(8):   # des vergers
        x = 80 + k * 70
        c.drawCircle(x, 440, 26, paint(0x5E9B57))
    p = skia.Path(); p.moveTo(0, 680); p.cubicTo(300, 600, 600, 520, 800, 470)
    c.drawPath(p, paint(0xE8D8B8, stroke=40))
    closed = ap(t, m, '04')
    rrect(c, 760, 380, 880, 470, 6, 0xC9B08A)
    if closed > 0:
        rrect(c, 790, 400, 790 + 60 * closed, 470, 4, 0x6B4A2A)


def cloud_mountains(c, t, d, m):
    vgrad(c, 0x7C86B8, 0xF2D8C0, 0, 480)
    c.drawRect(skia.Rect(0, 480, W, H), paint(0xB8A68E))
    poly(c, [(40, 480), (200, 300), (300, 330), (390, 190), (520, 280), (660, 480)], 0x7A6A5A)
    poly(c, [(600, 480), (760, 260), (860, 300), (930, 180), (1060, 290), (1240, 480)], 0x6E5E50)
    a = ap(t, m, '06')
    glow(c, 640, 150, 220 * a, color=0xFFF6D8, a=230)
    for x, y, r in ((560, 150, 60), (640, 130, 74), (720, 150, 60), (640, 170, 60)):
        c.drawCircle(x, y, r, paint(0xFFFFFF, int(230 * a)))
    no = ap(t, m, '09')
    if no > 0:
        label(c, 'non', 640, 360, 80, SIRA, a=no)
    hope = ap(t, m, '10')
    for k in range(int(9 * hope)):
        glow(c, 380 + k * 65, 620 + 10 * math.sin(k), 18, color=0xFFF2C6, a=230)


def taif_lights(c, t, d, m):
    vgrad(c, 0x1E2A4E, 0x4A5A88, 0, 480)
    c.drawRect(skia.Rect(0, 480, W, H), paint(0x2E3556))
    stars(c, t, n=40, seed=4, ymax=300)
    poly(c, [(40, 480), (200, 320), (300, 350), (390, 230), (520, 310), (660, 480)], 0x3A3550)
    poly(c, [(600, 480), (760, 290), (860, 320), (930, 220), (1060, 310), (1240, 480)], 0x332E48)
    for k in range(16):
        x, y = 200 + (k * 137) % 880, 520 + (k * 53) % 140
        rrect(c, x - 30, y - 24, x + 30, y + 24, 4, 0x3A3F6E)
        a = clamp01(t * 1.0 - k * 0.25)
        if a > 0:
            glow(c, x, y, 30, color=0xFFE08A, a=220 * a)


def plan_taif(film):
    return [
        ('01_ballon', lonely_ball, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_route', taif_road, ['02', '03', '04', '05'], 0.6, 0.6, dict(top=True)),
        ('03_nuage', cloud_mountains, ['06', '07', '08', '09', '10', '11'], 0.5, 0.8, dict(top=True)),
        ('04_lumieres', taif_lights, ['12'], 0.5, 1.6, dict(top=True)),
        ('05_retenir', R('Comme le Prophète ﷺ, je pardonne et j\'espère le bien.', SIRA, SIRA_BG), ['13'], 0.6, 1.8,
         dict(no_caption=True)),
        ('06_question', Q(["L'ange des montagnes a proposé", 'de punir les gens de Taïf.', 'Le Prophète ﷺ a dit non : il a espéré',
           'que leurs enfants adorent Allah seul.', 'Est-ce vrai ?']), ['14'], 0.5, 2.2,
         dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Quraych =======================
def fridge(c, t, d, m):
    vgrad(c, 0xFFF6E6, 0xFBEBD0, 0, 480)
    c.drawRect(skia.Rect(0, 480, W, H), paint(0xE9D6B8))
    rrect(c, 420, 120, 760, 640, 20, 0xF4F4F8)
    rrect(c, 440, 140, 740, 620, 10, 0xEAF4FA)
    for k, y in enumerate((260, 400, 540)):
        c.drawLine(440, y, 740, y, paint(0xBFD6EA, stroke=4))
    for k, (x, y, col) in enumerate(((480, 230, 0xE24C4C), (560, 220, 0xF2C14E), (660, 220, 0x5E9B57), (500, 370, 0xFFFFFF),
                                      (600, 360, 0xD9A05A), (680, 370, 0xE26D8A), (520, 510, 0x8CC27A), (640, 510, 0xF2A05A))):
        c.drawCircle(x, y, 26, paint(col))
    rrect(c, 860, 460, 1160, 600, 10, 0xC9C9D9)   # le radiateur
    for k in range(7):
        c.drawLine(890 + k * 40, 470, 890 + k * 40, 590, paint(0xA8A8B8, stroke=8))
    for k in range(3):
        u = (t * 0.4 + k / 3) % 1
        p = skia.Path(); p.moveTo(950 + k * 70, 450 - 120 * u); p.quadTo(970 + k * 70, 420 - 120 * u, 950 + k * 70, 390 - 120 * u)
        c.drawPath(p, paint(0xF6B26B, int(150 * (1 - u)), stroke=4))


def camel(c, x, y, s, t):
    c.save(); c.translate(x, y); c.scale(s, s)
    bob = 3 * math.sin(t * 5 + x)
    for lx in (-40, -20, 20, 40):
        c.drawLine(lx, 10, lx + 4 * math.sin(t * 5 + lx), 70, paint(0xB07A50, stroke=8))
    c.drawOval(skia.Rect(-60, -30 + bob, 60, 20 + bob), paint(0xC8955A))
    c.drawCircle(-10, -36 + bob, 26, paint(0xC8955A))
    p = skia.Path(); p.moveTo(-55, -10 + bob); p.quadTo(-80, -40, -78, -70 + bob)
    c.drawPath(p, paint(0xC8955A, stroke=14))
    c.drawOval(skia.Rect(-100, -84 + bob, -64, -62 + bob), paint(0xC8955A))
    rrect(c, 0, -56 + bob, 46, -26 + bob, 6, 0x8A4B2A)
    c.restore()


def caravans(c, t, d, m):
    summer = ap(t, m, '04')
    vgrad(c, mix(0xBFD0E0, 0x9FD0E6, summer), mix(0xFFFFFF, 0xFFE9B8, summer), 0, 470)
    c.drawRect(skia.Rect(0, 470, W, H), paint(mix(0xF4F4F8, 0xE8CB98, summer)))
    if summer < 1:
        for k in range(40):
            x = (k * 131 + t * 30) % W
            y = (k * 71 + t * 60) % 470
            c.drawCircle(x, y, 4, paint(0xFFFFFF, int(220 * (1 - summer))))
    else:
        c.drawCircle(1050, 140, 60, paint(0xFFD25A))
    dirx = -1 if summer < 0.5 else 1
    for k in range(4):
        base = (t * 40 * dirx) + k * 170
        x = (900 - base) if dirx < 0 else (200 + base)
        c.save(); c.translate(x, 560)
        if dirx > 0:
            c.scale(-1, 1)
        camel(c, 0, 0, 1.0, t)
        c.restore()
    label(c, 'hiver : Yémen' if summer < 0.5 else 'été : Cham', 640, 690, 46, VIOLET)


def kaaba_calm(c, t, d, m):
    mecca(c, t, warm=0.3)
    a = ap(t, m, '07')
    glow(c, 640, 400, 260 * a, color=0xFFF2C6, a=150)
    label(c, 'nourris et protégés', 640, 680, 46, VIOLET, a=a)


def plan_quraych(film):
    return [
        ('01_frigo', fridge, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_caravanes', caravans, ['02', '03', '04', '05'], 0.6, 0.6, dict(top=True)),
        ('03_kaaba', kaaba_calm, ['06', '07', '08'], 0.5, 0.6, dict(top=True)),
        ('04_sourate', mushaf(film, 106, '09'), ['09', '10'], 0.6, 0.8, dict(top=True)),
        ('05_retenir', R('Allah me nourrit et me protège : je L\'adore et je Le remercie.', VIOLET, VLAV), ['11'], 0.6, 1.8,
         dict(no_caption=True)),
        ('06_question', Q(['La sourate Quraych dit :', '« Qu’ils adorent donc le Seigneur', 'de cette Maison (la Kaaba). »', 'Est-ce vrai ?']), ['12'], 0.5, 2.2,
         dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Moussa et Pharaon =======================
def storm(c, t, d, m):
    vgrad(c, 0x1E2A4E, 0x3A4A78, 0, 500)
    c.drawRect(skia.Rect(0, 500, W, H), paint(0x2E3556))
    rrect(c, 400, 100, 880, 440, 10, 0x4A5A88)
    vgrad(c, 0x101A38, 0x22305A, 114, 426, 414, 866)
    flash = max(0.0, 1 - ((t % 3.2) / 0.25))
    c.save(); c.clipRect(skia.Rect(414, 114, 866, 426))
    c.drawRect(skia.Rect(414, 114, 866, 426), paint(0xFFFFFF, int(150 * flash)))
    if flash > 0:
        poly(c, [(660, 120), (620, 260), (660, 260), (610, 420), (700, 230), (660, 230), (700, 120)], 0xFFF2C6, int(255 * flash))
    c.restore()
    glow(c, 240, 520, 120, color=0xFFD9A0, a=170)
    poly(c, [(215, 540), (265, 540), (255, 500), (225, 500)], 0xFFE3A8)


def egypt(c, t, d, m):
    vgrad(c, 0xC9B8A0, 0xE8D8B8, 0, 470)
    c.drawRect(skia.Rect(0, 470, W, H), paint(0xD9C39A))
    poly(c, [(80, 470), (300, 160), (520, 470)], 0xA89878)
    poly(c, [(700, 470), (860, 250), (1020, 470)], 0xA89878)
    for k in range(6):
        rrect(c, 560 + k * 26, 260, 576 + k * 26, 470, 2, 0x9A8A6A)
    rrect(c, 540, 240, 720, 262, 2, 0x8A7A5A)
    c.drawRect(skia.Rect(0, 0, W, H), paint(0x3A3A4A, 50))
    s = ap(t, m, '04')
    if s > 0:
        glow(c, 640, 600, 160 * s, color=0xFFF2C6, a=200)
        label(c, 'Moussa', 640, 620, 54, VIOLET, a=s)


def night_escape(c, t, d, m):
    vgrad(c, 0x16244A, 0x3A4F86, 0, 520)
    c.drawRect(skia.Rect(0, 520, W, H), paint(0xB8A68E))
    stars(c, t, n=50, seed=8, ymax=420)
    for k in range(10):
        x = 900 - ((t * 50 + k * 40) % 900)
        glow(c, x, 580 + (k % 3) * 20, 16, color=0xFFF2C6, a=220)
    chase = ap(t, m, '06')
    if chase > 0:
        for k in range(8):
            c.drawCircle(1150 - 40 * chase * t % 60 + k * 30, 560 - 8 * (k % 3), 40 + 6 * k, paint(0xC9B8A0, int(120 * chase)))


def sea_trap(c, t, d, m, open_=0.0):
    vgrad(c, 0x7FA8C8, 0xDCE8F0, 0, 380)
    c.drawRect(skia.Rect(0, 380, W, H), paint(0xD9C39A))
    # la mer à gauche
    split = ease(open_)
    for side in (-1, 1):
        x0 = 640 + side * (80 + 180 * split) if split > 0 else 640
        pts = [(0 if side < 0 else W, 380), (x0, 380), (x0 - side * 40 * split, H), (0 if side < 0 else W, H)]
        if split <= 0:
            pts = [(0, 380), (W * 0.62, 380), (W * 0.62, H), (0, H)] if side < 0 else [(0, 0)] * 4
        poly(c, pts, 0x2F6EA8)
        if split > 0:
            c.drawLine(x0, 380, x0 - side * 40 * split, H, paint(0xBFE3F2, stroke=10))
            for k in range(5):
                y = 400 + k * 70 + 10 * math.sin(t * 3 + k)
                c.drawLine(x0 - side * 30, y, x0 - side * 160, y + 8, paint(0x5A8EC0, stroke=4))
    if split > 0:
        poly(c, [(640 - 80 * split, 380), (640 + 80 * split, 380), (640 + 120 * split, H), (640 - 120 * split, H)], 0xE8D8B8)
        cross = ap(t, m, '14')
        for k in range(10):
            u = clamp01(cross * 1.4 - k * 0.04)
            y = lerp(H - 20, 400, u)
            glow(c, 640 + 30 * math.sin(k * 1.7) * split, y, 16, color=0xFFF2C6, a=230)
    else:
        for k in range(10):
            glow(c, 860 + (k % 5) * 30, 560 + (k // 5) * 40, 16, color=0xFFF2C6, a=230)
        for k in range(8):
            c.drawCircle(1180 + k * 20 - 30 * math.sin(t), 520 - 8 * (k % 3), 40 + 6 * k, paint(0xC9B8A0, 130))
    sea_waves = 0x5A8EC0
    for k in range(6):
        y = 420 + k * 50
        c.drawLine(40, y + 6 * math.sin(t * 2 + k), 200, y + 6 * math.sin(t * 2 + k + 1), paint(sea_waves, stroke=4))


def sea_front(c, t, d, m):
    sea_trap(c, t, d, m, open_=0.0)
    w = ap(t, m, '11')
    if w > 0:
        # 26:62, traduction Hamidullah, mot pour mot (la réplique 10 dit « Jamais, »)
        label(c, '« Jamais, car j\'ai avec moi mon Seigneur', 640, 190, 44, VIOLET, a=w)
        label(c, 'qui va me guider. »', 640, 246, 44, VIOLET, a=w)


def sea_open(c, t, d, m):
    o = clamp01((t - (m['13'][0] if '13' in m else 0)) / 2.0)
    sea_trap(c, t, d, m, open_=o)


def plan_moussa(film):
    return [
        ('01_orage', storm, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_egypte', egypt, ['02', '03', '04'], 0.6, 0.6, dict(top=True)),
        ('03_nuit', night_escape, ['05', '06'], 0.5, 0.6, dict(top=True)),
        ('04_mer', sea_front, ['07', '08', '09', '10', '11'], 0.5, 0.8, dict(top=True)),
        ('05_chemin', sea_open, ['12', '13', '14'], 0.5, 1.4, dict(top=True)),
        ('06_retenir', R('Avec Allah, je n\'ai pas peur : Il est avec moi.', VIOLET, VLAV), ['15'], 0.6, 1.8,
         dict(no_caption=True)),
        ('07_question', Q(["Ce soir, il y a de l'orage,", 'et tu as un peu peur.', 'Que peux-tu dire, comme Moussa ?']), ['16'], 0.5, 2.2,
         dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Le soukoun et la chadda =======================
def quran_loupe(c, t, d, m):
    vgrad(c, 0xFFF6E6, 0xFBEBD0, 0, 480)
    c.drawRect(skia.Rect(0, 480, W, H), paint(0xB5804D))
    poly(c, [(360, 520), (640, 470), (920, 520), (920, 560), (640, 510), (360, 560)], 0x8A5A3A)   # le support
    rrect(c, 380, 250, 640, 500, 8, 0xFFFDF5); rrect(c, 640, 250, 900, 500, 8, 0xFFFDF5)
    draw_arabic(c, 'قُلْ هُوَ اللَّهُ أَحَدٌ', 640, 360, 46, INK)
    x = lerp(520, 760, 0.5 + 0.5 * math.sin(t * 0.8))
    c.drawCircle(x, 340, 70, paint(0xFFFFFF, 60)); c.drawCircle(x, 340, 70, paint(0x6B5A48, stroke=8))
    c.drawLine(x + 50, 390, x + 120, 460, paint(0x6B5A48, stroke=14))


def three_vowels(c, t, d, m):
    peach(c)
    for k, (w, name) in enumerate((('بَ', 'fatha'), ('بِ', 'kasra'), ('بُ', 'damma'))):
        x = 1000 - k * 360
        draw_arabic(c, w, x, 400, 160, ORANGE, a=int(255 * pop(t, 0.3 + 0.4 * k)))
        VL.label(c, name, x, 560, 44)
    a = ap(t, m, '03')
    if a > 0:
        label(c, '+ 2 nouveaux signes', 640, 680, 46, ORANGE, a=a)


def sukun_rest(c, t, d, m):
    peach(c)
    draw_arabic(c, 'لْ', 640, 470, 280, ORANGE)
    for k in range(3):
        u = (t * 0.5 + k / 3) % 1
        label(c, 'z', 800 + 40 * k + 20 * u, 220 - 80 * u, 40 + 10 * k, ORANGE, a=1 - u)
    label(c, 'soukoun : la lettre se repose', 640, 660, 46, ORANGE)


def qul_word(c, t, d, m):
    peach(c)
    word_hi(c, 'قُلْ', 640, 440, 220, hi_clusters=(2, 3))
    VL.label(c, 'qoul : dis !', 640, 600, 52)
    a = ap(t, m, '06')
    if a > 0:
        label(c, 'al-Ikhlas', 420, 700, 38, ORANGE, a=a)
        draw_arabic(c, 'قُلْ هُوَ اللَّهُ أَحَدٌ', 760, 705, 44, ORANGE, a=int(255 * a))


def shadda_double(c, t, d, m):
    peach(c)
    draw_arabic(c, 'مّ', 480, 480, 260, ORANGE)
    split = 0.5 + 0.5 * math.sin(t * 2)
    for side in (-1, 1):
        draw_arabic(c, 'م', 920 + side * 70 * split, 460, 140, ORANGE, a=int(255 * (0.5 + 0.5 * (1 - split))))
    label(c, 'chadda : on la dit deux fois', 640, 660, 46, ORANGE)


def two_words(c, t, d, m):
    peach(c)
    a1, a2 = ap(t, m, '08'), ap(t, m, '09')
    if a1 > 0:
        word_hi(c, 'أُمّ', 900, 420, 180, hi_clusters=(2, 3), a=int(255 * a1))
        VL.label(c, 'oumm : maman', 900, 560, 44, a=int(255 * a1))
    if a2 > 0:
        word_hi(c, 'مُحَمَّد', 360, 420, 150, hi_clusters=(4, 5, 6), a=int(255 * a2))
        VL.label(c, 'Mouhammad ﷺ', 360, 560, 44, a=int(255 * a2))


def plan_soukoun(film):
    return [
        ('01_coran', quran_loupe, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_voyelles', three_vowels, ['02', '03'], 0.5, 0.8, dict(top=True)),
        ('03_soukoun', sukun_rest, ['04'], 0.5, 1.0, dict(top=True)),
        ('04_qoul', qul_word, ['05', '06'], 0.5, 1.4, dict(top=True)),
        ('05_chadda', shadda_double, ['07'], 0.5, 1.0, dict(top=True)),
        ('06_mots', two_words, ['08', '09'], 0.5, 1.4, dict(top=True)),
        ('07_retenir', lambda c, t, d, m: refrain(c, t, 'Le soukoun se repose, la chadda appuie !', color=ORANGE,
                                                  bg=(PECHE, 0xFFF8F1), arabic='ْ      ّ'), ['10'], 0.6, 1.8,
         dict(no_caption=True)),
        ('08_question', Q(['Que fait la chadda', 'sur une lettre ?']), ['11'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Mon corps =======================
def park_heart(c, t, d, m):
    vgrad(c, 0x9FD0E6, 0xE7F5FA, 0, 460)
    c.drawRect(skia.Rect(0, 460, W, H), paint(0x8CC27A))
    hills(c, 460, 20, 0x7DB56B, phase=0.4)
    for k in range(8):   # des traces de pas qui courent
        x = 120 + k * 130
        a = clamp01(t * 2 - k * 0.3)
        c.drawOval(skia.Rect(x, 600 + (k % 2) * 40, x + 30, 640 + (k % 2) * 40), paint(0x5E8A4A, int(200 * a)))
    beat = 1 + 0.12 * max(0.0, math.sin(t * 9))
    heart(c, 980, 260, 0.9 * beat, 0xE24C4C)


def eye(c, s=1.0):
    c.save(); c.scale(s, s)
    p = skia.Path(); p.moveTo(-60, 0); p.quadTo(0, -50, 60, 0); p.quadTo(0, 50, -60, 0)
    c.drawPath(p, paint(0xFFFFFF)); c.drawPath(p, paint(INK, stroke=4))
    c.drawCircle(0, 0, 20, paint(0x5A3E28)); c.drawCircle(0, 0, 9, paint(INK))
    c.restore()


def ear(c, s=1.0):
    c.save(); c.scale(s, s)
    p = skia.Path(); p.moveTo(-20, -50); p.cubicTo(50, -70, 50, 30, 0, 50); p.quadTo(-20, 55, -24, 30)
    c.drawPath(p, paint(0xF2C9A8)); c.drawPath(p, paint(0xB07A50, stroke=4))
    c.restore()


def mouth(c, s=1.0):
    c.save(); c.scale(s, s)
    p = skia.Path(); p.moveTo(-50, -6); p.quadTo(0, 40, 50, -6); p.quadTo(0, 6, -50, -6)
    c.drawPath(p, paint(0xD8405A))
    c.restore()


ICONS = ((eye, '03', 'voir'), (mouth, '04', 'parler'), (ear, '05', 'entendre'))


def body_icons(c, t, d, m):
    vgrad(c, *CREA_BG)
    for k, (f, rid, w) in enumerate(ICONS):
        a = ap(t, m, rid)
        x = 260 + k * 260
        glow(c, x, 360, 110, color=0xFFF2C6, a=200 * a)
        c.save(); c.translate(x, 360); f(c, 1.2 * (0.4 + 0.6 * a)); c.restore()
        label(c, w, x, 500, 44, CREA, a=a)
    h = ap(t, m, '05', 1.0)
    if h > 0:
        glow(c, 1040, 360, 110, color=0xFFF2C6, a=200 * h)
        heart(c, 1040, 360, 0.6 * h, 0xE24C4C)
        label(c, 'comprendre', 1040, 500, 44, CREA, a=h)
    label(c, 'la plus belle forme', 640, 224, 50, CREA, a=ap(t, m, '02'))   # sous un sous-titre de deux lignes


def thanks(c, t, d, m):
    body_icons(c, t, {}, {k: (-9, 0) for k in ('02', '03', '04', '05')})
    label(c, 'merci, Allah !', 640, 640, 60, CREA, a=ap(t, m, '07'))


def gift_light(c, t, d, m):
    vgrad(c, *CREA_BG)
    o = ap(t, m, '08')
    c.save(); c.translate(640, 420)
    lid = -120 * ease(o)
    rrect(c, -150, -100, 150, 110, 10, 0x2F7D5B)
    rrect(c, -170, -140 + lid, 170, -96 + lid, 10, 0x246A4C)
    c.drawRect(skia.Rect(-18, -100, 18, 110), paint(0xF2C14E))
    c.restore()
    if o > 0:
        glow(c, 640, 300, 260 * o, color=0xFFF2C6, a=230)
    label(c, 'un dépôt confié par Allah', 640, 640, 46, CREA, a=ap(t, m, '08', 1.5))


def care(c, t, d, m):
    vgrad(c, 0xFFF6E6, 0xFBEBD0, 0, 480)
    c.drawRect(skia.Rect(0, 480, W, H), paint(0xE9D6B8))
    for k in range(3):
        a = clamp01(t * 0.8 - k * 0.8)
        x = 260 + k * 380
        c.save(); c.translate(x, 430); c.scale(0.5 + 0.5 * a, 0.5 + 0.5 * a)
        if k == 0:   # un lit
            rrect(c, -130, -30, 130, 50, 16, 0x8E7CC3); rrect(c, -120, -70, -20, -20, 20, 0xF4F0FF)
            label(c, 'z', 60, -90, 50, 0x8E7CC3)
        elif k == 1:   # des fruits
            c.drawOval(skia.Rect(-110, 0, 110, 50), paint(0xFFFFFF))
            for j, col in enumerate((0xE24C4C, 0xF2C14E, 0x8CC27A, 0xF2A05A)):
                c.drawCircle(-60 + j * 40, -4, 26, paint(col))
        else:   # un savon et de l'eau
            rrect(c, -70, -20, 70, 40, 16, 0xBFE3F2)
            for j in range(5):
                c.drawCircle(-40 + j * 20, -30 - 10 * math.sin(t * 3 + j), 8, paint(0xFFFFFF))
        c.restore()
    label(c, 'pour faire le bien', 640, 660, 48, CREA, a=ap(t, m, '11'))


def plan_corps(film):
    return [
        ('01_parc', park_heart, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_cadeaux', body_icons, ['02', '03', '04', '05'], 0.5, 1.0, dict(top=True)),
        ('03_merci', thanks, ['06', '07'], 0.4, 0.8, dict(top=True)),
        ('04_depot', gift_light, ['08', '09'], 0.4, 0.8, dict(top=True)),
        ('05_soin', care, ['10', '11'], 0.4, 1.2, dict(top=True)),
        ('06_retenir', R('Mon corps est un cadeau d\'Allah : j\'en prends soin.', CREA, CREA_BG), ['12'], 0.6, 1.8,
         dict(no_caption=True)),
        ('07_question', Q(["C'est l'heure de dormir,", 'mais tu veux encore jouer.', 'Que fais-tu ?']), ['13'], 0.5, 2.2,
         dict(no_caption=True, fade_out=0.8)),
    ]


PLANS = {'pratique-vendredi': plan_vendredi, 'coran-al-masad': plan_masad, 'bon-caractere-patience': plan_patience,
         'arabe-lettres-ha-waw-ya': plan_lettres_hwy, 'sira-taif': plan_taif, 'coran-quraych': plan_quraych,
         'coran-moussa-pharaon': plan_moussa, 'arabe-soukoun-chadda': plan_soukoun, 'creation-mon-corps': plan_corps}
DESERT = ('safa', 'parole', 'route', 'nuage', 'caravanes', 'kaaba', 'egypte', 'nuit', 'mer', 'chemin')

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
