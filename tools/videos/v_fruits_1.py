"""Le niveau 5 (l'arbre qui donne des fruits), série 1 — d'après docs/storyboards/<id>.md.
Usage : python3 v_fruits_1.py <id de la leçon> [frames|render]

Règle absolue : ni prophète, ni ange, ni compagnon, ni personne de l'histoire sainte n'est montré,
pas même une main ou une silhouette. L'enfant (« tu ») n'est pas dessiné non plus : seulement
les décors, les objets, les animaux et la lumière."""
import math
import os
import sys

import skia

from decors import appear, kitchen, mecca, question_card, refrain
from film import Film
from kit import W, H, INK, clamp01, draw_arabic, ease, hills, lerp, mix, motes, paint, poly, pop, vgrad
from v_croire_allah_unique import stars
from v_fleurs_1 import FOI, FOI_BG, Q, R, pot, rrect
from v_fleurs_3 import ap
from v_jeune_arbre_1 import glow, label
from v_jeune_arbre_3 import mushaf
from v_pousse_1 import VIOLET, LAV, SIRA, SIRA_BG, heart
from v_pousse_2 import BON, BON_BG, PRAT, PRAT_BG, medina

VLAV = (LAV, 0xF8F4FF)
PILIERS = ('Allah', 'les anges', 'les livres', 'les messagers', 'le Jour dernier', 'le destin')


# ======================= Les 6 piliers =======================
def cabin(c, t, d, m):
    vgrad(c, 0xFFF6E6, 0xFBEBD0, 0, 480)
    c.drawRect(skia.Rect(0, 480, W, H), paint(0xC9A27A))
    for k in range(4):
        c.drawLine(420 + k * 150, 600, 420 + k * 150, 420, paint(0x8A6A4A, stroke=14))
    rrect(c, 380, 330, 900, 430, 6, 0xD9B98A)
    poly(c, [(360, 340), (640, 200), (920, 340)], 0xC8955A)
    wob = 4 * math.sin(t * 3) * (1 - clamp01(t / 3))
    c.drawLine(420, 600, 420 + wob, 420, paint(0x6B4A2A, stroke=6))


def visitor(c, t, d, m):
    vgrad(c, 0xF6E9D0, 0xFBF3E4, 0, 460)
    c.drawRect(skia.Rect(0, 460, W, H), paint(0xE2CFA8))
    rrect(c, 160, 120, 1120, 300, 10, 0xEADBBE)
    for k in range(8):   # des coussins en cercle
        a = 2 * math.pi * k / 8
        x, y = 640 + 330 * math.cos(a), 580 + 90 * math.sin(a)
        rrect(c, x - 50, y - 22, x + 50, y + 22, 18, (0x8E6CC9, 0x3FA36B, 0xE2B45A, 0xC84C6A)[k % 4])
    come = ap(t, m, '03')
    x = lerp(1300, 760, ease(come))
    glow(c, x, 520, 90, color=0xFFFFFF, a=255)
    glow(c, 640, 560, 60, color=0xFFF2C6, a=200)


def pillars(c, t, d, m):
    vgrad(c, *FOI_BG)
    poly(c, [(300, 260), (640, 120), (980, 260)], 0x2F5DA8)
    rrect(c, 300, 260, 980, 300, 6, 0x3A6BB8)
    for k, name in enumerate(PILIERS):
        rid = '07' if k < 3 else '08'
        a = clamp01((t - (m[rid][0] if rid in m else 0) - 0.9 * (k % 3)) / 0.5) if rid in m else 0
        x = 345 + k * 118
        rrect(c, x - 30, 300, x + 30, 560, 8, mix(0xC9D6EE, 0xFFE9A8, a))
        if a > 0:
            glow(c, x, 430, 70, color=0xFFF2C6, a=200 * a)
            label(c, name, x, 630 + 44 * (k % 2), 30, FOI, a=a)
    rrect(c, 280, 560, 1000, 590, 6, 0x2F5DA8)


def jibril_leaves(c, t, d, m):
    visitor(c, t, d, {'03': (-9, 0)})
    a = ap(t, m, '09')
    if a > 0:
        c.drawRect(skia.Rect(0, 0, W, H), paint(0xFFFFFF, int(120 * a)))
        label(c, 'Jibril', 640, 320, 80, FOI, a=a)


def plan_piliers(film):
    return [
        ('01_cabane', cabin, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_visiteur', visitor, ['02', '03', '04', '05', '06'], 0.6, 0.6, dict(top=True)),
        ('03_piliers', pillars, ['07', '08'], 0.5, 1.4, dict(top=True)),
        ('04_jibril', jibril_leaves, ['09', '10'], 0.5, 1.0, dict(top=True)),
        ('05_retenir', R('Six piliers, comme une maison solide : c\'est ma foi.', FOI, FOI_BG), ['11'], 0.6, 1.8,
         dict(no_caption=True)),
        ('06_question', Q(['Combien y a-t-il', 'de piliers de la foi ?']), ['12'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= La zakat =======================
def coin(c, x, y, r=22, a=255, shine=0.0):
    c.drawCircle(x, y, r, paint(mix(0xE2B45A, 0xFFE9A8, shine), a))
    c.drawCircle(x, y, r * 0.7, paint(0xC9A24A, a, stroke=3))


def calc(c, t, d, m):
    vgrad(c, 0xFFF6E6, 0xFBEBD0, 0, 480)
    c.drawRect(skia.Rect(0, 480, W, H), paint(0xB5804D))
    rrect(c, 340, 300, 760, 560, 6, 0xFFFFFF)
    for k in range(6):
        c.drawLine(380, 340 + k * 34, 380 + (200 + 60 * (k % 3)) * clamp01(t * 0.6 - k * 0.3), 340 + k * 34,
                   paint(0x6B5A48, stroke=4))
    rrect(c, 820, 330, 980, 560, 14, 0x3A3A4A)
    rrect(c, 840, 350, 960, 400, 6, 0xBFE3F2)
    for k in range(9):
        rrect(c, 840 + (k % 3) * 42, 420 + (k // 3) * 42, 872 + (k % 3) * 42, 452 + (k // 3) * 42, 6, 0x6B6B7A)


def coins_pile(c, t, d, m):
    vgrad(c, *PRAT_BG)
    for k in range(5):   # les cinq piliers de l'islam, le troisième allumé
        x = 360 + k * 140
        on = k == 2 and ap(t, m, '02') > 0
        rrect(c, x - 26, 220, x + 26, 380, 8, 0xFFE9A8 if on else 0xD6E6E2)
        if on:
            glow(c, x, 300, 80, color=0xFFF2C6, a=200)
            label(c, 'zakat', x, 420, 36, PRAT)
    part = ap(t, m, '03')
    for k in range(20):
        x = 560 + (k % 5) * 40
        y = 600 - (k // 5) * 26
        if k == 19:
            x, y = lerp(x, 980, part), lerp(y, 520, part)
        coin(c, x, y)


def purify(c, t, d, m):
    vgrad(c, *PRAT_BG)
    sh = ap(t, m, '06')
    for k in range(20):
        coin(c, 400 + (k % 5) * 40, 560 - (k // 5) * 26, shine=sh)
    if sh > 0:
        motes(c, t, (360, 380, 600, 620), n=16, color=0xFFF6D8, seed=4)
    heart(c, 900, 420, 0.9, mix(0xC9A0A8, 0xE26D8A, sh))
    glow(c, 900, 420, 160 * sh, color=0xFFF2C6, a=180)


def bowls(c, t, d, m):
    vgrad(c, *PRAT_BG)
    for k in range(4):
        x = 250 + k * 260
        fill = clamp01(t * 0.5 - k * 0.4)
        c.drawOval(skia.Rect(x - 90, 500, x + 90, 560), paint(0xD9C3A0))
        for j in range(int(5 * fill)):
            coin(c, x - 50 + j * 25, 500, r=16)
    label(c, 'les pauvres, ceux qui en ont besoin', 640, 300, 44, PRAT, a=ap(t, m, '07'))


def two_kinds(c, t, d, m):
    vgrad(c, *PRAT_BG)
    a1, a2 = ap(t, m, '09'), ap(t, m, '10')
    rrect(c, 140, 220, 600, 520, 24, 0xFFFFFF, a=int(255 * a1))
    label(c, 'sadaqa', 370, 330, 60, PRAT, a=a1)
    label(c, 'quand je veux', 370, 420, 40, INK, a=a1)
    rrect(c, 680, 220, 1140, 520, 24, 0xFFFFFF, a=int(255 * a2))
    label(c, 'zakat', 910, 330, 60, PRAT, a=a2)
    label(c, 'chaque année', 910, 420, 40, INK, a=a2)


def plan_zakat(film):
    return [
        ('01_calculs', calc, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_pilier', coins_pile, ['02', '03', '04'], 0.6, 0.6, dict(top=True)),
        ('03_purifie', purify, ['05', '06'], 0.5, 0.8, dict(top=True)),
        ('04_bols', bowls, ['07', '08'], 0.5, 0.8, dict(top=True)),
        ('05_difference', two_kinds, ['09', '10'], 0.5, 1.0, dict(top=True)),
        ('06_retenir', R('La zakat purifie mon cœur et aide les autres.', PRAT, PRAT_BG), ['11'], 0.6, 1.8,
         dict(no_caption=True)),
        ('07_question', Q(['Qu\'est-ce qui différencie', 'la zakat de la sadaqa ?']), ['12'], 0.5, 2.2,
         dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Al-Ma'un =======================
def pencil_case(c, t, d, m):
    vgrad(c, 0xF3EBDD, 0xEADFCB, 0, 420)
    c.drawRect(skia.Rect(0, 420, W, H), paint(0xD9C3A0))
    rrect(c, 120, 440, 1160, 480, 8, 0x9C7A52)
    rrect(c, 300, 360, 560, 440, 20, 0x4C7BD0)
    rrect(c, 330, 380, 400, 420, 6, 0xF4F4F8)
    x = lerp(460, 860, ease(clamp01((t - 1.5) / 1.2)))
    rrect(c, x, 410, x + 70, 438, 6, 0xF2A0B5)
    rrect(c, 820, 400, 1000, 438, 4, 0xFFFFFF)


def forgetful(c, t, d, m):
    vgrad(c, 0xC9CCD6, 0xE6E6EC)
    for k in range(4):   # des portes fermées
        x = 220 + k * 280
        rrect(c, x - 70, 220, x + 70, 520, 10, 0x8A7A6A)
        c.drawCircle(x + 45, 380, 7, paint(0xC9A24A))
    c.drawOval(skia.Rect(560, 580, 720, 620), paint(0xFFFFFF))   # une assiette vide


def small_things(c, t, d, m):
    vgrad(c, *VLAV)
    for k in range(3):
        x = 280 + k * 360
        rrect(c, x - 80, 200, x + 80, 520, 10, 0xC9A27A)
        c.drawCircle(x + 50, 370, 7, paint(0x8A6A4A))
    u = (t * 0.25) % 1
    x = lerp(150, 1150, u)
    item = int(t / 4) % 3
    c.save(); c.translate(x, 600)
    if item == 0:   # un seau
        poly(c, [(-40, -40), (40, -40), (30, 30), (-30, 30)], 0x8CA0B8)
        c.drawArc(skia.Rect(-40, -80, 40, 0), 180, 180, False, paint(0x5A6A7A, stroke=5))
    elif item == 1:   # une marmite
        rrect(c, -55, -30, 55, 30, 14, 0x6B6B7A); rrect(c, -70, -40, 70, -24, 6, 0x5A5A6A)
    else:   # une salière
        rrect(c, -22, -40, 22, 34, 10, 0xFFFFFF); rrect(c, -22, -50, 22, -34, 6, 0xC9C9D9)
    c.restore()
    label(c, 'al-ma\'un', 640, 690, 60, VIOLET, a=ap(t, m, '08'))


def plan_maun(film):
    return [
        ('01_gomme', pencil_case, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_sourate', mushaf(film, 107, '02'), ['02'], 0.6, 0.8, dict(top=True)),
        ('03_oublient', forgetful, ['03', '04', '05', '06', '07'], 0.5, 0.6, dict(top=True)),
        ('04_petites', small_things, ['08', '09'], 0.5, 1.2, dict(top=True)),
        ('05_retenir', R('Je prête et j\'aide, même pour une toute petite chose.', VIOLET, VLAV), ['10'], 0.6, 1.8,
         dict(no_caption=True)),
        ('06_question', Q(['Que veut dire', 'al-Ma\'un ?']), ['11'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Les voisins =======================
def soup(c, t, d, m):
    kitchen(c, t)
    rrect(c, 300, 470, 980, 500, 8, 0x9C7A52)
    pot(c, 500, 400, t)
    n = 3 + (1 if t > 2.5 else 0)
    for k in range(n):
        x = 720 + k * 70
        c.drawOval(skia.Rect(x - 30, 440, x + 30, 470), paint(0xFFFFFF if k < 3 else 0xFFE3A8))


def corridor(c, t, d, m):
    vgrad(c, 0xEFE7DA, 0xE2D6C2, 0, 520)
    c.drawRect(skia.Rect(0, 520, W, H), paint(0xC9B8A0))
    for k in range(4):
        x = 200 + k * 290
        rrect(c, x - 70, 230, x + 70, 520, 8, (0x8A6A4A, 0x5B8DB8, 0x3FA36B, 0xC84C6A)[k])
        c.drawCircle(x + 45, 380, 7, paint(0xC9A24A))
        rrect(c, x - 30, 200, x + 30, 220, 4, 0xFFFFFF)
    g = ap(t, m, '03')
    for k in range(4):
        glow(c, 200 + k * 290, 380, 90 * g, color=0xFFF2C6, a=120)


def add_water(c, t, d, m):
    kitchen(c, t)
    rrect(c, 300, 470, 980, 500, 8, 0x9C7A52)
    pot(c, 640, 400, t)
    tilt = ease(clamp01(t / 1.5))
    c.save(); c.translate(780, 220); c.rotate(-60 * tilt)
    poly(c, [(-30, -50), (30, -50), (24, 50), (-24, 50)], 0xCFE9F5)
    c.restore()
    if tilt > 0.8:
        for k in range(6):
            u = (t * 2 + k / 6) % 1
            c.drawCircle(730 - 30 * u, 240 + 100 * u, 6, paint(0x8CC8E6))


def door_bowl(c, t, d, m):
    vgrad(c, 0xEFE7DA, 0xE2D6C2, 0, 520)
    c.drawRect(skia.Rect(0, 520, W, H), paint(0xC9B8A0))
    rrect(c, 520, 180, 760, 520, 8, 0x5B8DB8)
    op = ap(t, m, '08')
    if op > 0:
        c.drawRect(skia.Rect(740 - 30 * op, 180, 760, 520), paint(0xFFF2C6))
        glow(c, 750, 350, 120 * op, color=0xFFF2C6, a=200)
    c.drawOval(skia.Rect(600, 560, 700, 600), paint(0xFFFFFF))
    c.drawOval(skia.Rect(610, 556, 690, 576), paint(0xE2A35A))
    for k in range(3):
        u = (t * 0.5 + k / 3) % 1
        c.drawCircle(630 + 20 * k, 540 - 80 * u, 8, paint(0xFFFFFF, int(150 * (1 - u))))
    label(c, 'bonjour !', 920, 300, 50, BON, a=ap(t, m, '08', 1.0))


def plan_voisins(film):
    return [
        ('01_soupe', soup, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_couloir', corridor, ['02', '03', '04', '05'], 0.6, 0.6, dict(top=True)),
        ('03_eau', add_water, ['06'], 0.5, 0.6, dict(top=True)),
        ('04_porte', door_bowl, ['07', '08'], 0.4, 1.2, dict(top=True)),
        ('05_retenir', R('Avec mes voisins, je fais le bien, comme le Prophète ﷺ l\'a demandé.', BON, BON_BG), ['09'],
         0.6, 1.8, dict(no_caption=True)),
        ('06_question', Q(['Que conseille le Prophète ﷺ', 'quand on fait une soupe ?']), ['10'], 0.5, 2.2,
         dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= La Hijra =======================
def boxes(c, t, d, m):
    vgrad(c, 0xF3EBDD, 0xEADFCB, 0, 480)
    c.drawRect(skia.Rect(0, 480, W, H), paint(0xD9C3A0))
    for k, (x, y, w, h) in enumerate(((260, 420, 220, 160), (520, 440, 180, 140), (480, 300, 160, 140), (820, 400, 240, 180))):
        rrect(c, x, y, x + w, y + h, 4, 0xC8955A)
        c.drawLine(x, y + h * 0.3, x + w, y + h * 0.3, paint(0xA8783A, stroke=4))


def night_leave(c, t, d, m):
    vgrad(c, 0x0E1A3A, 0x2F4A80, 0, 520)
    c.drawRect(skia.Rect(0, 520, W, H), paint(0x2A2640))
    stars(c, t, n=60, seed=6, ymax=420)
    poly(c, [(700, 520), (980, 260), (1280, 520)], 0x3A3550)
    for k in range(10):
        rrect(c, 60 + k * 60, 480, 100 + k * 60, 520, 3, 0x3A3F6E)
    u = clamp01((t - (m['04'][0] if '04' in m else 0)) / 5)
    # le chemin vers la montagne se trace peu à peu (plus de lumières qui joueraient les voyageurs)
    n = int(18 * u)
    for k in range(n):
        f0, f1 = k / 18, (k + 0.5) / 18
        c.drawLine(lerp(300, 900, f0), lerp(560, 420, f0), lerp(300, 900, f1), lerp(560, 420, f1),
                   paint(0xC9B98A, 200, stroke=6))


def cave(c, t, d, m):
    vgrad(c, 0x0E1A3A, 0x2F4A80)
    stars(c, t, n=50, seed=9, ymax=300)
    poly(c, [(0, 320), (300, 200), (700, 260), (1000, 180), (W, 300), (W, H), (0, H)], 0x3A3550)
    c.drawOval(skia.Rect(480, 420, 800, 640), paint(0x15121F))
    # (plus de petites lumières dans la grotte : une lumière ne joue jamais le rôle d'une personne)
    steps = ap(t, m, '07')
    if steps > 0:   # des ombres de pas juste au-dessus
        for k in range(6):
            x = 460 + k * 70 + 20 * math.sin(t * 2)
            c.drawOval(skia.Rect(x, 380 - (k % 2) * 10, x + 30, 396 - (k % 2) * 10), paint(0x0A0A12, int(200 * steps)))
    w = ap(t, m, '09')
    if w > 0:
        glow(c, 640, 560, 260 * w, color=0xFFF2C6, a=160)
        label(c, 'Allah est avec nous', 640, 232, 54, 0xFFF2C6, a=ap(t, m, '10'))   # sous un sous-titre de deux lignes


def medina_joy(c, t, d, m):
    vgrad(c, 0xF7B58A, 0xFFE2B5, 0, 470)
    c.drawRect(skia.Rect(0, 470, W, H), paint(0xE8CB98))
    c.drawCircle(1000, 300, 70, paint(0xFFD25A))
    for k in range(9):   # palmiers
        x = 60 + k * 150
        c.drawLine(x, 470, x + 10, 330, paint(0x8A6A4A, stroke=10))
        for j in range(5):
            a = math.radians(200 + j * 35)
            c.drawLine(x + 10, 330, x + 10 + 70 * math.cos(a), 330 + 40 * math.sin(a), paint(0x5E9B57, stroke=8))
    joy = ap(t, m, '12')
    for k in range(int(24 * joy)):
        u = clamp01(joy * 2 - k * 0.03)
        x = lerp(80 + (k * 53) % 1100, 640, u * 0.6)
        glow(c, x, 560 + (k % 4) * 25, 16, color=0xFFF2C6, a=230)
    if joy > 0:
        motes(c, t, (0, 0, W, 500), n=30, color=0xFFF4D0, seed=2)


def plan_hijra(film):
    return [
        ('01_cartons', boxes, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_depart', night_leave, ['02', '03', '04'], 0.6, 0.6, dict(top=True)),
        ('03_grotte', cave, ['05', '06', '07', '08', '09', '10'], 0.5, 0.8, dict(top=True)),
        ('04_medine', medina_joy, ['11', '12'], 0.5, 1.4, dict(top=True)),
        ('05_retenir', R('Quand Allah est avec moi, je n\'ai rien à craindre.', SIRA, SIRA_BG), ['13'], 0.6, 1.8,
         dict(no_caption=True)),
        ('06_question', Q(['Qu\'a dit le Prophète ﷺ', 'à Abou Bakr dans la grotte ?']), ['14'], 0.5, 2.2,
         dict(no_caption=True, fade_out=0.8)),
    ]


PLANS = {'croire-six-piliers': plan_piliers, 'pratique-zakat': plan_zakat, 'coran-al-maun': plan_maun,
         'bon-caractere-voisins': plan_voisins, 'sira-hijra': plan_hijra}
DESERT = ('depart', 'grotte', 'medine')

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
