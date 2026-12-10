"""Le niveau 6 (Le grand arbre), série 2 — d'après docs/storyboards/<id>.md :
« Mi'raj : le cadeau des prières », « Ayat al-Kursi », « Sourate ach-Charh »,
« Salih et le partage de l'eau ».
Usage : python3 v_grand_arbre_3.py <id de la leçon> [frames|render]

Règle absolue : ni prophète, ni ange, ni compagnon, ni personne n'est montré, pas même une main,
un doigt ou une silhouette ; ni Bouraq, ni Dôme du Rocher, ni Lotus. Les portes du ciel s'ouvrent
vides : seuls les noms s'écrivent. La famille et l'enfant ne sont pas dessinés : on les reconnaît
à leurs objets. Pour Salih : la chamelle seulement de loin, paisible ; jamais la fin du peuple."""
import json
import math
import os
import sys

import skia

from decors import living_room, question_card, refrain
from film import Film, DEPOT
from kit import (W, H, INK, TF_TITLE, birds, clamp01, draw_arabic, draw_text, ease, hills, lerp, measure,
                 mix, paint, palm, poly, vgrad, wrap)
from v_croire_allah_unique import stars
from v_famille import fauteuil_papi
from v_fleurs_1 import rrect
from v_fleurs_3 import ap
from v_jeune_arbre_1 import glow, label
from v_pousse_1 import camel
from v_rattrapage import headline, tag, keys_papa
from v_grand_arbre_1 import night_mecca, crescent, verse_times, star5, NUIT, OR

FOI, FOI_BG = 0x8A6100, (0xFFF4D1, 0xFFFBEA)
CORAN, CORAN_BG = 0x5B3A9E, (0xEFE6FF, 0xF8F4FF)
SIRA, SIRA_BG = 0x1F4E8C, (0xE1EEFF, 0xF4F8FF)
CREME = 0xFFF4D2
LAVANDE = (0xEFE6FF, 0xF8F4FF)


def R(txt, color, bg, arabic=None):
    return lambda c, t, d, m: refrain(c, t, txt, color=color, bg=bg, arabic=arabic)


def Qc(lines, figure=None):
    return lambda c, t, d, m: question_card(c, t, lines, figure)


def fade(t, t0, d=0.6):
    return ease(clamp01((t - t0) / d))


def arrow(c, x0, y, x1, color=INK, a=255, w=6):
    """Une flèche dessinée (pas de caractère de police)."""
    c.drawLine(x0, y, x1 - 8, y, paint(color, a, stroke=w))
    s = 1 if x1 > x0 else -1
    poly(c, [(x1, y), (x1 - s * 20, y - 13), (x1 - s * 20, y + 13)], color, a)


def lamp(c, x, y, s=1.0, lit=1.0, a=255, gold=False):
    """Une petite lampe à huile en terre cuite, flamme jaune."""
    c.save(); c.translate(x, y); c.scale(s, s)
    body = 0xE2B23A if gold else 0xE9C9A0
    p = skia.Path(); p.addOval(skia.Rect(-26, -10, 26, 14))
    c.drawPath(p, paint(body, a))
    poly(c, [(20, -2), (40, -8), (38, 2)], body, a)
    c.drawRect(skia.Rect(-10, 12, 10, 18), paint(mix(body, 0x000000, 0.2), a))
    if lit > 0:
        glow(c, 38, -20, 34, color=0xFFD27A, a=150 * lit * a / 255)
        fl = skia.Path(); fl.moveTo(38, -8); fl.cubicTo(30, -18, 36, -30, 38, -36); fl.cubicTo(42, -28, 46, -18, 38, -8)
        c.drawPath(fl, paint(0xFFD27A, int(a * lit)))
    c.restore()


# ======================= Mi'raj =======================
NOMS = [('Adam', 'آدَم'), ('Yahya et Issa', 'يَحْيَى وَعِيسَى'), ('Youssouf', 'يُوسُف'), ('Idris', 'إِدْرِيس'),
        ('Haroun', 'هَارُون'), ('Moussa', 'مُوسَى'), ('Ibrahim', 'إِبْرَاهِيم')]


def night_sky(c, t, top=0x0E1638, bottom=0x16204A, seed=11, n=90):
    vgrad(c, top, bottom)
    stars(c, t, n=n, seed=seed, ymax=H)


def gate(c, x, y, w, h, opened=0.0, glow_a=1.0, num=None, a=255, gilded=False):
    """Une porte de lumière dans le ciel : un arc, deux battants qui pivotent, la lumière crème."""
    if a <= 0:
        return
    glow(c, x, y - h / 2, w * 1.1, color=0xFFE9B0, a=90 * glow_a * a / 255)
    arch = skia.Path()
    arch.moveTo(x - w / 2, y); arch.lineTo(x - w / 2, y - h + w / 2)
    arch.arcTo(skia.Rect(x - w / 2, y - h, x + w / 2, y - h + w), 180, 180, False)
    arch.lineTo(x + w / 2, y); arch.close()
    c.drawPath(arch, paint(mix(0x2A3A78, 0xFFF4D2, opened), a))
    o = ease(opened)
    for sx in (-1, 1):   # les battants, qui se replient vers l'extérieur
        bw = w / 2 * (1 - 0.85 * o)
        x0 = x if sx < 0 else x
        r = skia.Rect(x0 - bw, y - h + w / 2, x0, y) if sx < 0 else skia.Rect(x0, y - h + w / 2, x0 + bw, y)
        if sx < 0:
            r = skia.Rect(x - w / 2, y - h + w / 2, x - w / 2 + bw, y)
        else:
            r = skia.Rect(x + w / 2 - bw, y - h + w / 2, x + w / 2, y)
        c.drawRect(r, paint(0x4A5A9A, int(a * (1 - 0.3 * o))))
        c.drawRect(r, paint(0xC9A24A, a, stroke=3))
    c.drawPath(arch, paint(OR if gilded else 0xC9A24A, a, stroke=6 if gilded else 4))
    if num is not None:
        c.drawCircle(x, y + 26, 18, paint(0xC9A24A, a))
        label(c, str(num), x, y + 35, 24, 0x0E1638, a=a / 255)


def salon_cubes(c, t, d, m):
    k = fade(t, d * 0.55, 1.2)
    if k < 1:
        living_room(c, t, light=0.9)
        for i, (col, dx, dy) in enumerate(((0xD9534F, 0, 0), (0xF2C14E, 52, 0), (0x4C7BD0, 26, -50))):
            rrect(c, 380 + dx, 560 + dy, 430 + dx, 610 + dy, 6, col)
        c.save(); c.translate(420, 500); c.rotate(14); rrect(c, -25, -25, 25, 25, 6, 0xF2C14E); c.restore()
        rrect(c, 520, 580, 600, 610, 10, 0xD9534F)
        c.drawCircle(540, 614, 10, paint(0x333333)); c.drawCircle(582, 614, 10, paint(0x333333))
        rrect(c, 880, 560, 1120, 600, 6, 0x3F8A5A)
        keys_papa(c, 180, 300, 1.0)
    if k > 0:
        c.saveLayer(None, paint(0xFFFFFF, int(255 * k)))
        vgrad(c, 0x2A3466, 0x3E4A7A, 0, 480)
        c.drawRect(skia.Rect(0, 480, W, H), paint(0x6A5A4A))
        rrect(c, 120, 100, 340, 320, 10, 0x1E2850)
        stars(c, t, n=12, seed=9, ymax=200)
        fauteuil_papi(c, t, x=820, y=640)
        c.restore()


def monter(c, t, d, m):
    z = ease(clamp01((t - (m['03'][0] if '03' in m else 2)) / 4.0))
    c.save(); c.translate(0, 520 * z)
    night_mecca(c, t)
    c.restore()
    if z > 0:
        c.saveLayer(None, paint(0xFFFFFF, int(255 * z)))
        night_sky(c, t)
        for k in range(7):
            c.drawCircle(640, 300 - k * 34, 6, paint(OR))
        c.restore()


def premiere_porte(c, t, d, m):
    night_sky(c, t)
    knock = ap(t, m, '05')
    shake = 3 * math.sin(t * 40) * (1 if 0 < knock < 0.6 else 0)
    gate(c, 640 + shake, 600, 260, 420, opened=0.0, num=1)
    a6, a7 = ap(t, m, '06'), ap(t, m, '07')
    if a6 > 0:
        label(c, 'Qui est avec toi ?', 290, 360, 44, CREME, a=a6)
    if a7 > 0:
        label(c, 'Muhammad ﷺ', 1000, 360, 48, OR, a=a7)


def porte_adam(c, t, d, m):
    night_sky(c, t)
    o = clamp01((t - (m['08'][0] if '08' in m else 0.5)) / 3.0)
    gate(c, 640, 600, 260, 420, opened=o, num=1)
    a = ap(t, m, '09')
    if a > 0:
        label(c, 'Adam', 950, 400, 56, CREME, a=a)
        draw_arabic(c, 'آدَم', 950, 480, 62, OR, int(255 * a))


def bande(c, text, a, y=650, color=0x1F4E8C):
    if a <= 0:
        return
    lines = wrap(text, 34, 1020, TF_TITLE)
    h = len(lines) * 44 + 24
    rrect(c, 110, y - h, 1170, y, 26, color, a=int(240 * a))
    for k, ln in enumerate(lines):
        draw_text(c, ln, (W - measure(ln, 34, TF_TITLE)) / 2, y - h + 46 + k * 44, 34, CREME, tf=TF_TITLE,
                  a=int(255 * a))


def sept_portes(c, t, d, m, lamps=0.0, moussa=0.0):
    night_sky(c, t)
    # la colonne de portes, de bas en haut, de plus en plus petites ; à gauche et à droite en zigzag
    pos = []
    for k in range(7):
        s = 1 - k * 0.09
        x = 640 + (-200 if k % 2 else 200) * (1 if k else 0)
        y = 700 - k * 80
        pos.append((x, y, s))
    for k in range(6):   # le chemin d'étoiles qui relie les portes
        (x0, y0, _), (x1, y1, _) = pos[k], pos[k + 1]
        for j in range(8):
            f = j / 8
            c.drawCircle(lerp(x0, x1, f), lerp(y0 - 40, y1 - 20, f), 3, paint(OR, 200))
    t10 = m['10'][0] if '10' in m else 0
    t12 = m['12'][0] if '12' in m else d
    for k, (x, y, s) in enumerate(pos):
        if k == 0:
            o = 1.0
        elif k < 6:
            o = clamp01((t - t10 - 0.6 - (k - 1) * 1.9) / 1.2)
        else:
            o = clamp01((t - t12 - 0.6) / 2.5)
        bright = 1.0 + (0.6 * ap(t, m, '11') if 0 < k < 6 else 0) + (moussa if k == 5 else 0)
        gate(c, x, y, 92 * s, 120 * s, opened=o, glow_a=min(1.6, bright) * (0.5 + 0.5 * o), num=None,
             gilded=(k == 6 and o >= 1))
        if o > 0.4:
            fr, ar = NOMS[k]
            lx = x + (-190 if x < 640 else 190) if k else x + 200
            label(c, fr, lx, y - 52 * s, 30, CREME, a=clamp01((o - 0.4) / 0.4))
            draw_arabic(c, ar, lx, y - 14 * s, 30, OR, int(255 * clamp01((o - 0.4) / 0.4)))
            if k == 3:
                label(c, '4e ciel', lx, y + 48, 22, CREME, a=0.8 * clamp01((o - 0.4) / 0.4))
    if lamps > 0:
        for i in range(50):
            lamp(c, 380 + (i % 10) * 22, 150 + (i // 10) * 18, 0.32, a=int(255 * lamps))
    # Sous le sous-titre : la porte d'Ibrahim n'apparaît qu'après ce refrain.
    bande(c, 'Bienvenue au frère vertueux et au prophète vertueux !', ap(t, m, '11') * (1 - ap(t, m, '12')), y=215)


def cinquante(c, t, d, m):
    vgrad(c, 0x16204A, mix(0x16204A, 0xFFF1C2, 0.85))
    k = fade(t, 0.3, 1.0)
    n50 = 1 - fade(t, 2.2, 0.6)
    if n50 > 0:
        label(c, '50', 640, 420, 220 * (0.7 + 0.3 * k), 0xC9A24A, a=k * n50)
    on = clamp01((t - 2.6) / 4.0)
    for i in range(50):
        row, col = i // 10, 9 - (i % 10)
        a = clamp01((on * 50 - i) / 1.0) if on > 0 else 0
        if a > 0:
            lamp(c, 250 + col * 86, 230 + row * 86, 0.9, lit=a, a=int(255 * a))
    label(c, 'chaque jour', 640, 690, 40, 0x6A4A10, a=on)


def redescente(c, t, d, m):
    sept_portes(c, t, 999, {'10': (-50, 0), '12': (-50, 0)}, lamps=1.0, moussa=0.6 * ap(t, m, '14'))
    bande(c, '', 0)


def rassembler(c, t, d, m):
    vgrad(c, 0x1A2452, 0x3A3A6A)
    stars(c, t, n=40, seed=3, ymax=H)
    s16 = m['16'][0] if '16' in m else 0.5
    g = clamp01((t - s16 - 0.5) / 5.0)   # trois mouvements lents
    step = ease(g)
    for i in range(50):
        row, col = i // 10, i % 10
        x0, y0 = 250 + col * 86, 160 + row * 70
        tx, ty = 290 + row * 175, 380      # chaque rangée de dix rejoint une grande lampe
        x, y = lerp(x0, tx, step), lerp(y0, ty, step)
        if step < 0.98:
            lamp(c, x, y, 0.8, lit=1.0, a=int(255 * (1 - step * 0.9)))
    if step > 0.6:
        a = clamp01((step - 0.6) / 0.4)
        for k in range(5):
            lamp(c, 290 + k * 175, 380, 2.2, lit=1.0, a=int(255 * a), gold=True)
            for j in range(10):     # ses dix petites flammes, en transparence
                c.drawCircle(290 + k * 175 - 26 + (j % 5) * 13, 378 + (j // 5) * 10, 3, paint(0xFFF4D2, int(120 * a)))
    a17 = ap(t, m, '17')
    if a17 > 0:
        label(c, '5', 560, 600, 90, OR, a=a17)
        label(c, '= 50', 720, 600, 90, OR, a=ap(t, m, '17', delay=1.2))


def tapis_nuit(c, t, d, m):
    living_room(c, t, light=0.2)
    rrect(c, 820, 270, 1140, 530, 10, 0x16204A)
    c.save(); c.clipRect(skia.Rect(820, 270, 1140, 530))
    stars(c, t, n=30, seed=5, ymax=530)
    for k in range(5):
        lamp(c, 860 + k * 60, 440, 0.7, gold=True, a=170)
    c.restore()
    c.drawRect(skia.Rect(820, 270, 1140, 530), paint(0x8D6440, stroke=12))
    rrect(c, 780, 560, 1100, 640, 8, 0x3F8A5A)
    rrect(c, 796, 572, 1084, 628, 6, 0xE2B23A, stroke=3)


def fig_miraj(c, t):
    for k in range(7):
        gate(c, 640 + (k % 2) * 60 - 30, 700 - k * 44, 40, 52, opened=1.0, glow_a=0.6)
    for k in range(5):
        lamp(c, 470 + k * 85, 330, 0.9, gold=True)


def plan_miraj(film):
    return [
        ('01_salon', salon_cubes, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_monter', monter, ['02', '03'], 0.6, 2.0, dict(top=True)),
        ('03_porte', premiere_porte, ['04', '05', '06', '07'], 0.4, 0.8, dict(top=True)),
        ('04_adam', porte_adam, ['08', '09'], 0.4, 1.0, dict(top=True)),
        ('05_sept_portes', sept_portes, ['10', '11', '12'], 0.4, 3.0, dict(top=True)),
        ('06_cinquante', cinquante, ['13'], 0.4, 2.4, dict(top=True)),
        ('07_redescente', redescente, ['14', '15'], 0.4, 2.4, dict(top=True)),
        ('08_cinq', rassembler, ['16', '17'], 0.4, 1.4, dict(top=True)),
        ('09_retenir', lambda c, t, d, m: (tapis_nuit(c, t, d, m),
                                           headline(c, 'La prière, un cadeau reçu au-dessus du ciel.', SIRA,
                                                    a=fade(t, 0.4))), ['18'], 0.6, 1.8, dict(no_caption=True)),
        ('10_question', Qc(['Pourquoi dit-on que les cinq prières', 'sont un cadeau ?'], fig_miraj), ['19'], 0.5,
         2.2, dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Ayat al-Kursi =======================
KURSI = json.load(open(f'{DEPOT}/assets/quran/cites/versets.json'))['references'][
    'Sourate al-Baqara (2), verset 255']['versets'][0]


def kursi_lines():
    """Le verset coupé aux signes de pause, en cinq lignes environ (texte jamais modifié)."""
    parts, cur = [], ''
    for ch in KURSI:
        cur += ch
        if ch in 'ۚۖۗ':
            parts.append(cur.strip()); cur = ''
    if cur.strip():
        parts.append(cur.strip())
    lines, ln = [], ''
    for p in parts:
        if ln and len(ln) + len(p) > 70:
            lines.append(ln); ln = p
        else:
            ln = (ln + ' ' + p).strip()
    lines.append(ln)
    return lines


def chambre(c, t, light=1.0, veil=1.0):
    vgrad(c, mix(0x1B2240, 0xF3E6CF, light), mix(0x232B4E, 0xEADBC0, light), 0, 560)
    c.drawRect(skia.Rect(0, 560, W, H), paint(mix(0x2A2A40, 0xC9AE88, light)))
    rrect(c, 760, 110, 1060, 380, 10, 0x1B2240)        # la fenêtre ouverte sur les étoiles
    c.save(); c.clipRect(skia.Rect(760, 110, 1060, 380)); stars(c, t, n=24, seed=8, ymax=380); c.restore()
    c.drawRect(skia.Rect(760, 110, 1060, 380), paint(0xFFFFFF, stroke=10))
    rrect(c, 1060, 100, 1110, 400 + 6 * math.sin(t), 8, 0xA8C3E6)     # le rideau
    rrect(c, 120, 460, 640, 660, 20, 0x5C7FB8)          # le lit et sa couette à étoiles
    for k in range(6):
        star5(c, 170 + k * 80, 520 + (k % 2) * 60, 14, 0xF5C542)
    rrect(c, 120, 420, 300, 480, 20, 0xFFFFFF)
    c.drawCircle(560, 440, 30, paint(0xB8B8C0)); c.drawCircle(545, 405, 10, paint(0xB8B8C0)); c.drawCircle(575, 405, 10, paint(0xB8B8C0))
    rrect(c, 680, 520, 780, 660, 6, 0x9C7A52)           # la table de nuit et la veilleuse
    glow(c, 730, 490, 120 * veil, color=0xFFE6A0, a=200 * veil)
    crescent(c, 730, 490, 26, color=mix(0xB8A878, 0xFFE6A0, veil), sky=mix(0x2A2A40, 0x9C7A52, 0.4))
    rrect(c, 380, 140, 520, 420, 8, mix(0x3A3448, 0x8D6440, light))    # la porte, le tablier de Maman
    rrect(c, 470, 190, 520, 290, 10, 0xE8705F)
    rrect(c, 560, 260, 590, 300, 4, 0xFFFFFF)            # l'interrupteur


def chambre_soir(c, t, d, m):
    off = fade(t, 2.0, 0.4)
    chambre(c, t, light=1 - 0.8 * off)


def maison(c, t, lit=(1, 1, 1, 1), veil=1.0, dawn=0.0):
    vgrad(c, mix(0x1B2240, 0xF5C7B8, dawn), mix(0x2C3A6E, 0xFFE08A, dawn), 0, 560)
    if dawn < 1:
        stars(c, t, n=70, a=1 - dawn, seed=2, ymax=430)
    c.drawRect(skia.Rect(0, 560, W, H), paint(mix(0x1E2A3A, 0x6FA84B, dawn)))
    rrect(c, 400, 280, 880, 600, 6, mix(0x3A4058, 0xE6D3B0, dawn))
    poly(c, [(370, 290), (640, 130), (910, 290)], mix(0x5A3A40, 0xB55A44, dawn))
    wins = [(450, 470), (730, 470), (450, 330), (730, 330)]
    for (x, y), on in zip(wins, lit):
        col = mix(mix(0x22283A, 0x8AAFD0, dawn), 0xFFD27A, on)
        rrect(c, x, y, x + 100, y + 80, 6, col)
    rrect(c, 590, 330, 690, 410, 6, mix(mix(0x22283A, 0x8AAFD0, dawn), 0xFFE6A0, 0.5 * veil))  # la veilleuse
    rrect(c, 600, 500, 680, 600, 6, mix(0x4A3A30, 0x8D6440, dawn))
    palm(c, 1050, 620, 220, t, seed=3, trunk=mix(0x2A2A30, 0x9B7650, dawn), leaf=mix(0x23343A, 0x5E9B57, dawn))


def fenetres(c, t, d, m):
    s2 = m['02'][0] if '02' in m else 0
    offs = [clamp01((t - s2 - k * 1.5) / 0.6) for k in range(4)]
    maison(c, t, lit=[1 - o for o in offs])


def ciel_immense(c, t, d, m):
    z = ease(clamp01(t / 4.0))
    vgrad(c, 0x1B2240, 0x2C3A6E)
    stars(c, t, n=160, seed=13, ymax=H)
    c.save(); c.translate(640, 640 + 200 * z); c.scale(1 - 0.75 * z, 1 - 0.75 * z); c.translate(-640, -640)
    maison(c, t, lit=(0, 0, 0, 0)) if z < 0.02 else None
    c.restore()
    s = 1 - 0.7 * z
    poly(c, [(640 - 140 * s, 720), (640, 720 - 90 * s), (640 + 140 * s, 720)], 0x5A3A40)


def kursi_verset(film):
    lines = kursi_lines()

    def draw(c, t, d, m):
        maison(c, t, lit=(0, 0, 0, 0))
        vt = verse_times(film, '07', m)
        a = fade(t, (vt[0][0] - 1.0) if vt else 1.0, 0.8)
        if a <= 0:
            return
        rrect(c, 70, 140, 1210, 708, 18, 0xFFFDF5, a=int(250 * a))
        rrect(c, 88, 158, 1192, 690, 14, 0xC9A24A, a=int(255 * a), stroke=5)
        draw_arabic(c, 'آيَةُ الْكُرْسِيِّ', 640, 208, 38, 0x8A6100, int(255 * a))
        label(c, 'Ayat al-Kursi · sourate al-Baqara (2), verset 255', 640, 246, 24, 0x8A6100, a=a)
        if vt:
            v0, v1 = vt[0]
            f = clamp01((t - v0) / max(1, v1 - v0))
        else:
            f = a
        for k, ln in enumerate(lines):
            la = clamp01(f * len(lines) - k + 0.3)
            if la > 0:
                draw_arabic(c, ln, 640, 312 + k * 50, 30, 0x1D2B24, int(255 * la * a))
    return draw


def mots_nuit(c, t, d, m):
    s = clamp01((t - (m['10'][0] if '10' in m else 3) - 1.5) / 2.0)
    vgrad(c, 0x1B2240, 0x2C3A6E)
    stars(c, t, n=60, seed=21, ymax=H)
    a8, a9, a10, a11 = (ap(t, m, k) for k in ('08', '09', '10', '11'))
    draw_arabic(c, 'ٱللَّهُ لَآ إِلَٰهَ إِلَّا هُوَ', 640, 210, 56, OR, int(255 * a8))
    if a9 > 0:
        draw_arabic(c, 'ٱلۡحَيُّ', 400, 300, 56, OR, int(255 * a9))
        label(c, 'al-Hayy · le Vivant', 400, 350, 28, CREME, a=a9)
    if a10 > 0:
        draw_arabic(c, 'ٱلۡقَيُّومُ', 880, 300, 56, OR, int(255 * a10))
        label(c, 'al-Qayyum', 880, 350, 28, CREME, a=a10)
    if s > 0:   # un paysage de nuit paisible : nid, étang, chat, fleurs fermées
        c.saveLayer(None, paint(0xFFFFFF, int(255 * s)))
        c.drawRect(skia.Rect(0, 560, W, H), paint(0x1E2A3A))
        c.drawLine(220, 560, 220, 380, paint(0x3A2E2A, stroke=16))
        c.drawCircle(220, 360, 80, paint(0x23343A))
        rrect(c, 180, 380, 260, 410, 12, 0x6B5A44)
        for bx in (205, 235):
            c.drawCircle(bx, 374, 14, paint(0xC9A27A)); c.drawCircle(bx + 6, 368, 7, paint(0xB08A62))
        c.drawOval(skia.Rect(480, 600, 820, 680), paint(0x2C3A6E))
        for k in range(3):
            c.drawCircle(560 + k * 90, 640, 14, paint(0x6FA84B))
        rrect(c, 920, 540, 1180, 580, 4, 0x5A5A6A)
        c.drawOval(skia.Rect(1000, 500, 1080, 548), paint(0x3A3A48)); c.drawCircle(1076, 516, 18, paint(0x3A3A48))
        c.restore()
    if a11 > 0:
        draw_arabic(c, 'لَا تَأۡخُذُهُۥ سِنَةٞ وَلَا نَوۡمٞ', 640, 470, 44, CREME, int(255 * a11))


def terre(c, t, d, m):
    vgrad(c, 0x0E1430, 0x141A3A)
    stars(c, t, n=140, seed=17, ymax=H)
    c.drawCircle(220, 160, 28, paint(0xE08A4A))
    c.drawCircle(1060, 200, 22, paint(0xD9C7A0)); c.drawOval(skia.Rect(1020, 192, 1100, 208), paint(0xEADBB8, stroke=3))
    glow(c, 900, 520, 200, color=0x8A6CC2, a=40)
    rot = t * 0.15
    c.drawCircle(640, 300, 120, paint(0x3E7CC9))
    for k in range(3):
        ang = rot + k * 2.1
        c.drawCircle(640 + 70 * math.cos(ang), 280 + 40 * math.sin(ang * 1.3), 40, paint(0x5E9B4E))
    c.drawCircle(640, 300, 120, paint(0x0E1430, stroke=2))
    a13 = ap(t, m, '13')
    for k in range(14):
        x = 70 + k * 88
        if a13 * 14 > k:
            if k % 2:
                crescent(c, x, 520, 18, color=CREME, sky=0x141A3A)
            else:
                c.drawCircle(x, 520, 18, paint(0xFFD27A))
    if ap(t, m, '14') > 0:
        draw_arabic(c, 'وَلَا يَـُٔودُهُۥ حِفۡظُهُمَا', 640, 650, 44, OR, int(255 * ap(t, m, '14')))


def reserve(c, t, d, m):
    vgrad(c, 0x1B2240, 0x2C3A6E, 0, 470)
    stars(c, t, n=50, seed=7, ymax=300)
    crescent(c, 1080, 110, 36, sky=0x1B2240)
    c.drawRect(skia.Rect(0, 470, W, H), paint(0x6A5A4A))
    rrect(c, 160, 170, 1120, 600, 6, 0xC9A27A)
    rrect(c, 420, 280, 860, 600, 4, 0x4A3A2E)           # la porte grande ouverte sur la cour
    rrect(c, 440, 300, 840, 600, 4, 0x2E2A3A)
    for k in range(4):                                  # paniers de dattes
        x = 470 + k * 90
        rrect(c, x, 520, x + 74, 590, 10, 0xB08A55)
        for j in range(5):
            c.drawOval(skia.Rect(x + 6 + j * 13, 506, x + 20 + j * 13, 528), paint(0x7A4A2A))
    palm(c, 760, 600, 220, t, seed=5, trunk=0x6B5A44, leaf=0x3E5A44)
    rrect(c, 220, 300, 300, 380, 30, 0x8A6A4A)          # la niche et sa lampe
    lamp(c, 252, 360, 0.7)
    tag(c, 'Sahih al-Bukhari 2311', 640, 670, 30, a=fade(t, 0.8))


def nuit_matin(c, t, d, m):
    s17 = m['17'][0] if '17' in m else 0.5
    s18 = m['18'][0] if '18' in m else d
    if t < s18 - 0.3:
        dawn = clamp01((t - s17) / 6.0)
        maison(c, t, lit=(0, 0, 0, 0), veil=1 - dawn, dawn=dawn)
        if dawn > 0.6:
            birds(c, t, n=1, y=200, speed=30, color=0x3A3A3A, seed=4)
    else:
        chambre(c, t, light=0.1, veil=1 - 0.7 * fade(t, s18, 3.0))


def kursi_retenir(c, t, d, m):
    chambre(c, t, light=0.05, veil=0.4)
    headline(c, 'Allah ne dort jamais, Il garde tout.', FOI, a=fade(t, 0.4))


def fig_kursi(c, t):
    c.save(); c.translate(380, 300); c.scale(0.4, 0.4)
    maison(c, t, lit=(0, 0, 0, 0))
    c.restore()


def plan_kursi(film):
    return [
        ('01_chambre', chambre_soir, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_fenetres', fenetres, ['02', '03'], 0.4, 2.4, dict(top=True)),
        ('03_ciel', ciel_immense, ['04', '05'], 0.4, 2.4, dict(top=True)),
        ('04_verset', kursi_verset(film), ['06', '07'], 0.4, 1.0, dict(top=True)),
        ('05_mots', mots_nuit, ['08', '09', '10', '11'], 0.4, 1.0, dict(top=True)),
        ('06_terre', terre, ['12', '13', '14'], 0.4, 1.0, dict(top=True)),
        ('07_reserve', reserve, ['15', '16'], 0.4, 0.8, dict(top=True)),
        ('08_nuit_matin', nuit_matin, ['17', '18'], 0.4, 2.0, dict(top=True)),
        ('09_retenir', kursi_retenir, ['19'], 0.6, 1.8, dict(no_caption=True)),
        ('10_question', Qc(['Pourquoi peux-tu', 't\'endormir tranquille ?'], fig_kursi), ['20'], 0.5, 2.2,
         dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Sourate ach-Charh =======================
CHARH = json.load(open(f'{DEPOT}/assets/quran/94.json'))['verses']


def velo(c, x, y, s=1.0, couche=False, a=255):
    c.save(); c.translate(x, y)
    if couche:
        c.rotate(-80)
    c.scale(s, s)
    for wx in (-70, 70):
        c.drawCircle(wx, 0, 44, paint(0x2C2C34, a, stroke=9))
        c.drawCircle(wx, 0, 6, paint(0x888888, a))
    poly(c, [(-70, 0), (-10, -70), (50, -70), (0, 0)], 0xD9534F, a)
    c.drawLine(-70, 0, -10, -70, paint(0xD9534F, a, stroke=9))
    c.drawLine(0, 0, 50, -70, paint(0xD9534F, a, stroke=9))
    c.drawLine(50, -70, 70, 0, paint(0xD9534F, a, stroke=9))
    c.drawLine(-10, -70, -20, -96, paint(0x555555, a, stroke=7)); rrect(c, -44, -104, -4, -92, 5, 0x333333, a=a)
    c.drawLine(50, -70, 56, -100, paint(0x555555, a, stroke=7)); c.drawLine(42, -100, 74, -100, paint(0x333333, a, stroke=7))
    c.restore()


def parc(c, t, sun=1.0):
    vgrad(c, 0xBFE3F5, 0xF4FBFF, 0, 430)
    clouds_y = 120
    for cx in (220, 900):
        c.drawCircle(cx, clouds_y, 40, paint(0xFFFFFF)); c.drawCircle(cx + 40, clouds_y - 10, 50, paint(0xFFFFFF))
    c.drawRect(skia.Rect(0, 430, W, H), paint(0x7DBB5A))
    poly(c, [(0, 600), (W, 560), (W, 640), (0, 690)], 0xE3D3B0)
    c.drawLine(1000, 600, 1000, 300, paint(0x8D6440, stroke=30))
    c.drawCircle(1000, 260, 110, paint(0x5E9B57))


def velo_tombe(c, t, d, m):
    parc(c, t)
    k = fade(t, d * 0.6, 0.5)
    if k < 1:
        velo(c, 560, 600, 1.0, couche=True, a=int(255 * (1 - k)))
        for wx in (700, 760):
            c.drawCircle(wx, 640, 16, paint(0x2C2C34, int(255 * (1 - k)), stroke=6))
    if k > 0:
        velo(c, 900, 560, 1.0, a=int(255 * k))
        keys_papa(c, 960, 470, 0.7)


def mushaf_charh(c, t, d, m):
    vgrad(c, *LAVANDE)
    rrect(c, 200, 120, 1080, 620, 12, 0xFFFDF5)
    c.drawLine(640, 120, 640, 620, paint(0xD8D2C4, stroke=4))
    poly(c, [(420, 640), (860, 640), (780, 700), (500, 700)], 0x9C7A52)
    # page de droite : la fin d'ad-Duha et son soleil levant
    c.drawCircle(860, 260, 46, paint(0xF5C542)); hills(c, 300, 20, 0xE0B070, phase=0.2, n=1, a=0) if False else None
    draw_arabic(c, 'سُورَةُ الضُّحَى', 860, 360, 30, 0x5B3A9E)
    rrect(c, 300, 160, 580, 210, 20, CORAN)
    draw_arabic(c, 'سُورَةُ الشَّرۡحِ', 440, 196, 30, 0xFFFFFF, int(255 * ap(t, m, '03', absent=1)))
    n = clamp01((t - (m['04'][0] if '04' in m else 1)) / 4.0) * 8 if '04' in m else 0
    for k in range(8):
        on = n > k
        x, y = 360 + (k % 4) * 54, 300 + (k // 4) * 70
        c.drawCircle(x, y, 20, paint(CORAN if on else 0xD8D2E8))
        label(c, str(k + 1), x, y + 9, 22, 0xFFFFFF)


def charh_page(film):
    def draw(c, t, d, m):
        vt = verse_times(film, '05', m)
        dawn = ease(clamp01(t / 4.0))
        vgrad(c, mix(0xCDBEEB, 0xFFE08A, dawn), 0xFFF4DA)
        hills(c, 620, 40, 0xC9B28A, phase=0.4, n=2)
        rrect(c, 140, 130, 1140, 705, 14, 0xFFFDF5)
        rrect(c, 158, 148, 1122, 690, 12, 0xC9A24A, stroke=5)
        rrect(c, 470, 158, 810, 206, 22, CORAN)
        draw_arabic(c, 'سُورَةُ الشَّرۡحِ', 640, 194, 28, 0xFFFFFF)
        for k, v in enumerate(CHARH):
            y = 262 + k * 56
            on = vt and k < len(vt) and vt[k][0] - 0.1 <= t <= vt[k][1] + 0.2
            if on:
                rrect(c, 300, y - 42, 1000, y + 16, 12, 0xF5E7B8)
            done = vt and k < len(vt) and t > vt[k][0]
            draw_arabic(c, v, 620, y, 30, 0x1D2B24 if done else 0x9A93A8)
            c.drawCircle(960, y - 12, 17, paint(CORAN))
            label(c, str(k + 1), 960, y - 1, 22, 0xFFFFFF)
    return draw


def vignettes_charh(c, t, d, m):
    vgrad(c, *LAVANDE)
    c.save(); c.translate(0, 50)   # sous le sous-titre sur deux lignes
    xs = (230, 640, 1050)
    for i, (rid, vers) in enumerate((('06', [0]), ('07', [1, 2]), ('08', [3]))):
        a = ap(t, m, rid)
        x = xs[i]
        rrect(c, x - 180, 130, x + 180, 470, 22, 0xFFFFFF, a=int(255 * max(0.35, a)))
        c.save(); c.clipRect(skia.Rect(x - 170, 140, x + 170, 460))
        if i == 0:   # la fenêtre ouverte sur une vallée immense
            vgrad(c, 0xFFE9B0, 0xBFE3F5, 140, 460, x - 170, x + 170)
            hills(c, 400, 30, 0x8CBF6E, phase=0.2, n=2)
            o = ease(a)
            rrect(c, x - 170, 140, x - 170 + 150 * (1 - o), 460, 4, 0x8D6440)
            rrect(c, x + 170 - 150 * (1 - o), 140, x + 170, 460, 4, 0x8D6440)
        elif i == 1:  # le ballot dénoué, le chemin léger
            vgrad(c, 0xF4FBFF, 0xE3EED0, 140, 460, x - 170, x + 170)
            poly(c, [(x - 40, 460), (x + 40, 460), (x + 10, 240), (x - 10, 240)], 0xE3D3B0)
            rrect(c, x - 150, 360, x - 70, 440, 16, 0x8C6A4A)
            if a < 0.7:
                c.drawLine(x - 150, 400, x - 70, 400, paint(0x5A4330, stroke=5))
        else:         # un minaret blanc dans un ciel d'aube
            vgrad(c, 0xF5B7A5, 0xFFE9C9, 140, 460, x - 170, x + 170)
            rrect(c, x - 26, 220, x + 26, 460, 6, 0xFFFFFF)
            rrect(c, x - 40, 260, x + 40, 280, 4, 0xEDE6D8)
            c.drawCircle(x, 214, 26, paint(0x3F8A5A))
        c.restore()
        for j, vk in enumerate(vers):
            draw_arabic(c, CHARH[vk], x, 530 + j * 50, 28, CORAN, int(255 * a))
    c.restore()


def minaret(c, t, d, m):
    vgrad(c, 0xF5B7A5, 0xFFE9C9, 0, 560)
    c.drawRect(skia.Rect(0, 560, W, H), paint(0xE8D6B8))
    rrect(c, 590, 240, 690, 560, 8, 0xFFFFFF)
    rrect(c, 560, 310, 720, 342, 6, 0xEDE6D8)
    for k in range(5):
        c.drawRect(skia.Rect(572 + k * 30, 316, 586 + k * 30, 336), paint(0xC9C2B4))
    c.drawCircle(640, 232, 44, paint(0x3F8A5A))
    rrect(c, 130, 560, 1150, 700, 20, 0xFFF6E0)
    draw_arabic(c, 'أَشْهَدُ أَنْ لَا إِلَٰهَ إِلَّا اللَّه', 640, 610, 38, INK, int(255 * ap(t, m, '09', absent=1)))
    g = ap(t, m, '09', delay=2.0)
    draw_arabic(c, 'أَشْهَدُ أَنَّ مُحَمَّدًا رَسُولُ اللَّه', 640, 675, 38, mix(INK, 0xC9A24A, g),
                int(255 * ap(t, m, '09', delay=1.0)))


def cote(c, x, y, s=1.0, a=255):
    """Une côte de cailloux, et tout contre elle un chemin lisse et doré, sous un petit soleil."""
    c.save(); c.translate(x, y); c.scale(s, s)
    poly(c, [(-200, 160), (60, -120), (120, -120), (-120, 160)], 0x8C7B6B, a)
    for k in range(9):
        c.drawCircle(-150 + k * 30, 120 - k * 30, 10 + (k % 3) * 3, paint(0x6A5A4C, a))
    poly(c, [(-110, 160), (130, -120), (190, -120), (-30, 160)], 0xF2C86B, a)
    c.drawCircle(170, -170, 30, paint(0xF5C542, a))
    c.restore()


def difficulte(film):
    def draw(c, t, d, m):
        vgrad(c, *LAVANDE)
        vt = verse_times(film, '12', m)
        two = ap(t, m, '12')
        if two <= 0:
            cote(c, 640, 370)   # assez bas pour que le soleil ne passe pas sous le sous-titre de deux lignes
        else:
            cote(c, lerp(640, 360, ease(two)), lerp(370, 340, ease(two)), lerp(1.0, 0.8, ease(two)))
            cote(c, 920, 340, 0.8, a=int(255 * two))
        if two <= 0:
            # 94:5, traduction Hamidullah, mot pour mot
            label(c, '« A côté de la difficulté', 640, 585, 42, CORAN, a=ap(t, m, '10'))
            label(c, 'est, certes, une facilité ! »', 640, 640, 42, CORAN, a=ap(t, m, '10'))
        if vt:
            for k, (x, vi) in enumerate(((360, 4), (920, 5))):
                if k < len(vt) and t >= vt[k][0] - 0.1:
                    draw_arabic(c, CHARH[vi], x, 215, 36, CORAN, int(255 * clamp01((t - vt[k][0] + 0.1) / 0.6)))
    return draw


def table_travail(c, t, d, m):
    vgrad(c, 0xF7C48A, 0xFFE3B8, 0, 520)
    rrect(c, 820, 110, 1100, 380, 10, 0xFF9F5A)
    c.drawRect(skia.Rect(820, 110, 1100, 380), paint(0xFFFFFF, stroke=10))
    c.drawRect(skia.Rect(0, 520, W, H), paint(0xC9AE88))
    rrect(c, 160, 420, 640, 450, 8, 0x9C7A52)
    c.drawRect(skia.Rect(190, 450, 210, 600), paint(0x8D6440)); c.drawRect(skia.Rect(590, 450, 610, 600), paint(0x8D6440))
    rrect(c, 260, 380, 460, 420, 4, 0x4C7BD0)
    c.save(); c.translate(380, 372); c.rotate(-8); rrect(c, -70, -6, 70, 6, 3, 0xF2C14E); c.restore()
    rrect(c, 500, 396, 540, 418, 4, 0xE8A0B0)
    rrect(c, 760, 560, 1100, 640, 8, 0x6C4FA8)
    for j, vi in enumerate((6, 7)):
        draw_arabic(c, CHARH[vi], 640, 280 + j * 60, 36, CORAN, int(255 * ap(t, m, '13')))


def parc_retour(c, t, d, m):
    parc(c, t)
    poly(c, [(300, 610), (380, 585), (460, 610)], 0xCDB98E)
    velo(c, 900, 560, 1.0)
    keys_papa(c, 960, 470, 0.7)
    r = ap(t, m, '16')
    if r > 0:
        x = lerp(0, W, ease(r))
        glow(c, x, 630, 120, color=0xFFF2C6, a=200)


def trace(c, t, d, m):
    vgrad(c, 0x7DBB5A, 0x8CC66A)
    poly(c, [(120, 0), (420, 0), (420, H), (120, H)], 0xE3D3B0)
    k = clamp01((t - 0.4) / max(1.0, d - 1.5))
    p = skia.Path(); p.moveTo(270, 700)
    n = int(40 * k)
    for i in range(1, n + 1):
        y = 700 - i * 11
        wob = 60 * math.sin(i * 0.9) * max(0, 1 - i / 25)
        p.lineTo(270 + wob, y)
    c.drawPath(p, paint(0x6A5A4A, stroke=6))
    if k > 0.95:
        velo(c, 270, 250, 0.6)
    for wx in (980, 1030):
        c.drawCircle(wx, 560, 16, paint(0x2C2C34, stroke=6))
    c.drawLine(1100, 600, 1100, 360, paint(0x8D6440, stroke=26)); c.drawCircle(1100, 330, 90, paint(0x5E9B57))


def charh_retenir(c, t, d, m):
    vgrad(c, *LAVANDE)
    cote(c, 640, 470, 0.8)
    headline(c, 'Avec la difficulté vient la facilité.', CORAN, a=fade(t, 0.4))


def fig_charh(c, t):
    c.drawRect(skia.Rect(0, 560, W, H), paint(0x7DBB5A))
    poly(c, [(400, 640), (880, 600), (880, 660), (400, 700)], 0xE3D3B0)
    velo(c, 860, 560, 0.9)


def plan_charh(film):
    return [
        ('01_velo', velo_tombe, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_mushaf', mushaf_charh, ['02', '03', '04'], 0.4, 0.8, dict(top=True)),
        ('03_sourate', charh_page(film), ['05'], 0.6, 0.8, dict(top=True)),
        ('04_vignettes', vignettes_charh, ['06', '07', '08'], 0.4, 0.8, dict(top=True)),
        ('05_minaret', minaret, ['09'], 0.4, 1.4, dict(top=True)),
        ('06_difficulte', difficulte(film), ['10', '11', '12'], 0.4, 1.0, dict(top=True)),
        ('07_travail', table_travail, ['13'], 0.4, 0.8, dict(top=True)),
        ('08_parc', parc_retour, ['14', '15', '16'], 0.4, 0.8, dict(top=True)),
        ('09_trace', trace, ['17'], 0.4, 1.2, dict(top=True)),
        ('10_retenir', charh_retenir, ['18'], 0.6, 1.8, dict(no_caption=True)),
        ('11_question', Qc(['Pourquoi peux-tu remonter sur ton vélo', 'sans perdre courage ?'], fig_charh), ['19'],
         0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Salih et le partage de l'eau =======================
GOURDES = [0x5E9B57, 0xE8A0B0, 0xF2C14E, 0xF29A4A]
_C26 = json.load(open(f'{DEPOT}/assets/quran/cites/versets.json'))['references']["Sourate ash-Shou'ara (26), versets 141-156"]
V26_155 = _C26['versets'][155 - _C26['de']]


def gourde(c, x, y, col, s=1.0, star=False, tilt=0.0):
    c.save(); c.translate(x, y); c.rotate(tilt); c.scale(s, s)
    rrect(c, -22, -70, 22, 0, 12, col)
    rrect(c, -10, -86, 10, -68, 4, 0x555555)
    if star:
        star5(c, 0, -36, 12, 0xFFFFFF)
    c.restore()


def fontaine(c, t, order=None, flow=0.0):
    vgrad(c, 0xFFFFFF, 0xF6F0E0, 0, 430)
    c.drawRect(skia.Rect(0, 430, W, H), paint(0x9CC77A))
    rrect(c, 120, 420, 340, 640, 10, 0x9A9A9A)
    rrect(c, 200, 380, 240, 430, 6, 0x6A6A6A)
    c.drawLine(240, 400, 280, 400, paint(0x6A6A6A, stroke=10))
    if flow > 0:
        c.drawLine(280, 404, 280, 404 + 120 * flow, paint(0x6FB6E0, stroke=6))
    rrect(c, 340, 600, 1100, 640, 6, 0xC9B79A)
    cols = order or (GOURDES + ['bleue'])
    for k, col in enumerate(cols):
        x = 400 + k * 120
        if col == 'bleue':
            gourde(c, x, 600, 0x4C7BD0, star=True, tilt=-8 if order is None else 0)
        else:
            gourde(c, x, 600, col)


def fontaine_papi(c, t, d, m):
    k = fade(t, m['02'][0] - 0.4 if '02' in m else d, 1.0)
    if k < 1:
        fontaine(c, t)
        for i in range(5):   # l'air qui ondule
            y = 300 + i * 30 + 6 * math.sin(t * 3 + i)
            c.drawLine(500, y, 900, y + 4 * math.sin(t * 2 + i), paint(0xFFFFFF, 60, stroke=3))
    if k > 0:
        c.saveLayer(None, paint(0xFFFFFF, int(255 * k)))
        vgrad(c, 0x2A3466, 0x3E4A7A, 0, 480)
        c.drawRect(skia.Rect(0, 480, W, H), paint(0x6A5A4A))
        rrect(c, 120, 100, 340, 320, 10, 0x1E2850)
        stars(c, t, n=12, seed=9, ymax=200)
        fauteuil_papi(c, t, x=820, y=640)
        c.restore()


def montagnes(c, t, sky=(0xF6D8B0, 0xFFF0D8)):
    vgrad(c, sky[0], sky[1], 0, 520)
    poly(c, [(0, 520), (120, 200), (330, 160), (480, 300), (640, 140), (820, 180), (980, 260), (1140, 150),
             (W, 230), (W, 520)], 0xC8703F)
    poly(c, [(0, 520), (160, 330), (420, 360), (640, 300), (900, 340), (W, 320), (W, 520)], 0xB45E34)
    for (x, y) in ((260, 300), (300, 340), (700, 240), (760, 280), (1080, 250)):   # maisons creusées
        rrect(c, x, y, x + 46, y + 70, 20, 0x6A3420)
        rrect(c, x - 6, y - 10, x + 52, y - 2, 3, 0xD99060)


def thamoud(c, t, d, m):
    montagnes(c, t)
    c.drawRect(skia.Rect(0, 520, W, H), paint(0xD9B98A))
    a5 = ap(t, m, '05')
    g = clamp01(a5 * 3)
    for k in range(6):
        c.drawCircle(150 + k * 190, 590, 60, paint(mix(0x9C9A6A, 0x6FA84B, g)))
    s = clamp01(a5 * 3 - 1)
    for x0 in (420, 860):
        p = skia.Path(); p.moveTo(x0, 520)
        p.cubicTo(x0 + 40, 580, x0 - 40, 640, x0 + 20, H)
        c.drawPath(p, paint(mix(0xB8A47A, 0x6FB6E0, s), stroke=10))
    pl = clamp01(a5 * 3 - 2)
    for k in range(5):
        palm(c, 120 + k * 260, 640, 170, t, seed=k, leaf=mix(0x7A8A5A, 0x4F8A49, pl))
    tag(c, 'Thamoud', 640, 470, 40, a=ap(t, m, '04'))


def place(c, t, d, m):
    montagnes(c, t)
    c.drawRect(skia.Rect(0, 520, W, H), paint(0xE0C79A))
    palm(c, 1050, 650, 260, t, seed=2)
    a6 = ap(t, m, '06')
    if a6 > 0:
        label(c, 'Salih', 640, 420, 56, 0xFFF6E0, a=a6)
        draw_arabic(c, 'صَالِح', 640, 500, 62, OR, int(255 * a6))
    a7 = ap(t, m, '07') * (1 - ap(t, m, '08'))
    if a7 > 0:
        for k, kind in enumerate(('source', 'palmier', 'jardin')):
            x = 380 + k * 260
            c.drawCircle(x, 160, 70, paint(0xFFFFFF, int(230 * a7)))
            if kind == 'source':
                c.drawOval(skia.Rect(x - 40, 160, x + 40, 190), paint(0x6FB6E0, int(255 * a7)))
            elif kind == 'palmier':
                c.drawLine(x, 210, x, 140, paint(0x9B7650, int(255 * a7), stroke=8))
                c.drawCircle(x, 130, 30, paint(0x4F8A49, int(255 * a7)))
            else:
                for j in range(3):
                    c.drawCircle(x - 30 + j * 30, 170, 18, paint(0x6FA84B, int(255 * a7)))
    a8 = ap(t, m, '08')
    if a8 > 0:
        rrect(c, 380, 150, 900, 230, 24, 0xFFF6E0, a=int(240 * a8))
        label(c, 'Adorer Allah seul', 640, 206, 44, CORAN, a=a8)


def plaine(c, t, d, m):
    vgrad(c, 0xF5C7B8, 0xFFE9C9, 0, 480)
    poly(c, [(0, 480), (200, 250), (420, 300), (700, 220), (980, 290), (W, 240), (W, 480)], 0xC8703F)
    c.drawRect(skia.Rect(0, 480, W, H), paint(0xB9C48A))
    a10 = ap(t, m, '10')
    if a10 > 0:
        c.saveLayer(None, paint(0xFFFFFF, int(255 * a10)))
        camel(c, 900, 520, 0.55, t, col=0xD8B888)
        c.restore()
    for x in (300, 1040):
        c.drawCircle(x, 560, 34, paint(0x7A8A4A))
    a11 = ap(t, m, '11')
    if a11 > 0:   # un petit oiseau se pose sur le buisson près d'elle
        bx = lerp(1300, 1040, ease(min(1, a11 * 1.4)))
        by = lerp(380, 524, ease(min(1, a11 * 1.4)))
        c.drawCircle(bx, by, 9, paint(0x5A4A3A)); poly(c, [(bx + 6, by), (bx + 18, by - 3), (bx + 6, by + 4)], 0xE0A040)


def puits(c, t, x=360, y=520, drop=0.0):
    c.drawOval(skia.Rect(x - 120, y - 30, x + 120, y + 30), paint(0x8A7A66))
    rrect(c, x - 120, y - 120, x + 120, y, 8, 0xA89580)
    c.drawOval(skia.Rect(x - 120, y - 150, x + 120, y - 90), paint(0x8A7A66))
    c.drawOval(skia.Rect(x - 100, y - 140, x + 100, y - 100), paint(0x2E4A5A))
    rrect(c, x + 150, y - 40, x + 420, y + 20, 10, 0xA89580)     # l'abreuvoir
    rrect(c, x + 162, y - 30, x + 408, y - 6, 6, 0x6FB6E0)
    rrect(c, x + 60, y - 196, x + 110, y - 150, 6, 0x8D6440)     # le seau
    if drop > 0:
        dy = y - 150 + 140 * min(1, drop * 2)
        if drop < 0.5:
            c.drawCircle(x + 280, dy, 6, paint(0x6FB6E0))
        else:
            r = 20 + 60 * (drop - 0.5)
            c.drawOval(skia.Rect(x + 280 - r, y - 22, x + 280 + r, y - 14), paint(0xFFFFFF, int(200 * (1 - drop)), stroke=2))


def puits_plan(c, t, d, m):
    montagnes(c, t, sky=(0xBFE3F5, 0xF4FBFF))
    c.drawRect(skia.Rect(0, 520, W, H), paint(0xE0C79A))
    s12 = m['12'][0] if '12' in m else 0
    puits(c, t, 400, 600, drop=clamp01((t - s12) / 1.6))


def jarre(c, x, y, s=1.0, a=255):
    c.save(); c.translate(x, y); c.scale(s, s)
    c.drawOval(skia.Rect(-26, -50, 26, 0), paint(0xC98A5A, a))
    rrect(c, -14, -62, 14, -46, 4, 0xB0764A, a=a)
    c.restore()


def frise(c, t, n_marked, y=60, s=1.0, x0=None):
    w = 150 * s
    x0 = x0 if x0 is not None else 640 - 3 * w
    for k in range(6):
        x = x0 + k * w
        rrect(c, x + 6, y, x + w - 6, y + 120 * s, 12, 0xFFF6E0)
        rrect(c, x + 6, y, x + w - 6, y + 120 * s, 12, CORAN, stroke=3)
        c.drawCircle(x + w / 2, y + 26 * s, 12 * s, paint(0xF5C542))
        if n_marked > k:
            if k % 2 == 0:
                camel(c, x + w / 2 + 6 * s, y + 112 * s, 0.16 * s, 0, col=0xD8B888)
            else:
                jarre(c, x + w / 2, y + 108 * s, 0.9 * s)


def partage(c, t, d, m):
    vgrad(c, 0xBFE3F5, 0xF4FBFF, 0, 520)
    c.drawRect(skia.Rect(0, 520, W, H), paint(0xE0C79A))
    s15 = m['15'][0] if '15' in m else 0.5
    f = clamp01((t - s15) / max(4.0, d - s15 - 1.0))
    days = f * 6
    day = int(days)
    puits(c, t, 300, 640)
    sx = lerp(80, 1200, days % 1)
    c.drawCircle(sx, 440 - 60 * math.sin(math.pi * (days % 1)), 26, paint(0xF5C542))
    if day % 2 == 0 and f < 1:
        camel(c, 960, 640, 0.42, t, col=0xD8B888, flip=True)
    elif f < 1:
        for k in range(5):
            jarre(c, 820 + k * 70, 650)
    frise(c, t, int(days + 0.6), y=180, s=0.8)
    a16 = ap(t, m, '16')
    rrect(c, 120, 626, 1160, 702, 20, 0xFFF6E0, a=int(230 * ap(t, m, "15")))
    draw_arabic(c, V26_155, 640, 678, 32, CORAN, int(255 * ap(t, m, '15')))
    if a16 > 0:
        label(c, 'un jour pour la chamelle, un jour pour le peuple', 640, 330, 34, CORAN, a=a16)


def soir_matin(c, t, d, m):
    s18 = m['18'][0] if '18' in m else d
    if t < s18 + 0.3:
        montagnes(c, t, sky=(0x8A6CC2, 0xC9B2E6))
        stars(c, t, n=20, seed=12, ymax=160)
        c.drawRect(skia.Rect(0, 520, W, H), paint(0x8A6A5A))
        on = clamp01((t - (m['17'][0] if '17' in m else 0)) / 3.0) * 6
        for k, (x, y) in enumerate(((260, 300), (300, 340), (700, 240), (760, 280), (1080, 250), (340, 300))):
            if on > k:
                glow(c, x + 23, y + 40, 40, color=0xFFD27A, a=200)
                c.drawCircle(x + 23, y + 44, 8, paint(0xFFD27A))
    else:
        k = fade(t, s18 + 0.3, 1.5)
        vgrad(c, mix(0x8A6CC2, 0xFFE08A, k), 0xFFF4DA, 0, 480)
        c.drawCircle(980, 420, 60, paint(0xFFE9A8))
        c.drawRect(skia.Rect(0, 480, W, H), paint(0x8CBF6E))
        poly(c, [(560, H), (720, H), (980, 480), (940, 480)], 0xE3D3B0)
        for k2 in range(4):
            palm(c, 120 + k2 * 160, 640, 180, t, seed=k2)
        c.drawOval(skia.Rect(780, 560, 960, 600), paint(0x6FB6E0))
        birds(c, t, n=3, y=180, speed=50, color=0x5A4A3A, seed=3)


def fontaine_tour(c, t, d, m):
    s20 = m['20'][0] if '20' in m else 0.5
    f = clamp01((t - s20) / max(2.0, d - s20 - 0.6))
    step = int(f * 4.999)
    order = (GOURDES + ['bleue'])[step:] if step else ['bleue'] if False else (GOURDES + ['bleue'])
    order = (GOURDES + ['bleue'])[min(step, 4):]
    fontaine(c, t, order=order, flow=1.0 if f > 0 else 0.0)


def salih_retenir(c, t, d, m):
    vgrad(c, *CORAN_BG)
    frise(c, t, 6, y=420, s=0.8)
    headline(c, 'Chacun son tour, chacun sa part !', CORAN, a=fade(t, 0.4))


def fig_salih(c, t):
    c.save(); c.translate(0, 120)
    puits(c, t, 360, 560)
    c.restore()
    frise(c, t, 4, y=380, s=0.6, x0=700)


def plan_salih(film):
    return [
        ('01_fontaine', fontaine_papi, ['01', '02', '03'], 0.8, 0.8, dict(top=True)),
        ('02_thamoud', thamoud, ['04', '05'], 0.4, 1.0, dict(top=True)),
        ('03_place', place, ['06', '07', '08'], 0.4, 0.8, dict(top=True)),
        ('04_plaine', plaine, ['09', '10', '11'], 0.4, 1.0, dict(top=True)),
        ('05_puits', puits_plan, ['12', '13', '14'], 0.4, 2.4, dict(top=True)),
        ('06_partage', partage, ['15', '16'], 0.6, 4.0, dict(top=True)),
        ('07_soir_matin', soir_matin, ['17', '18'], 0.4, 1.6, dict(top=True)),
        ('08_fontaine_tour', fontaine_tour, ['19', '20'], 0.4, 2.4, dict(top=True)),
        ('09_retenir', salih_retenir, ['21'], 0.6, 1.8, dict(no_caption=True)),
        ('10_question', Qc(['Pourquoi un jour pour la chamelle,', 'et un jour pour le peuple ?'], fig_salih), ['22'],
         0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


PLANS = {'sira-miraj': plan_miraj, 'croire-ayat-al-kursi': plan_kursi, 'coran-ach-charh': plan_charh,
         'coran-salih': plan_salih}
VENT = ('monter', 'porte', 'adam', 'sept_portes', 'redescente', 'thamoud', 'place', 'plaine', 'puits', 'partage')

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
            if any(k in s.name for k in VENT):
                amb.append((t, t + s.duration))
            t += s.duration
        film.render(f'/tmp/vid/out_{video}', f'/tmp/vid/{video}.mp4', ambiance=amb)
