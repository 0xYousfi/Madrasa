"""Le niveau 5 (l'arbre qui donne des fruits), série 3 — d'après docs/storyboards/<id>.md.
Usage : python3 v_fruits_3.py <id de la leçon> [frames|render]

Règle absolue : ni prophète, ni ange, ni compagnon, ni personne de l'histoire sainte n'est montré,
pas même une main ou une silhouette. L'enfant (« tu ») n'est pas dessiné non plus : seulement
les décors, les objets, les animaux et la lumière."""
import json
import math
import os
import sys

import skia

from decors import appear, question_card, refrain
from film import DEPOT, Film
from kit import W, H, INK, clamp01, draw_arabic, ease, hills, lerp, mix, motes, paint, poly, pop, vgrad
from v_croire_allah_unique import stars
from v_fleurs_1 import Q, R, rrect
from v_fleurs_3 import ap
from v_fleurs_4 import word_hi
from v_fruits_1 import coin
from v_jeune_arbre_1 import glow, label
from v_jeune_arbre_2 import lantern
from v_jeune_arbre_3 import mushaf
from v_lettres import ORANGE, PECHE, faconner, peach
from v_pousse_1 import VIOLET, LAV, SIRA, SIRA_BG
from v_pousse_2 import BON, BON_BG

VLAV = (LAV, 0xF8F4FF)


# ======================= Al-Humaza =======================
def playground(c, t, d, m):
    vgrad(c, 0x9FD0E6, 0xE7F5FA, 0, 420)
    c.drawRect(skia.Rect(0, 420, W, H), paint(0xC9B8A0))
    rrect(c, 160, 160, 1120, 420, 8, 0xE9D2A8)
    for k in range(6):
        rrect(c, 210 + k * 150, 210, 290 + k * 150, 290, 6, 0xBFE3F2)
    for k in range(3):
        sc = pop(t, 0.6 + 0.4 * k)
        if sc > 0:
            c.save(); c.translate(300 + k * 340, 560); c.scale(sc, sc)
            rrect(c, -70, -36, 70, 36, 30, 0xFFFFFF)
            label(c, 'ha ha', 0, 12, 36, 0x8A4B00)
            c.restore()


def grimace(c, t, d, m):
    vgrad(c, *VLAV)
    c.save(); c.translate(640, 380)
    rrect(c, -220, -150, 220, 150, 80, 0xFFFFFF)
    c.drawCircle(-70, -30, 20, paint(INK)); c.drawCircle(70, -30, 20, paint(INK))
    p = skia.Path(); p.moveTo(-90, 60); p.quadTo(0, 20, 90, 60)
    c.drawPath(p, paint(INK, stroke=8))
    c.restore()
    x = ap(t, m, '04')
    if x > 0:
        c.drawLine(380, 160, 380 + 520 * x, 600, paint(0xC84C6A, stroke=14))


def counting(c, t, d, m):
    vgrad(c, *VLAV)
    fly = ap(t, m, '08')
    for k in range(25):
        x0, y0 = 480 + (k % 5) * 40, 600 - (k // 5) * 26
        if fly > 0:
            a = 2 * math.pi * k / 25
            x0, y0 = x0 + 500 * fly * math.cos(a), y0 - 400 * fly * abs(math.sin(a))
        coin(c, x0, y0, a=int(255 * (1 - 0.8 * fly)))
    n = int((t * 3) % 25) + 1
    if fly <= 0:
        label(c, str(n), 900, 400, 90, VIOLET)


def plan_humaza(film):
    return [
        ('01_recre', playground, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_sourate', mushaf(film, 104, '02', size=22), ['02'], 0.6, 0.8, dict(top=True)),
        ('03_grimace', grimace, ['03', '04'], 0.4, 0.6, dict(top=True)),
        ('04_argent', counting, ['05', '06', '07', '08', '09'], 0.4, 1.0, dict(top=True)),
        ('05_retenir', R('Je ne me moque de personne, et je n\'aime pas l\'argent plus que tout.', VIOLET, VLAV), ['10'],
         0.6, 1.8, dict(no_caption=True)),
        ('06_question', Q(['De qui parle', 'la sourate al-Humaza ?']), ['11'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= La mosquée de Médine =======================
def classroom_chair(c, t, d, m):
    vgrad(c, 0xF3EBDD, 0xEADFCB, 0, 420)
    c.drawRect(skia.Rect(0, 420, W, H), paint(0xD9C3A0))
    rrect(c, 340, 80, 940, 280, 8, 0x2F5D4A)
    for k in range(4):
        x = 230 + k * 280
        rrect(c, x - 90, 450, x + 90, 480, 6, 0x9C7A52)
    x = lerp(1180, 930, ease(clamp01((t - 1.2) / 1.5)))
    rrect(c, x - 30, 480, x + 30, 500, 4, 0xE26D8A)
    c.drawLine(x - 26, 500, x - 26, 580, paint(0xC84C6A, stroke=6)); c.drawLine(x + 26, 500, x + 26, 580, paint(0xC84C6A, stroke=6))
    c.drawLine(x + 26, 480, x + 26, 400, paint(0xC84C6A, stroke=6))


def building(c, t, d, m):
    vgrad(c, 0x9FD0E6, 0xFBE6C2, 0, 470)
    c.drawRect(skia.Rect(0, 470, W, H), paint(0xE8CB98))
    up = clamp01(t / max(2.0, d - 2))
    for k in range(6):   # des troncs de palmiers dressés
        x = 300 + k * 136
        h = 260 * clamp01(up * 6 - k)
        rrect(c, x - 14, 470 - h, x + 14, 470, 6, 0x9B7650)
    roof = clamp01(up * 6 - 5.5)
    if roof > 0:
        rrect(c, 270, 190, 1010, 216, 4, mix(0xE8CB98, 0x6B8A4A, roof))
    for k in range(int(10 * up)):   # des murs de pierres
        rrect(c, 260 + (k % 5) * 30, 440 - (k // 5) * 24, 288 + (k % 5) * 30, 462 - (k // 5) * 24, 3, 0xC8A87A)
        rrect(c, 900 + (k % 5) * 30, 440 - (k // 5) * 24, 928 + (k % 5) * 30, 462 - (k // 5) * 24, 3, 0xC8A87A)


def brothers(c, t, d, m):
    vgrad(c, 0x2A3F6E, 0x6A5A8A)
    stars(c, t, n=40, seed=7)
    pair = ap(t, m, '06')
    for k in range(4):
        y = 300 if k < 2 else 520
        xa = (300 if k % 2 == 0 else 800)
        dx = 90 * (1 - ease(pair))
        lantern(c, xa - dx + 40, y, 0.9, 1.0, color=0xFFD27A)
        lantern(c, xa + 120 + dx, y, 0.9, 1.0, color=0xBFE3F2)
    share = ap(t, m, '09')
    if share > 0:
        glow(c, 640, 400, 300 * share, color=0xFFF2C6, a=150)
        label(c, 'la moitié !', 640, 680, 50, 0xFFF2C6, a=share)


def market(c, t, d, m):
    vgrad(c, 0xF7B58A, 0xFFE2B5, 0, 470)
    c.drawRect(skia.Rect(0, 470, W, H), paint(0xE8CB98))
    for k in range(4):
        x = 200 + k * 280
        poly(c, [(x - 110, 300), (x + 110, 300), (x + 130, 340), (x - 130, 340)], (0xC84C6A, 0x3FA36B, 0x4C7BD0, 0xF2C14E)[k])
        rrect(c, x - 100, 420, x + 100, 470, 6, 0x9C7A52)
        for j in range(5):
            c.drawCircle(x - 70 + j * 35, 410, 14, paint((0x8A4A26, 0xE24C4C, 0xF2A05A)[j % 3]))
        c.drawLine(x - 110, 340, x - 110, 470, paint(0x6B4A2A, stroke=6)); c.drawLine(x + 110, 340, x + 110, 470, paint(0x6B4A2A, stroke=6))
    label(c, 'le marché', 640, 650, 50, SIRA, a=ap(t, m, '10'))


def plan_medine(film):
    return [
        ('01_classe', classroom_chair, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_construction', building, ['02', '03', '04', '05'], 0.6, 0.6, dict(top=True)),
        ('03_freres', brothers, ['06', '07', '08', '09'], 0.5, 0.6, dict(top=True)),
        ('04_marche', market, ['10', '11'], 0.5, 1.0, dict(top=True)),
        ('05_retenir', R('Les musulmans sont frères : on partage et on s\'entraide.', SIRA, SIRA_BG), ['12'], 0.6, 1.8,
         dict(no_caption=True)),
        ('06_question', Q(['Qu\'a proposé Sa\'d', 'à son frère \'Abd ar-Rahman ?']), ['13'], 0.5, 2.2,
         dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Younous =======================
def dark_room(c, t, d, m):
    dark = clamp01((t - 1.0) / 0.3)
    vgrad(c, mix(0x3A4A78, 0x05070E, dark), mix(0x5A6A98, 0x0A0E1A, dark))
    if dark < 1:
        rrect(c, 120, 400, 760, 560, 24, 0x6B5A8E)
    blink = 0.5 + 0.5 * math.sin(t * 9)
    glow(c, 900, 500, 60 * (1 - dark * 0.7) * blink, color=0xFFD9A0, a=200)


def sea(c, t, y=420, night=0.0):
    vgrad(c, mix(0x9FD0E6, 0x16244A, night), mix(0xE7F5FA, 0x3A4F86, night), 0, y)
    vgrad(c, mix(0x2F6EA8, 0x0E2A4A, night), mix(0x1E4E80, 0x061428, night), y, H)
    for k in range(6):
        yy = y + 30 + k * 50
        c.drawLine(0, yy + 6 * math.sin(t * 2 + k), W, yy + 6 * math.sin(t * 2 + k + 1), paint(0x5A8EC0, 80, stroke=3))


def city_sea(c, t, d, m):
    sea(c, t)
    for k in range(7):
        x = 60 + k * 90
        rrect(c, x, 330, x + 70, 420, 4, 0xE8D8B8)
    left = ap(t, m, '05')
    x = lerp(800, 1300, left)
    poly(c, [(x - 120, 400), (x + 120, 400), (x + 90, 440), (x - 90, 440)], 0x8A5A3A)
    c.drawLine(x, 400, x, 260, paint(0x6B4A2A, stroke=6))
    poly(c, [(x, 270), (x + 90, 380), (x, 380)], 0xF4F0E6)


def boat_lots(c, t, d, m):
    sea(c, t, night=0.4)
    x = 640
    poly(c, [(x - 220, 380), (x + 220, 380), (x + 170, 450), (x - 170, 450)], 0x8A5A3A)
    for k in range(8):   # des sacs : le bateau est trop chargé
        rrect(c, x - 200 + k * 50, 330 - (k % 2) * 20, x - 160 + k * 50, 380, 8, 0xD9C3A0)
    c.drawLine(x, 380, x, 180, paint(0x6B4A2A, stroke=8))
    lots = ap(t, m, '07')
    for k in range(3):
        rrect(c, 520 + k * 90, 560, 590 + k * 90, 620, 6, 0xF4F0E6 if k != 1 or lots < 0.5 else 0xE26D8A, a=int(255 * lots))


def fish(c, x, y, s, t):
    c.save(); c.translate(x, y); c.scale(s, s)
    c.drawOval(skia.Rect(-260, -120, 240, 120), paint(0x4A6A9A))
    poly(c, [(230, 0), (340, -90), (320, 0), (340, 90)], 0x4A6A9A)
    c.drawOval(skia.Rect(-220, -20, 200, 100), paint(0x7A9AC8))
    c.drawCircle(-180, -40, 12, paint(0xFFFFFF)); c.drawCircle(-182, -40, 6, paint(INK))
    c.restore()


def in_fish(c, t, d, m):
    vgrad(c, 0x061428, 0x0E2A4A)
    for k in range(20):
        u = (t * 0.2 + k / 20) % 1
        c.drawCircle((k * 71) % W, H - u * H, 4 + k % 4, paint(0x5A8EC0, 120))
    fish(c, 640, 400, 1.3 + 0.02 * math.sin(t), t)
    inv = ap(t, m, '09')
    if inv > 0:
        glow(c, 680, 400, 50, color=0xFFF2C6, a=255 * inv)
    up = ap(t, m, '11')
    if up > 0:
        y = lerp(400, 60, ease(up))
        glow(c, 680, y, 40, color=0xFFF2C6, a=230)
        glow(c, 640, 60, 200 * up, color=0xFFF2C6, a=160)


def beach(c, t, d, m):
    vgrad(c, 0x9FD0E6, 0xFFF0C8, 0, 360)
    vgrad(c, 0x2F6EA8, 0x5A9AC8, 360, 470)
    poly(c, [(0, 470), (W, 420), (W, H), (0, H)], 0xF2E2C0)
    c.drawCircle(1050, 140, 60, paint(0xFFD25A))
    g = clamp01(t / 3)
    c.drawLine(500, 600, 520, 600 - 120 * g, paint(0x5E9B57, stroke=8))
    for k in range(int(5 * g)):
        c.drawOval(skia.Rect(470 + (k % 2) * 60, 560 - k * 24, 540 + (k % 2) * 60, 590 - k * 24), paint(0x7DB56B))
    glow(c, 640, 600, 30, color=0xFFF2C6, a=220)
    back = ap(t, m, '13')
    for k in range(int(20 * back)):
        glow(c, 900 + (k % 5) * 40, 520 + (k // 5) * 30, 12, color=0xFFF2C6, a=220)


def plan_younous(film):
    return [
        ('01_noir', dark_room, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_ville', city_sea, ['02', '03', '04', '05'], 0.6, 0.6, dict(top=True)),
        ('03_bateau', boat_lots, ['06', '07'], 0.5, 0.6, dict(top=True)),
        ('04_poisson', in_fish, ['08', '09', '10', '11'], 0.5, 0.8, dict(top=True)),
        ('05_plage', beach, ['12', '13'], 0.5, 1.2, dict(top=True)),
        ('06_retenir', R('Même dans le noir, Allah entend mon invocation.', VIOLET, VLAV), ['14'], 0.6, 1.8,
         dict(no_caption=True)),
        ('07_question', Q(['Qu\'a fait Younous', 'dans le ventre du poisson ?']), ['15'], 0.5, 2.2,
         dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Aider les pauvres =======================
def groceries(c, t, d, m):
    vgrad(c, 0xFFF6E6, 0xFBEBD0, 0, 480)
    c.drawRect(skia.Rect(0, 480, W, H), paint(0xE9D6B8))
    rrect(c, 260, 470, 1020, 500, 8, 0x9C7A52)
    c.save(); c.translate(640, 400)
    poly(c, [(-150, -120), (150, -120), (130, 70), (-130, 70)], 0xD9B98A)
    items = [(0xF2C14E, -80), (0xFFFFFF, -20), (0xE24C4C, 40), (0x8CC27A, 90)]
    for k, (col, x) in enumerate(items):
        y = lerp(-400, -150, ease(clamp01(t * 0.8 - k * 0.4)))
        rrect(c, x - 30, y - 40, x + 30, y + 30, 8, col)
    c.restore()


def table_place(c, t, d, m):
    vgrad(c, *BON_BG)
    rrect(c, 200, 420, 1080, 460, 8, 0x9C7A52)
    p = ap(t, m, '03')
    x = lerp(400, 880, ease(p))
    c.drawOval(skia.Rect(x - 90, 380, x + 90, 420), paint(0xFFFFFF))
    c.drawOval(skia.Rect(x - 60, 376, x + 60, 396), paint(0xE2A35A))
    glow(c, 880, 360, 120, color=0xFFF2C6, a=150)
    fa = ap(t, m, '05')
    label(c, 'pour Allah', 640, 220, 60, BON, a=fa)
    mer = ap(t, m, '06')
    if mer > 0:
        label(c, 'merci', 640, 600, 46, INK, a=max(0.4, 1 - mer))
        c.drawLine(560, 586, 560 + 160 * mer, 586, paint(0xC84C6A, stroke=6))


def salams(c, t, d, m):
    vgrad(c, *BON_BG)
    for k in range(12):
        a = clamp01(t * 0.9 - k * 0.3)
        if a <= 0:
            continue
        x, y = 150 + (k % 4) * 330, 230 + (k // 4) * 160
        rrect(c, x - 90, y - 40, x + 90, y + 30, 30, 0xFFFFFF, a=int(240 * a))
        label(c, 'salam', x, y + 10, 38, BON, a=a)


def plan_pauvres(film):
    return [
        ('01_sac', groceries, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_table', table_place, ['02', '03', '04', '05', '06'], 0.5, 0.6, dict(top=True)),
        ('03_salam', salams, ['07', '08', '09', '10'], 0.5, 1.0, dict(top=True)),
        ('04_retenir', R('J\'aide les pauvres pour Allah, sans attendre de merci.', BON, BON_BG), ['11'], 0.6, 1.8,
         dict(no_caption=True)),
        ('05_question', Q(['Pourquoi les gens du Coran', 'donnent-ils à manger aux pauvres ?']), ['12'], 0.5, 2.2,
         dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Lire des mots du Coran =======================
NAS = json.load(open(f'{DEPOT}/assets/quran/114.json'))['verses']


def quran_page(c, t, d, m):
    vgrad(c, 0xFFF6E6, 0xFBEBD0, 0, 480)
    c.drawRect(skia.Rect(0, 480, W, H), paint(0xB5804D))
    rrect(c, 300, 200, 980, 560, 10, 0xFFFDF5)
    rrect(c, 316, 216, 964, 544, 8, 0xC9A24A, stroke=4)
    for k, v in enumerate(NAS[:4]):
        draw_arabic(c, v, 640, 290 + k * 70, 40, INK)


def three_words(c, t, d, m):
    peach(c)
    draw_arabic(c, NAS[0], 640, 220, 44, 0x9A93A8)
    draw_arabic(c, NAS[1], 640, 285, 44, 0x9A93A8)
    words = (('قُلْ', 'qoul : dis !', '04', (2, 3)), ('رَبِّ', 'rab-bi : Seigneur', '05', (2, 3, 4)),
             ('مَلِكِ', 'ma-li-ki : Roi', '08', ()))
    for k, (w, lab, rid, hi) in enumerate(words):
        a = ap(t, m, rid)
        if a <= 0:
            continue
        x = 1040 - k * 400
        hl = hi if (rid == '05' and ap(t, m, '06') > 0) else ()
        word_hi(c, w, x, 500, 140, hi_clusters=hl, color=ORANGE, a=int(255 * a))
        label(c, lab, x, 620, 40, ORANGE, a=a)
    label(c, 'an-Nas', 640, 700, 40, ORANGE, a=ap(t, m, '09'))


def plan_mots(film):
    faconner(film.video)
    return [
        ('01_coran', quran_page, ['01', '02', '03'], 0.8, 0.6, dict(top=True)),
        ('02_mots', three_words, ['04', '05', '06', '07', '08', '09'], 0.5, 1.2, dict(top=True)),
        ('03_retenir', lambda c, t, d, m: refrain(c, t, 'Lettre par lettre, je lis le Coran !', color=ORANGE,
                                                  bg=(PECHE, 0xFFF8F1), arabic='قُلْ  رَبِّ  مَلِكِ'), ['10'], 0.6, 1.8,
         dict(no_caption=True)),
        ('04_question', Q(['Dans رَبِّ,', 'quelle lettre est doublée ?']), ['11'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


PLANS = {'coran-al-humaza': plan_humaza, 'sira-mosquee-medine': plan_medine, 'coran-younous': plan_younous,
         'bon-caractere-aider-pauvres': plan_pauvres, 'arabe-mots-coran': plan_mots}
DESERT = ('construction', 'marche')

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
