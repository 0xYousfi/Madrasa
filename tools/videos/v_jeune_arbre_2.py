"""Le jeune arbre, série 2 — d'après docs/storyboards/<id>.md (les lettres ر ز س ش sont dans v_lettres_2.py).
Usage : python3 v_jeune_arbre_2.py <id de la leçon> [frames|render]

Règle absolue : ni prophète, ni compagnon, ni personne de l'histoire sainte n'est montré,
pas même une main ou une silhouette. Les gestes de la prière sont faits par Rayan, un enfant d'aujourd'hui."""
import math
import os
import sys

import skia

from decors import appear, mecca, question_card, refrain
from film import Film
from kit import W, H, C, INK, blink_at, clamp01, draw_text, ease, hills, kid, lerp, mix, motes, paint, poly, pop, vgrad
from v_coran_al_ikhlas import desert
from v_croire_allah_unique import stars
from v_jeune_arbre_1 import FOI, FOI_BG, RAYAN, glow, label, secret_box
from v_pousse_1 import LINA, VIOLET, LAV, question_mark
from v_pousse_2 import BON, BON_BG, PRAT, PRAT_BG, fig, medina

ELIAS = dict(skin=0xE7B48C, hair=0x4A3222, shirt=0x5B9BD5, pants=0x3A4F6B)
SAMI = dict(skin=0xC48E66, hair=0x1E1611, shirt=0xE0893A, pants=0x34506B)


# ======================= Les gestes de la prière =======================

def mosque_rows(c, t, d, m):
    vgrad(c, 0xFFF8EA, 0xF3E6CC)
    for x in range(140, W, 250):   # des arcs
        p = skia.Path()
        p.moveTo(x - 90, 420); p.lineTo(x - 90, 200); p.cubicTo(x - 90, 90, x + 90, 90, x + 90, 200); p.lineTo(x + 90, 420)
        c.drawPath(p, paint(0xE9DAB8))
        glow(c, x, 200, 80, color=0xFFFFFF, a=120)
    c.drawRect(skia.Rect(0, 420, W, H), paint(0xC9A57A))
    for r in range(3):   # des rangées de tapis, sans personne
        y = 470 + r * 90
        for k in range(7):
            x = 90 + k * 165 + (r % 2) * 40
            c.save(); c.translate(x, y); c.scale(1, 0.45)
            c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-60, -80, 60, 80), 10, 10), paint((0x2F7D5B, 0x8E3B46, 0x2F5DA8)[r]))
            c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-48, -68, 48, 68), 8, 8), paint(0xC9A24A, stroke=5))
            c.restore()
    motes(c, t, (0, 100, W, 420), n=18, color=0xFFFFFF, seed=0.2)


# Les poses de Rayan, vu de profil (tourné vers la droite) : points (x, y) depuis ses pieds.
POSES = {
    'debout': dict(foot=(0, 0), knee=(0, -62), hip=(0, -124), sh=(4, -196), head=(8, -230), el=(8, -156), hand=(10, -116)),
    'takbir': dict(foot=(0, 0), knee=(0, -62), hip=(0, -124), sh=(4, -196), head=(8, -230), el=(40, -170), hand=(44, -218)),
    'roukou': dict(foot=(0, 0), knee=(0, -62), hip=(0, -124), sh=(72, -128), head=(108, -126), el=(46, -98), hand=(14, -70)),
    'soujoud': dict(foot=(-46, -6), knee=(22, -12), hip=(-12, -70), sh=(62, -38), head=(96, -22), el=(70, -16), hand=(86, -6)),
    'assis': dict(foot=(-46, -6), knee=(44, -14), hip=(-16, -40), sh=(-10, -112), head=(-6, -146), el=(10, -72), hand=(34, -32)),
}


def rayan_pose(c, x, y, s, a, b, k):
    """Rayan entre deux poses (k de 0 à 1)."""
    P = {n: (lerp(POSES[a][n][0], POSES[b][n][0], k), lerp(POSES[a][n][1], POSES[b][n][1], k)) for n in POSES[a]}
    c.save(); c.translate(x, y); c.scale(s, s)

    def seg(p1, p2, w, col):
        q = skia.Paint(AntiAlias=True, Color=C(col), StrokeWidth=w, Style=skia.Paint.kStroke_Style,
                       StrokeCap=skia.Paint.kRound_Cap)
        c.drawLine(*p1, *p2, q)
    seg(P['hip'], P['knee'], 24, RAYAN['pants']); seg(P['knee'], P['foot'], 20, RAYAN['pants'])
    seg(P['hip'], P['sh'], 46, RAYAN['shirt'])
    seg(P['sh'], P['el'], 16, RAYAN['shirt']); seg(P['el'], P['hand'], 14, RAYAN['shirt'])
    c.drawCircle(*P['hand'], 8, paint(RAYAN['skin']))
    hx, hy = P['head']
    c.drawCircle(hx, hy, 30, paint(RAYAN['skin']))
    hair = skia.Path()
    hair.addArc(skia.Rect(hx - 32, hy - 32, hx + 30, hy + 26), 160, 200)
    c.drawPath(hair, paint(RAYAN['hair']))
    c.restore()


def prayer(c, t, d, m):
    vgrad(c, 0xFFF8EA, 0xF3E6CC, 0, 520)
    c.drawRect(skia.Rect(0, 520, W, H), paint(0xC9A57A))
    c.save(); c.translate(640, 560); c.scale(1, 0.28)   # le tapis
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-260, -170, 260, 170), 16, 16), paint(0x2F7D5B))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-236, -146, 236, 146), 14, 14), paint(0xC9A24A, stroke=8))
    c.restore()
    label(c, 'vers la Kaaba', 1030, 250, 34, PRAT, appear(t, m, '05'))
    if appear(t, m, '05') > 0:
        poly(c, [(1165, 226), (1205, 240), (1165, 254)], PRAT)
    # La suite des gestes : (réplique où il commence, pose).
    seq = [('05', 'debout'), ('06', 'takbir'), ('07', 'roukou'), ('08', 'debout'), ('09', 'soujoud'), ('11', 'assis')]
    cur, prev, t0 = 'debout', 'debout', -10.0
    for rid, pose in seq:
        if rid in m and t >= m[rid][0]:
            prev, cur, t0 = cur, pose, m[rid][0]
    k = ease(clamp01((t - t0) / 0.9))
    rayan_pose(c, 560, 560, 1.5, prev, cur, k)
    names = {'takbir': 'Allahou akbar', 'roukou': "roukou'", 'soujoud': 'soujoud', 'assis': 'assis'}
    if cur in names:
        label(c, names[cur], 640, 690, 44, PRAT, clamp01((t - t0) / 0.5))
    if '10' in m and m['10'][0] <= t < (m['11'][0] if '11' in m else d):   # au plus proche d'Allah
        glow(c, 740, 520, 200, color=0xFFF2C6, a=170 * clamp01((t - m['10'][0]) / 0.8))
    if '12' in m and t >= m['12'][0]:   # le salam : à droite, puis à gauche
        f = (t - m['12'][0]) / max(0.1, m['12'][1] - m['12'][0])
        side = 1 if f < 0.5 else -1
        a = 0.5 + 0.5 * math.sin(t * 6)
        for r in range(3):
            q = skia.Path()
            rr = 40 + r * 22
            q.addArc(skia.Rect(560 - rr, 340 - rr, 560 + rr, 340 + rr), -40 if side > 0 else 140, 80)
            c.drawPath(q, paint(PRAT, int(200 * a * (1 - r / 3)), stroke=5))
        label(c, "as-salamou 'alaykoum", 560, 250, 40, PRAT)


def plan_gestes(film):
    return [
        ('01_mosquee', mosque_rows, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_medine', lambda c, t, d, m: medina(c, t, mosque=True, door=0.0), ['02', '03', '04'], 0.6, 0.6, dict(top=True)),
        ('03_gestes', prayer, ['05', '06', '07', '08', '09', '10', '11', '12'], 0.6, 1.4, dict(top=True)),
        ('04_retenir', lambda c, t, d, m: refrain(c, t, 'Je me lève, je m\'incline, je me prosterne.', color=PRAT, bg=PRAT_BG,
                                                  arabic='اللَّهُ أَكْبَرُ'), ['13'], 0.6, 1.8, dict(no_caption=True)),
        ('05_question', lambda c, t, d, m: question_card(c, t, ['Comment s\'appelle le geste où', 'l\'on pose le front par terre ?'],
                                                         fig(RAYAN)), ['14'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Les prophètes et les messagers =======================

NAMES = ['Adam', 'Nouh', 'Ibrahim', 'Moussa', "'Issa"]


def counting(c, t, d, m):
    vgrad(c, 0xE4ECFA, 0xF6F9FE)
    c.drawRect(skia.Rect(0, 560, W, H), paint(0xD8C7A8))
    kid(c, 420, 700, 1.1, look=0.5, blink=blink_at(t, 0.3), bob=math.sin(t * 2), **LINA)
    for k, n in enumerate(NAMES[:3]):
        a = appear(t, m, '01', 1.2 + k * 0.8)
        label(c, n, 760 + k * 150, 300 - k * 30, 40, FOI, a)
    question_mark(c, 1160, 220, pop(t, m['01'][1] - 1.0) if '01' in m else 1)


def lantern(c, x, y, s, lit, color=0xFFD27A):
    c.save(); c.translate(x, y); c.scale(s, s)
    c.drawLine(0, -70, 0, -40, paint(0x5A4632, stroke=4))
    if lit > 0:
        glow(c, 0, 0, 90, color=color, a=180 * lit)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-26, -40, 26, 40), 10, 10), paint(mix(0x6B5A48, color, lit)))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-26, -40, 26, 40), 10, 10), paint(0x5A4632, stroke=4))
    c.restore()


def path_points(n):
    """Des lanternes le long d'un chemin qui monte vers l'horizon (de gauche à droite)."""
    return [(lerp(120, 1060, i / (n - 1)), lerp(620, 300, (i / (n - 1)) ** 0.8), lerp(1.2, 0.55, i / (n - 1))) for i in range(n)]


def lanterns(c, t, d, m, final=0.0, thread=0.0):
    vgrad(c, 0x2A3466, mix(0xF2B88A, 0xFFE3B0, final * 0.5), 0, 470)
    stars(c, t, n=40, ymax=260)
    hills(c, 470, 40, 0x3A3F6E, phase=0.2, n=3)
    c.drawRect(skia.Rect(0, 470, W, H), paint(0x3A3F6E))
    p = skia.Path()
    p.moveTo(40, H); p.cubicTo(300, 560, 800, 420, 1180, 300); p.lineTo(1200, 320); p.cubicTo(820, 460, 380, 620, 200, H); p.close()
    c.drawPath(p, paint(0x8A7A62))
    pts = path_points(11)
    if thread > 0:   # un même fil de lumière les relie
        q = skia.Path()
        q.moveTo(pts[0][0], pts[0][1] - 40)
        for x, y, s in pts[1:]:
            q.lineTo(x, y - 40 * s)
        q2 = skia.Path()
        meas = skia.PathMeasure(q, False)
        meas.getSegment(0, meas.getLength() * thread, q2, True)
        c.drawPath(q2, paint(0xFFE9A8, 220, stroke=5))
    for i, (x, y, s) in enumerate(pts[:-1]):
        lit = clamp01((t - 0.5 - i * 0.45) / 0.4) if final == 0 else 1.0
        lantern(c, x, y - 40 * s, s, lit)
        if i < len(NAMES) and '04' in m:
            label(c, NAMES[i], x, y + 50 * s, int(40 * s), 0xFFF2C6, appear(t, m, '04', 0.3 + i * 0.5) if final == 0 else 1)
    x, y, s = pts[-1]
    if final > 0:
        lantern(c, x, y - 60, 1.0, final, color=0xFFF0C0)
        glow(c, x, y - 60, 220, color=0xFFF0C0, a=150 * final)


def plan_prophetes(film):
    def last(c, t, d, m):
        lanterns(c, t, d, m, final=ease(clamp01((t - 0.3) / 1.2)))
        label(c, 'Muhammad ﷺ', 1060, 420, 40, 0xFFF2C6, appear(t, m, '06', 1.2))
    return [
        ('01_compter', counting, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_lanternes', lanterns, ['02', '03', '04', '05'], 0.6, 0.8, dict(top=True)),
        ('03_dernier', last, ['06'], 0.6, 1.6, dict(top=True)),
        ('04_freres', lambda c, t, d, m: (lanterns(c, t, d, m, final=1.0, thread=ease(clamp01(t / 3)))), ['07', '08'], 0.6,
         1.0, dict(top=True)),
        ('05_salam', lambda c, t, d, m: refrain(c, t, "'alayhi s-salam : que la paix soit sur lui", color=FOI, bg=FOI_BG,
                                                arabic='عَلَيْهِ السَّلَامُ'), ['09'], 0.6, 1.0, dict(no_caption=True)),
        ('06_retenir', lambda c, t, d, m: refrain(c, t, 'Des prophètes frères, un seul message : adorer Allah.', color=FOI,
                                                  bg=FOI_BG), ['10'], 0.6, 1.8, dict(no_caption=True)),
        ('07_question', lambda c, t, d, m: question_card(c, t, ['Qui est le dernier', 'des prophètes ?'], fig(LINA)),
         ['11'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Ibrahim et Ismaïl bâtissent la Kaaba =======================

def garage(c, t, d, m):
    vgrad(c, 0xEDE6DA, 0xDCD2C2)
    c.drawRect(skia.Rect(0, 560, W, H), paint(0x9A9488))
    c.drawRect(skia.Rect(820, 120, 1180, 560), paint(0xBFE3F5))
    glow(c, 1000, 300, 260, color=0xFFF2C6, a=150)
    for k, (x, y) in enumerate(((180, 560), (300, 560), (240, 470), (380, 560))):
        c.drawRect(skia.Rect(x - 55, y - 90, x + 55, y), paint(0xC9955F))
        c.drawLine(x - 55, y - 60, x + 55, y - 60, paint(0xA87C45, stroke=4))
    kid(c, 640, 700, 1.05, look=0.6, blink=blink_at(t, 0.4), bob=math.sin(t * 3), **ELIAS)
    c.drawRect(skia.Rect(600, 580, 680, 640), paint(0xC9955F))   # le carton qu'il porte


def valley(c, t, d, m):
    vgrad(c, 0xF6C79A, 0xFFE8C2, 0, 480)
    glow(c, 640, 360, 300, color=0xFFF0C0, a=160 * ease(t / d))
    for k, (x, h, col) in enumerate(((0, 300, 0x7A5A48), (300, 220, 0x8B6A55), (900, 260, 0x7A5A48), (1150, 320, 0x6B4E3E))):
        poly(c, [(x - 260, 480), (x, 480 - h), (x + 260, 480)], col)
    c.drawRect(skia.Rect(0, 480, W, H), paint(0xD9B98A))


def wall(c, t, d, m, rows_done=None, light=0.0):
    valley(c, d * 0.9, d, m)
    rows = 6
    n_total = rows * 5
    n = int(clamp01(t / (d * 0.85)) * n_total) if rows_done is None else rows_done
    for i in range(min(n + 1, n_total)):
        r, k = divmod(i, 5)
        x = 460 + k * 72 + (r % 2) * 20
        y = 610 - r * 46
        f = 1.0 if i < n else clamp01((t / (d * 0.85) * n_total) - n)
        if rows_done is not None:
            f = 1.0
        yy = lerp(y - 160, y, ease(f))
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(x - 34, yy - 22, x + 34, yy + 22), 5, 5),
                    paint(mix(0x9B8B78, 0x6F6458, (i % 3) * 0.3), int(255 * (0.4 + 0.6 * f))))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(320, 600, 400, 640), 6, 6), paint(0x8A7E70))   # la pierre pour monter
    if light > 0:
        glow(c, 640, 380, 320, color=0xFFF2C6, a=170 * light)
        motes(c, t, (360, 120, 920, 560), n=20, color=0xFFF4D0, seed=0.6)


def kaaba_today(c, t, d, m):
    mecca(c, t, pan=20 * ease(t / d), kaaba=True)


def plan_kaaba(film):
    return [
        ('01_garage', garage, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_vallee', valley, ['02'], 0.6, 0.8, dict(top=True)),
        ('03_pierres', wall, ['03', '04', '05'], 0.6, 0.8, dict(top=True)),
        ('04_accepte', lambda c, t, d, m: wall(c, t, d, m, rows_done=30, light=ease(clamp01((t - 1.0) / 2))),
         ['06', '07', '08', '09'], 0.6, 1.6, dict(top=True)),
        ('05_kaaba', kaaba_today, ['10', '11'], 0.6, 1.0, dict(top=True)),
        ('06_retenir', lambda c, t, d, m: refrain(c, t, 'Je fais de mon mieux, et je demande à Allah d\'accepter.',
                                                  color=VIOLET, bg=(LAV, 0xF8F4FF), arabic='رَبَّنَا تَقَبَّلْ مِنَّا'),
         ['12'], 0.6, 1.8, dict(no_caption=True)),
        ('07_question', lambda c, t, d, m: question_card(c, t, ['Tu as fini d\'aider Papa.', 'Que peux-tu demander à Allah,', 'comme Ibrahim et Ismaïl ?'],
                                                         fig(ELIAS)), ['13'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Être juste =======================

CANDY = (0xE8705F, 0x5B9BD5, 0xF2C14E, 0x3FA36B, 0x8E6CC9, 0xE0893A)


def candy(c, x, y, col):
    c.drawOval(skia.Rect(x - 24, y - 16, x + 24, y + 16), paint(col))
    poly(c, [(x - 22, y), (x - 40, y - 14), (x - 40, y + 14)], col)
    poly(c, [(x + 22, y), (x + 40, y - 14), (x + 40, y + 14)], col)


def table_candies(c, t, d, m, split=0.0, kid_on=True):
    vgrad(c, 0xFFF1D6, 0xFFF9EC)
    c.drawRect(skia.Rect(0, 560, W, H), paint(0xE8C9A0))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(380, 470, 1200, 520), 14, 14), paint(0x8B6B47))
    for i in range(6):
        x0, y0 = 600 + (i % 3) * 90, 420 + (i // 3) * 30
        side = -1 if i < 3 else 1
        x1, y1 = 790 + side * 170 + (i % 3) * 40 - 40, 440 - (i % 3) * 12
        candy(c, lerp(x0, x1, ease(split)), lerp(y0, y1, ease(split)), CANDY[i])
    if kid_on:
        kid(c, 220, 700, 1.05, look=0.6, blink=blink_at(t, 0.3), bob=math.sin(t * 2), **SAMI)
    if split > 0.95:
        label(c, '3', 620, 360, 60, BON); label(c, '3', 960, 360, 60, BON)


def gift_door(c, t, d, m, rise_rid=None):
    medina(c, t, door=0.0)
    k = ease(clamp01((t - m[rise_rid][0]) / 2.0)) if rise_rid and rise_rid in m else 0.0
    secret_box(c, 640, 640 - 260 * k, 0.8, a=1 - k)


def plan_juste(film):
    return [
        ('01_bonbons', lambda c, t, d, m: table_candies(c, t, d, m), ['01'], 0.8, 0.8, dict(top=True)),
        ('02_maison', lambda c, t, d, m: gift_door(c, t, d, m), ['02', '03'], 0.6, 0.6, dict(top=True)),
        ('03_cour', lambda c, t, d, m: medina(c, t, mosque=True, door=0.0), ['04', '05', '06'], 0.6, 0.6, dict(top=True)),
        ('04_avis', lambda c, t, d, m: (gift_door(c, t, d, m, rise_rid='10'),
                                       question_mark(c, 640, 360, pop(t, m['08'][0] + 0.2) if '08' in m else 0)),
         ['07', '08', '09', '10'], 0.6, 1.6, dict(top=True)),
        ('05_partage', lambda c, t, d, m: table_candies(c, t, d, m, split=clamp01((t - 0.8) / 1.6), kid_on=False),
         ['11', '12'], 0.6, 1.0, dict(top=True)),
        ('06_retenir', lambda c, t, d, m: refrain(c, t, 'Je suis juste avec chacun.', color=BON, bg=BON_BG),
         ['13'], 0.6, 1.8, dict(no_caption=True)),
        ('07_question', lambda c, t, d, m: question_card(c, t, ['Sami a six bonbons et deux sœurs.', 'Que fait-il',
                                                                 'pour être juste ?'], fig(SAMI)),
         ['14'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


PLANS = {'pratique-gestes-priere': plan_gestes, 'croire-prophetes-messagers': plan_prophetes,
         'coran-ibrahim-kaaba': plan_kaaba, 'bon-caractere-etre-juste': plan_juste}
DESERT = ('medine', 'vallee', 'pierres', 'accepte', 'kaaba', 'maison', 'cour', 'avis')

if __name__ == '__main__':
    video = sys.argv[1]
    film = Film(video)
    scenes = film.build(PLANS[video](film))
    if sys.argv[2] == 'frames':
        from kit import save_png
        os.makedirs('/tmp/vid/frames', exist_ok=True)
        for s in scenes:
            save_png(s, s.duration * 0.85, f'/tmp/vid/frames/{video}_{s.name}_0.85.png')
        print(round(sum(s.duration for s in scenes), 1), 's')
    else:
        amb, t = [], 0
        for s in scenes:
            if any(k in s.name for k in DESERT):
                amb.append((t, t + s.duration))
            t += s.duration
        film.render(f'/tmp/vid/out_{video}', f'/tmp/vid/{video}.mp4', ambiance=amb)
