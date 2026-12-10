"""Le niveau 6 (le grand arbre), série 1 — 4 vidéos d'après docs/storyboards/<id>.md :
Tenir sa promesse, Rendre visite à un malade, La graine qui s'ouvre, ال : les lettres lunaires.
Usage : python3 v_grand_arbre_2.py <id de la leçon> [frames|render]

Règle absolue : aucun personnage. Ni prophète, ni compagnon, ni personne de l'histoire, ni l'enfant,
ni sa famille : pas de visage, pas de main, pas de silhouette, pas d'ombre. La famille se reconnaît
à ses objets (le tablier de Maman, les clés de Papa, le fauteuil de Papi). On voit des décors, des
objets, la lumière, les lettres et les mots. Pas de musique."""
import math
import os
import sys

import skia

# v_arabe_compter façonne aussi l'arabe des sous-titres (HarfBuzz) : l'importer d'abord.
from v_arabe_compter import cles, cluster_box, coran_rahl, still, word
from decors import question_card, refrain
from film import Film
from kit import W, H, INK, TF_TITLE, clamp01, draw_text, ease, lerp, measure, mix, paint, poly, vgrad, wrap
from v_croire_allah_unique import stars
from v_famille import fauteuil_papi
from v_fleurs_1 import rrect
from v_fleurs_2 import elephant
from v_fleurs_3 import ap
from v_jeune_arbre_1 import glow, label
from v_jeune_arbre_3 import CREA, CREA_BG
from v_lettres import ORANGE, PECHE, date_fruit, house, peach
from v_pousse_2 import BON, BON_BG, PRAT, PRAT_BG
from v_rattrapage import apron, keys_papa, quran_stand, tag

CREME = 0xFFF6E0
INK6 = INK & 0xFFFFFF   # INK porte son alpha : pour un fondu, la couleur sans alpha


def after(t, m, rid, delay=0.0, dur=0.6):
    """0 → 1 à la FIN de la réplique rid (+ delay)."""
    if rid not in m:
        return 0.0
    return ease((t - m[rid][1] - delay) / dur)


def headline_bottom(c, text, color, a=1.0, size=50):
    if a <= 0:
        return
    lines = wrap(text, size, W - 260, TF_TITLE)
    h = len(lines) * size * 1.25 + 36
    y = H - 60 - h
    rrect(c, 110, y, W - 110, y + h, 26, 0xFFFFFF, a=int(235 * a))
    for k, ln in enumerate(lines):
        x = (W - measure(ln, size, TF_TITLE)) / 2
        draw_text(c, ln, x, y + 18 + size * 0.95 + k * size * 1.25, size, color, tf=TF_TITLE, a=int(255 * a))


# ======================= Tenir sa promesse =======================
def clock(c, x, y, minutes=30, r=46):
    c.drawCircle(x, y, r, paint(0xFFFFFF))
    c.drawCircle(x, y, r, paint(0xB5804D, stroke=6))
    for k in range(12):
        a = math.radians(k * 30)
        c.drawLine(x + math.sin(a) * (r - 10), y - math.cos(a) * (r - 10), x + math.sin(a) * (r - 4),
                   y - math.cos(a) * (r - 4), paint(0x8A6A4A, stroke=3))
    am = math.radians(minutes * 6)
    ah = math.radians((6 + minutes / 60) * 30)
    c.drawLine(x, y, x + math.sin(ah) * r * 0.5, y - math.cos(ah) * r * 0.5, paint(INK, stroke=6))
    c.drawLine(x, y, x + math.sin(am) * r * 0.78, y - math.cos(am) * r * 0.78, paint(BON, stroke=4))


def chest(c, x, y, opened=1.0):
    """Le coffre à jouets en bois blanc ; opened = 1 couvercle levé (on voit l'intérieur), 0 fermé."""
    if opened > 0:   # le couvercle levé, derrière
        h = 90 * opened
        rrect(c, x - 136, y - 90 - h, x + 136, y - 86, 10, 0xEFE6D6)
        rrect(c, x - 136, y - 90 - h, x + 136, y - 86, 10, 0xC9B79A, stroke=4)
    rrect(c, x - 130, y - 90, x + 130, y + 40, 14, 0xF7F1E6)
    rrect(c, x - 130, y - 90, x + 130, y + 40, 14, 0xC9B79A, stroke=4)
    if opened > 0:
        rrect(c, x - 118, y - 86, x + 118, y - 66, 6, 0x8A7356, a=int(255 * opened))
    else:
        rrect(c, x - 136, y - 104, x + 136, y - 84, 10, 0xEFE6D6)
        rrect(c, x - 136, y - 104, x + 136, y - 84, 10, 0xC9B79A, stroke=4)
    c.drawLine(x - 130, y - 30, x + 130, y - 30, paint(0xD9CBB2, stroke=4))


def toy(c, kind, x, y, s=1.0):
    c.save(); c.translate(x, y); c.scale(s, s)
    if kind == 'cubes':
        for k, (dx, dy, col) in enumerate(((-34, 0, 0xE8705F), (0, 0, 0x4C7BD0), (-17, -34, 0xF2C14E))):
            rrect(c, dx - 16, dy - 32, dx + 16, dy, 4, col)
    elif kind == 'voiture':
        rrect(c, -46, -30, 46, -4, 10, 0xD9534F)
        rrect(c, -24, -48, 22, -28, 8, 0xD9534F)
        for wx in (-26, 26):
            c.drawCircle(wx, -4, 11, paint(0x2C2C34))
    elif kind == 'livre':
        poly(c, [(-50, -6), (0, 0), (0, -34), (-46, -40)], 0x7A58B5)
        poly(c, [(50, -6), (0, 0), (0, -34), (46, -40)], 0x8E6CC8)
        poly(c, [(-44, -12), (-2, -6), (-2, -34), (-40, -38)], 0xFFFDF5)
        poly(c, [(44, -12), (2, -6), (2, -34), (40, -38)], 0xFFFDF5)
    elif kind == 'ours':
        col = 0x9C6B40
        c.drawCircle(0, -26, 26, paint(col))
        c.drawCircle(0, -64, 20, paint(col))
        c.drawCircle(-16, -80, 8, paint(col)); c.drawCircle(16, -80, 8, paint(col))
        c.drawCircle(0, -58, 7, paint(0xD9B48A))
        c.drawCircle(-7, -68, 3, paint(INK)); c.drawCircle(7, -68, 3, paint(INK))
    c.restore()


TOYS = [('cubes', 300, 590), ('voiture', 470, 600), ('livre', 640, 604), ('ours', 790, 600)]


def bedroom(c, t, put=0.0, minutes=30, door=True):
    """La chambre : tapis bleu, jouets, coffre vide, horloge, fenêtre avec le ballon."""
    vgrad(c, 0xFDF1E4, 0xF7E4D0, 0, 470)
    c.drawRect(skia.Rect(0, 470, W, H), paint(0xE6CFB1))
    c.drawOval(skia.Rect(200, 540, 900, 660), paint(0x6FA3D8))
    # fenêtre et ballon dans la rue
    rrect(c, 90, 90, 330, 330, 10, 0xFFFFFF)
    c.save(); c.clipRect(skia.Rect(102, 102, 318, 318))
    vgrad(c, 0xBFE3F2, 0xEAF6FB, 102, 318, 102, 318)
    c.drawRect(skia.Rect(102, 270, 318, 318), paint(0x9FB0A0))
    bx = 160 + (t * 50) % 160
    by = 270 - 26 - abs(math.sin(t * 3.2)) * 110
    c.drawCircle(bx, by, 22, paint(0xF5A524))
    c.restore()
    c.drawLine(210, 102, 210, 318, paint(0xFFFFFF, stroke=8))
    clock(c, 560, 150, minutes)
    # porte entrouverte avec le tablier de Maman au fond
    if door:
        rrect(c, 1040, 150, 1220, 520, 6, 0xF8E3C2)
        apron(c, 1150, 200, 0.9)
        poly(c, [(1040, 150), (1110, 170), (1110, 540), (1040, 520)], 0xC98E5A)
    chest(c, 980 if door else 1000, 560, opened=1.0 - after_close(put))
    for k, (kind, x, y) in enumerate(TOYS):
        p = clamp01(put * 5 - k)
        if p >= 1:
            continue
        tx, ty = lerp(x, 960, ease(p)), lerp(y, 520, ease(p)) - math.sin(p * math.pi) * 120
        toy(c, kind, tx, ty, 1.0 - 0.4 * p)


def after_close(put):
    return clamp01((put - 0.85) / 0.15)


def sit_chambre(c, t, d, m):
    bedroom(c, t)


def old_room(c, t, cushion=True):
    """Une maison d'autrefois, sans personne."""
    vgrad(c, 0xEADBC0, 0xE0CBA6, 0, 500)
    c.drawRect(skia.Rect(0, 500, W, H), paint(0xC9AE85))
    c.drawRect(skia.Rect(150, 560, 760, 640), paint(0xD8B878))          # natte de palmier
    for k in range(12):
        c.drawLine(150 + k * 52, 560, 150 + k * 52, 640, paint(0xC4A160, stroke=3))
    if cushion:
        for x in (210, 330):
            rrect(c, x - 55, 450, x + 55, 540, 26, 0x8D5A3A)
    rrect(c, 520, 150, 640, 260, 6, 0xBFE3F2)                          # petite fenêtre
    c.drawLine(580, 150, 580, 260, paint(0xEADBC0, stroke=6))
    # porte ouverte sur la cour au palmier
    rrect(c, 900, 170, 1120, 520, 8, 0xFBE7B5)
    c.drawRect(skia.Rect(900, 440, 1120, 520), paint(0xF0D79C))
    c.save(); c.clipRect(skia.Rect(900, 170, 1120, 520))
    from kit import palm
    palm(c, 1040, 480, 260, t)
    c.restore()
    poly(c, [(900, 170), (850, 190), (850, 540), (900, 520)], 0x8D6440)
    glow(c, 1010, 600, 260, 0xFFE2B0, a=90)


def shelf(c):
    rrect(c, 540, 330, 820, 346, 4, 0x8D6440)
    c.drawLine(570, 346, 580, 380, paint(0x8D6440, stroke=8))
    c.drawLine(790, 346, 780, 380, paint(0x8D6440, stroke=8))


def bowl(c, x, y, s=1.0, cover=1.0, ribbon=0.0):
    c.save(); c.translate(x, y); c.scale(s, s)
    p = skia.Path(); p.addArc(skia.Rect(-80, -40, 80, 40), 0, 180); c.drawPath(p, paint(0xD9C29A))
    c.drawLine(-80, 0, 80, 0, paint(0xBFA676, stroke=4))
    for k in range(5):
        date_fruit(c, 0, -52 + k * 26, -10 - (k % 2) * 6, 0.32)
    if cover > 0:
        p = skia.Path(); p.moveTo(-90, 6); p.quadTo(0, -110, 90, 6); p.close()
        c.save(); c.translate(0, -60 * (1 - cover))
        c.drawPath(p, paint(0xE9DCC2, int(255 * cover)))
        c.restore()
    if ribbon > 0:
        sc = ribbon
        c.save(); c.translate(70, 10); c.scale(sc, sc)
        poly(c, [(0, 0), (-22, -14), (-22, 14)], BON)
        poly(c, [(0, 0), (22, -14), (22, 14)], BON)
        c.drawCircle(0, 0, 6, paint(0x8E1C22))
        c.restore()
    c.restore()


def maison(c, t, d, m):
    old_room(c, t)


def etagere(c, t, d, m):
    old_room(c, t)
    shelf(c)
    bowl(c, 680, 322, 0.9, cover=1.0)
    a = ap(t, m, '05')
    if a > 0:
        label(c, '?', 680, 230 - 6 * math.sin(t * 3), 70, 0xF3E6CC, a=a)


def dattes(c, t, d, m):
    old_room(c, t)
    glow(c, 640, 400, 360, 0xFFE2B0, a=170)
    cov = 1.0 - clamp01((t - 0.8) / 2.0)
    bowl(c, 640, 430, 2.0, cover=cov)


def donnee(c, t, d, m):
    old_room(c, t, cushion=False)
    shelf(c)
    k = ease(clamp01((t - 0.6) / 2.0))
    rrect(c, 300 - 70, 470, 300 + 70, 560, 28, 0x8D5A3A)          # le coussin, à hauteur d'enfant
    bowl(c, lerp(680, 300, k), lerp(322, 476, k), 0.9, cover=0.0, ribbon=ap(t, m, '10'))


def coran_promesse(c, t, d, m):
    vgrad(c, 0xF6EEDC, 0xEFE2C6, 0, 500)
    c.drawRect(skia.Rect(0, 500, W, H), paint(0xD9C3A0))
    rrect(c, 360, 470, 920, 500, 10, 0xB5804D)
    c.drawRect(skia.Rect(390, 500, 410, 600), paint(0x8D6440))
    c.drawRect(skia.Rect(870, 500, 890, 600), paint(0x8D6440))
    quran_stand(c, 640, 400, 1.1)
    tag(c, 'Sourate al-Isra (17), verset 34', 640, 240, 32, a=ease(clamp01((t - 0.6) / 0.6)))
    tag(c, "Sourate al-Ma'ida (5), verset 1", 640, 300, 32, a=ease(clamp01((t - 1.4) / 0.6)))


def hesite(c, t, d, m):
    pan = 40 * math.sin(t * 0.9)
    c.save(); c.translate(W / 2 + pan, H / 2); c.scale(1.08, 1.08); c.translate(-W / 2, -H / 2)
    bedroom(c, t, door=False)
    c.restore()


def range_jouets(c, t, d, m):
    put = after(t, m, '18', 2.0, 3.0)
    mins = 30 + 15 * clamp01((t - 0.5) / 3.0)
    bedroom(c, t, put=put, minutes=mins)
    if put > 0.9:                         # la vapeur du dîner, près du tablier
        for k in range(3):
            yy = 250 - ((t * 20 + k * 20) % 60)
            c.drawCircle(1180 + 6 * math.sin(t * 2 + k), yy, 6, paint(0xFFFFFF, 150))


def fig_bowl(c, t):
    bowl(c, 640, 520, 1.6, cover=0.0, ribbon=1.0)


def plan_promesse(film):
    R = lambda c, t, d, m: refrain(c, t, 'Ce que je promets, je le fais.', color=BON, bg=(BON_BG[0], 0xFFFAFA))
    return [
        ('01_chambre', sit_chambre, ['01'], 0.8, 0.6, dict(top=True)),
        ('02_maison', maison, ['02'], 0.6, 0.6, dict(top=True)),
        still('03_etagere', etagere, ['03', '04', '05'], 0.4, 2.4, top=True),
        ('04_dattes', dattes, ['06', '07'], 0.6, 0.8, dict(top=True)),
        ('05_donnee', donnee, ['08', '09', '10'], 0.5, 1.0, dict(top=True)),
        ('06_coran', coran_promesse, ['11', '12'], 0.6, 0.8, dict(top=True)),
        ('07_hesite', hesite, ['13', '14', '15'], 0.6, 0.8, dict(top=True)),
        ('08_ranger', range_jouets, ['16', '17', '18'], 0.5, 5.6, dict(top=True)),
        ('09_retenir', R, ['19'], 0.6, 1.8, dict(no_caption=True)),
        ('10_question', lambda c, t, d, m: question_card(c, t, ['Pourquoi la maman devait-elle', 'vraiment donner les dattes ?'],
                                                         fig_bowl), ['20'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Rendre visite à un malade =======================
def classroom(c, t):
    vgrad(c, 0xF4F1E8, 0xEDE7D8, 0, 470)
    c.drawRect(skia.Rect(0, 470, W, H), paint(0xD9C7A5))
    rrect(c, 420, 70, 860, 250, 8, 0x2F6B4F)                     # tableau vert
    rrect(c, 420, 70, 860, 250, 8, 0x8D6440, stroke=8)
    for x in (80, 1000):                                           # fenêtres
        rrect(c, x, 90, x + 200, 320, 8, 0xFFFFFF)
        vgrad(c, 0xCFEAF6, 0xF3FAFD, 100, 310, x + 10, x + 190)
    rrect(c, 900, 290, 990, 380, 4, 0xFFFFFF)                    # calendrier
    for k in range(6):
        cx, cy = 912 + (k % 3) * 26, 312 + (k // 3) * 30
        rrect(c, cx, cy, cx + 20, cy + 22, 2, 0xEEEEEE)
        if k in (3, 4):
            c.drawLine(cx + 2, cy + 2, cx + 18, cy + 20, paint(0xD9534F, stroke=3))
            c.drawLine(cx + 18, cy + 2, cx + 2, cy + 20, paint(0xD9534F, stroke=3))
    bags = [0xE8705F, 0x5E9B57, 0xF2C14E, 0x7A58B5, 0x4C7BD0]
    k = 0
    for row, (y, sc) in enumerate(((500, 0.8), (610, 1.0))):
        for col in range(3):
            x = 640 + (col - 1) * 360 * sc
            empty = (row == 0 and col == 1)
            c.save(); c.translate(x, y); c.scale(sc, sc)
            rrect(c, -100, -60, 100, -44, 4, 0xE0C49A)                  # plateau de la table
            rrect(c, -92, -44, 92, 10, 4, 0xC9A27A)                     # face avant
            c.drawLine(-84, 10, -84, 60, paint(0xB5804D, stroke=8))
            c.drawLine(84, 10, 84, 60, paint(0xB5804D, stroke=8))
            if empty:
                rrect(c, -30, -84, 30, -60, 10, 0x6A4FA0)                # trousse fermée sur la table
                c.drawLine(-22, -72, 22, -72, paint(0xF2C14E, stroke=3))
                rrect(c, -36, -20, 36, 8, 8, 0x4C7BD0)                   # chaise repoussée sous la table
            else:
                rrect(c, -40, 0, 40, 60, 10, 0x4C7BD0)                   # dossier de la chaise, devant
                rrect(c, -22, 14, 22, 54, 8, bags[k % len(bags)])        # un cartable accroché
                k += 1
            c.restore()


def sit_classe(c, t, d, m):
    classroom(c, t)


def old_bedroom(c, t, light=0.0, door=1.0):
    vgrad(c, 0xEADBC0, 0xE0CBA6, 0, 500)
    c.drawRect(skia.Rect(0, 500, W, H), paint(0xC9AE85))
    rrect(c, 560, 150, 680, 260, 6, 0xBFE3F2)
    c.drawLine(620, 150, 620, 260, paint(0xEADBC0, stroke=6))
    # la porte qui s'ouvre, et le rectangle de lumière
    rrect(c, 110, 170, 330, 540, 8, 0xFBE7B5)
    w = 220 * (1 - 0.8 * door)
    rrect(c, 110, 170, 110 + w, 540, 6, 0x8D6440)
    if door > 0:
        poly(c, [(110, 540), (330, 540), (330 + 500 * light + 200 * door, 680), (110 + 100 * door, 680)],
             0xFFE2A8, int(120 + 80 * light))
    # le lit bas, vide, avec la couverture rayée
    rrect(c, 720, 470, 1180, 520, 10, 0x9C7A52)
    c.drawLine(740, 520, 740, 560, paint(0x8D6440, stroke=10)); c.drawLine(1160, 520, 1160, 560, paint(0x8D6440, stroke=10))
    rrect(c, 1060, 430, 1170, 476, 18, 0xFFFFFF)
    p = skia.Path(); p.moveTo(730, 476); p.quadTo(820, 420, 900, 452); p.quadTo(980, 480, 1050, 446)
    p.lineTo(1060, 476); p.close()
    c.drawPath(p, paint(0xB5523B))
    for k in range(4):
        c.drawLine(760 + k * 75, 470, 790 + k * 75, 446 - (k % 2) * 8, paint(0xF3E6CC, stroke=8))
    rrect(c, 600, 500, 680, 520, 4, 0x9C7A52)                    # tabouret et gobelet
    c.drawLine(612, 520, 612, 570, paint(0x8D6440, stroke=8)); c.drawLine(668, 520, 668, 570, paint(0x8D6440, stroke=8))
    poly(c, [(624, 500), (656, 500), (650, 456), (630, 456)], 0xC2703F)
    if light > 0:
        glow(c, 900, 480, 330, 0xFFE9B8, a=150 * light)


def porte_malade(c, t, d, m):
    old_bedroom(c, t, light=0.0, door=ease(clamp01((t - 0.5) / 2.5)))


ARABE_MALADE = 'لَا بَأْسَ، طَهُورٌ إِنْ شَاءَ اللَّهُ'


def parole(c, a, y=200, size=64, small=False):
    if a <= 0:
        return
    h = 250 if not small else 150
    rrect(c, 140, y - 90, W - 140, y - 90 + h, 24, PRAT, a=int(225 * a))
    word(c, ARABE_MALADE, W / 2, y + (0 if not small else -10), size, 0xFFFFFF, a=int(255 * a))
    label(c, "La ba's, tahourun in cha Allah", W / 2, y + (62 if not small else 40), 34 if not small else 26, 0xF3E6CC, a=a)
    if not small:
        label(c, "ce n'est pas grave, c'est une purification, si Allah le veut", W / 2, y + 112, 26, 0xDDEFEA, a=a)


def la_bas(c, t, d, m):
    old_bedroom(c, t, light=0.4 + 0.6 * ease(clamp01(t / 3)), door=1.0)
    a = ap(t, m, '05')
    parole(c, a, y=300)


def fruit(c, kind, x, y, a=255):
    if kind == 0:
        date_fruit(c, 0, x, y, 0.3)
    elif kind == 1:
        c.drawCircle(x, y, 14, paint(0xD9534F, a)); c.drawRect(skia.Rect(x - 3, y - 20, x + 3, y - 12), paint(0xA33A36, a))
    elif kind == 2:
        for k in range(6):
            c.drawCircle(x - 8 + (k % 3) * 8, y - 8 + (k // 3) * 9 + (k % 3 == 1) * 3, 6, paint(0x7A58B5, a))
    else:
        c.drawOval(skia.Rect(x - 13, y - 15, x + 13, y + 15), paint(0x8E6CC8, a))


def path_pts():
    pts = []
    for k in range(13):                     # l'aller, en haut
        u = k / 12
        pts.append((lerp(250, 1030, u), 430 - 60 * math.sin(u * math.pi)))
    for k in range(13):                     # le retour, en bas
        u = k / 12
        pts.append((lerp(1030, 250, u), 520 + 60 * math.sin(u * math.pi)))
    return pts


def chemin(c, t, prog=1.0, arrows=0.0):
    vgrad(c, 0xD8EEF5, 0xF5FAF7, 0, 400)
    c.drawRect(skia.Rect(0, 360, W, H), paint(0xBFD9A4))
    pts = path_pts()
    pth = skia.Path(); pth.moveTo(*pts[0])
    for p in pts[1:]:
        pth.lineTo(*p)
    pth.close()
    c.drawPath(pth, paint(0xEAD7AE, stroke=44))
    # porte verte (chez toi) et porte bleue (chez le malade)
    for x, col, txt in ((170, 0x2F7D5B, 'chez toi'), (1110, 0x4C7BD0, 'chez le malade')):
        rrect(c, x - 60, 330, x + 60, 360, 6, 0xEADBC0)
        rrect(c, x - 50, 360, x + 50, 560, 30, col)
        c.drawCircle(x + 30, 470, 6, paint(0xF2C14E))
        label(c, txt, x, 620, 28, INK)
    n = int(len(pts) * prog)
    for k, (x, y) in enumerate(pts[:n]):
        a = int(255 * clamp01((len(pts) * prog - k)))
        glow(c, x, y, 26, 0xFFE08A, a=120)
        fruit(c, k % 4, x, y, a)
    if arrows > 0:
        for y, txt, d in ((330, "l'aller", 1), (650, 'le retour', -1)):
            label(c, txt, 640, y, 34, 0x6A4A20, a=arrows)
            x0, x1 = 640 - 150 * d, 640 + 150 * d
            yy = y + 18
            c.drawLine(x0, yy, x1, yy, paint(0x6A4A20, int(255 * arrows), stroke=4))
            poly(c, [(x1, yy), (x1 - 16 * d, yy - 10), (x1 - 16 * d, yy + 10)], 0x6A4A20, int(255 * arrows))


def cueillette(c, t, d, m):
    s, e = m['09'][0], m['10'][1]
    chemin(c, t, prog=clamp01((t - s) / (e - s)))
    tag(c, 'Sahih Muslim 2568', 640, 210, 30, a=ap(t, m, '09'))


def aller_retour(c, t, d, m):
    chemin(c, t, prog=1.0, arrows=ease(clamp01((t - 0.4) / 0.8)))


def classe_retour(c, t, d, m):
    classroom(c, t)


def phone(c, x, y, s=1.0, on=0.0):
    c.save(); c.translate(x, y); c.scale(s, s)
    rrect(c, -40, -76, 40, 76, 12, 0x1F1F24)
    rrect(c, -32, -62, 32, 58, 6, mix(0x2C2C34, 0xCFF2D6, on))
    c.drawCircle(0, 66, 4, paint(0x555555))
    c.restore()


def card(c, x, y, s=1.0, standing=False):
    c.save(); c.translate(x, y); c.scale(s, s)
    rrect(c, -70, -50, 70, 50, 6, 0xFFFFFF)
    rrect(c, -70, -50, 70, 50, 6, 0xD8CFC0, stroke=3)
    c.drawCircle(-30, -10, 16, paint(0xF2C14E))                       # un soleil dessiné
    for k in range(8):
        a = math.radians(k * 45)
        c.drawLine(-30 + math.cos(a) * 20, -10 + math.sin(a) * 20, -30 + math.cos(a) * 28, -10 + math.sin(a) * 28,
                   paint(0xF2C14E, stroke=3))
    p = skia.Path(); p.moveTo(10, 30); p.quadTo(30, -10, 50, 30); c.drawPath(p, paint(0x5E9B57, stroke=4))
    c.drawCircle(30, -20, 10, paint(0xE8705F))
    c.restore()


def table_objets(c, t, d, m):
    vgrad(c, 0xFFF6E6, 0xFBEBD0, 0, 470)
    c.drawRect(skia.Rect(0, 470, W, H), paint(0xE9D6B8))
    rrect(c, 160, 420, 1120, 450, 10, 0xB5804D)
    c.drawRect(skia.Rect(200, 450, 220, 640), paint(0x8D6440)); c.drawRect(skia.Rect(1060, 450, 1080, 640), paint(0x8D6440))
    items = [(330, 0.3), (640, 2.0), (950, None)]
    s14, s15 = m['14'][0], m['15'][0]
    for k, (x, _) in enumerate(items):
        t0 = s14 + 0.3 if k == 0 else (s14 + 2.2 if k == 1 else s15 + 0.3)
        a = ease(clamp01((t - t0) / 0.6))
        glow(c, x, 360, 130, 0xFFE9B8, a=160 * a)
        if k == 0:
            keys_papa(c, x, 390, 1.4)
        elif k == 1:
            c.save(); c.translate(x, 380); c.rotate(-90); phone(c, 0, 0, 0.8, on=a); c.restore()
        else:
            card(c, x, 370, 1.3)
            for j, col in enumerate((0xE8705F, 0x4C7BD0, 0x5E9B57)):
                rrect(c, x - 60 + j * 44, 430, x - 52 + j * 44, 470, 3, col)


def chambre_copain(c, t, d, m):
    vgrad(c, 0xEAF3FA, 0xDCE9F3, 0, 480)
    c.drawRect(skia.Rect(0, 480, W, H), paint(0xC9D6E2))
    rrect(c, 960, 90, 1180, 300, 8, 0xFFFFFF)
    vgrad(c, 0xCFEAF6, 0xF3FAFD, 102, 288, 972, 1168)
    # le lit d'enfant vide, couverture bleu ciel à étoiles
    rrect(c, 380, 470, 940, 520, 10, 0xF2F2F2)
    rrect(c, 380, 330, 410, 560, 6, 0xE0E0E0)
    rrect(c, 420, 410, 540, 466, 20, 0xFFFFFF)
    p = skia.Path(); p.moveTo(560, 470); p.quadTo(700, 430, 930, 454); p.lineTo(930, 500); p.lineTo(560, 500); p.close()
    c.drawPath(p, paint(0xAED6F1))
    for k in range(5):
        x = 600 + k * 70
        c.drawCircle(x, 476 - (k % 2) * 8, 7, paint(0xF2C14E))
    # table de nuit : verre d'eau, carte debout, téléphone
    rrect(c, 180, 450, 340, 470, 4, 0xC9A27A)
    c.drawRect(skia.Rect(190, 470, 330, 600), paint(0xB98C5E))
    rrect(c, 200, 380, 236, 450, 6, 0xDDF1FA); c.drawRect(skia.Rect(204, 400, 232, 446), paint(0xA9DDF2))
    card(c, 290, 400, 0.6)
    on = 0.5 + 0.5 * math.sin(t * 4) if ap(t, m, '16') > 0 else 0.0
    c.save(); c.translate(300, 460); c.rotate(90); phone(c, 0, 0, 0.35, on=on); c.restore()
    parole(c, ap(t, m, '16'), y=170, size=44, small=True)


def fig_lit(c, t):
    old_bedroom(c, t, light=0.5, door=1.0)
    rrect(c, 0, 0, W, 300, 0, 0xFFF1D6, a=200)
    word(c, 'لَا بَأْسَ', 640, 400, 70, PRAT)


def plan_malade(film):
    return [
        ('01_classe', sit_classe, ['01'], 0.8, 0.6, dict(top=True)),
        ('02_porte', porte_malade, ['02', '03', '04'], 0.6, 2.4, dict(top=False)),
        ('03_parole', la_bas, ['05', '06', '07'], 0.6, 1.0, dict(top=False)),
        ('04_cueillette', cueillette, ['08', '09', '10'], 0.6, 0.6, dict(top=True)),
        still('05_aller_retour', aller_retour, ['11'], 0.3, 1.0, top=True),
        ('06_classe', classe_retour, ['12', '13'], 0.6, 0.6, dict(top=True)),
        ('07_objets', table_objets, ['14', '15'], 0.6, 1.0, dict(top=True)),
        ('08_copain', chambre_copain, ['16', '17'], 0.6, 1.2, dict(top=False)),
        ('09_question', lambda c, t, d, m: question_card(c, t, ['Pourquoi le Prophète ﷺ disait-il', '« la ba\'s » au malade ?'],
                                                         fig_lit_q), ['18'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


def fig_lit_q(c, t):
    c.save(); c.translate(0, 120); c.scale(1, 1)
    rrect(c, 420, 400, 860, 440, 10, 0x9C7A52)
    rrect(c, 760, 366, 850, 402, 16, 0xFFFFFF)
    p = skia.Path(); p.moveTo(430, 402); p.quadTo(560, 360, 750, 392); p.lineTo(750, 404); p.lineTo(430, 404); p.close()
    c.drawPath(p, paint(0xB5523B))
    poly(c, [(330, 440), (370, 440), (364, 390), (336, 390)], 0xC2703F)
    c.restore()
    word(c, 'لَا بَأْسَ', 640, 400, 80, PRAT)


# ======================= La graine qui s'ouvre =======================
def bean(c, x, y, s=1.0, split=0.0):
    c.save(); c.translate(x, y); c.scale(s, s)
    c.drawOval(skia.Rect(-28, -18, 28, 18), paint(0xE8DCC4))
    c.drawOval(skia.Rect(-28, -18, 28, 18), paint(0xC9B48F, stroke=3))
    c.drawOval(skia.Rect(-6, -4, 6, 4), paint(0xB59C70))
    if split > 0:
        c.drawLine(-20, -10, 20 * split - 20 + 20 * split, -10 - 4 * split, paint(0x8A7650, stroke=3))
    c.restore()


def pebble(c, x, y, s=1.0):
    c.save(); c.translate(x, y); c.scale(s, s)
    c.drawOval(skia.Rect(-28, -17, 28, 17), paint(0x9A9A9A))
    c.drawOval(skia.Rect(-14, -10, 0, -2), paint(0xB4B4B4))
    c.restore()


def cuisine_graine(c, t, d, m):
    vgrad(c, 0xFFF6E6, 0xFBEBD0, 0, 470)
    c.drawRect(skia.Rect(0, 470, W, H), paint(0xE9D6B8))
    rrect(c, 980, 120, 1180, 520, 6, 0xF8E3C2)                 # la porte de la cuisine
    apron(c, 1080, 170, 0.9)
    rrect(c, 160, 440, 900, 470, 10, 0xC9A27A)
    c.drawRect(skia.Rect(200, 470, 220, 650), paint(0xA67C52)); c.drawRect(skia.Rect(840, 470, 860, 650), paint(0xA67C52))
    bean(c, 470, 420, 2.0)
    pebble(c, 600, 420, 2.0)
    label(c, 'la graine', 470, 380, 28, 0x6A4A20, a=ease(clamp01((t - 1.5) / 0.6)))
    label(c, 'le caillou', 600, 380, 28, 0x6A4A20, a=ease(clamp01((t - 2.2) / 0.6)))


def soucoupe(c, t, d, m):
    vgrad(c, 0xE3F4DF, 0xF2FAF0)
    c.drawOval(skia.Rect(440, 440, 840, 540), paint(0xFFFFFF))
    c.drawOval(skia.Rect(500, 460, 780, 520), paint(0xF1F1F1))
    bean(c, 640, 470, 3.0)


def jar(c, x, y, s=1.0, grow=0.0, seed_split=0.0, cotton=True):
    c.save(); c.translate(x, y); c.scale(s, s)
    rrect(c, -90, -150, 90, 40, 24, 0xE8F4F8, a=200)
    if cotton:
        for k in range(7):
            c.drawCircle(-66 + k * 22, -4 + (k % 2) * 6, 22, paint(0xFFFFFF))
    # racine
    if grow > 0:
        r = clamp01(grow / 0.5)
        p = skia.Path(); p.moveTo(0, -24); p.quadTo(14, 10 * r, -6, 30 * r)
        c.drawPath(p, paint(0xFBFAF5, stroke=5))
        c.drawPath(p, paint(0xDAD3C0, stroke=1))
    # tige et feuilles
    if grow > 0.45:
        g = clamp01((grow - 0.45) / 0.55)
        top = -30 - 220 * g
        p = skia.Path(); p.moveTo(0, -30); p.cubicTo(-14, -80 * g, 16, top + 40, 0, top)
        c.drawPath(p, paint(0x7BC86C, stroke=8))
        if g > 0.6:
            lf = (g - 0.6) / 0.4
            for sgn in (-1, 1):
                c.save(); c.translate(0, top); c.rotate(sgn * 40)
                c.drawOval(skia.Rect(sgn * 4 - (22 if sgn < 0 else 0) * lf, -12 * lf,
                                     sgn * 4 + (22 if sgn > 0 else 0) * lf, 12 * lf), paint(0x5DB44E))
                c.restore()
    bean(c, 0, -24, 1.0, split=seed_split)
    c.restore()


def window_sill(c, t, night=0.0):
    vgrad(c, mix(0xCFEAF6, 0x1F2E5C, night), mix(0xF3FAFD, 0x34497A, night), 60, 470, 300, 980)
    c.drawRect(skia.Rect(290, 50, 990, 64), paint(0xFFFFFF)); c.drawRect(skia.Rect(290, 470, 990, 480), paint(0xFFFFFF))
    c.drawRect(skia.Rect(290, 50, 304, 480), paint(0xFFFFFF)); c.drawRect(skia.Rect(976, 50, 990, 480), paint(0xFFFFFF))
    c.drawRect(skia.Rect(0, 0, 290, H), paint(0xF4EBDD)); c.drawRect(skia.Rect(990, 0, W, H), paint(0xF4EBDD))
    c.drawRect(skia.Rect(0, 0, W, 50), paint(0xF4EBDD))
    rrect(c, 240, 480, 1040, 520, 8, 0xEFE3CF)
    c.drawRect(skia.Rect(0, 520, W, H), paint(0xE8D9C0))


def watering_can(c, x, y, s=1.0):
    c.save(); c.translate(x, y); c.scale(s, s)
    rrect(c, -50, -60, 50, 30, 14, 0x2F7D5B)
    p = skia.Path(); p.moveTo(-50, -40); p.lineTo(-110, -90); p.lineTo(-100, -100); p.lineTo(-40, -55)
    c.drawPath(p, paint(0x2F7D5B))
    p = skia.Path(); p.addArc(skia.Rect(-30, -110, 50, -30), 180, 180); c.drawPath(p, paint(0x2F7D5B, stroke=8))
    c.restore()


def clay_pot(c, x, y, s=1.0):
    c.save(); c.translate(x, y); c.scale(s, s)
    poly(c, [(-60, -70), (60, -70), (46, 30), (-46, 30)], 0xC2703F)
    rrect(c, -68, -84, 68, -62, 6, 0xB0612F)
    c.drawOval(skia.Rect(-58, -86, 58, -70), paint(0x6B4A2E))
    c.restore()


def bocal(c, t, d, m):
    window_sill(c, t)
    jar(c, 560, 470, 1.0)
    clay_pot(c, 800, 480, 1.0)
    watering_can(c, 380, 470, 0.9)
    a = ap(t, m, '06')
    if a > 0:
        for k in range(3):
            u = ((t - m['06'][0] - 1.0 - k * 0.5) % 2.5) / 0.8
            if 0 <= u <= 1 and t < m['06'][1] + 0.5:
                c.drawCircle(lerp(290, 545, u), lerp(390, 450, u), 7, paint(0x7CC4E4))


def croissance(c, t, d, m):
    days = clamp01(t / (d - 1.0)) * 5
    night = 0.5 - 0.5 * math.cos(days * 2 * math.pi) if days < 5 else 0.0
    window_sill(c, t, night=night * 0.85)
    c.save(); c.clipRect(skia.Rect(304, 64, 976, 470))
    ang = days * 2 * math.pi
    sx, sy = 640 + 300 * math.sin(ang), 400 - 260 * abs(math.cos(ang / 2))
    if night < 0.5:
        c.drawCircle(sx, sy, 40, paint(0xFFE08A, int(255 * (1 - night * 2))))
    else:
        c.drawCircle(sx, sy, 30, paint(0xF7E39A, int(255 * (night * 2 - 1))))
        c.drawCircle(sx + 12, sy - 8, 26, paint(mix(0x1F2E5C, 0x34497A, 0.5), int(255 * (night * 2 - 1))))
    c.restore()
    grow = clamp01((days - 0.6) / 4.2)
    jar(c, 640, 470, 1.4, grow=grow, seed_split=clamp01(days / 0.8))
    jour = min(5, int(days) + 1)
    tag(c, f'Jour {jour}', 640, 110, 34, color=CREA)


def pousse_question(c, t, d, m):
    window_sill(c, t)
    watering_can(c, 380, 470, 0.9)
    apron(c, 1120, 140, 0.8)
    jar(c, 640, 470, 1.2, grow=1.0, seed_split=1.0)
    a = ap(t, m, '11')
    if a > 0:
        label(c, '?', 820, 300 - 6 * math.sin(t * 3), 120, CREA, a=a)


def date_pit(c, x, y, s=1.0):
    c.save(); c.translate(x, y); c.scale(s, s)
    c.drawOval(skia.Rect(-14, -36, 14, 36), paint(0x8A5A33))
    c.drawLine(0, -30, 0, 30, paint(0x5E3A1E, stroke=3))
    c.restore()


def coran_graine(c, t, d, m):
    vgrad(c, 0xF6EEDC, 0xEFE2C6, 0, 500)
    c.drawRect(skia.Rect(0, 500, W, H), paint(0xD9C3A0))
    quran_stand(c, 640, 330, 1.0)
    tag(c, "Sourate al-An'am (6), verset 95", 640, 210, 32, a=ease(clamp01((t - 0.6) / 0.6)))
    rrect(c, 340, 470, 940, 600, 20, 0xFFFFFF)
    bean(c, 470, 540, 1.8)
    a = ap(t, m, '14')
    date_pit(c, 720, 540, 1.2)
    date_fruit(c, 0, 830, 540, 0.7)
    label(c, 'la graine', 470, 640, 28, 0x6A4A20)
    label(c, 'le noyau', 760, 640, 28, 0x6A4A20, a=max(a, 0.0) if '14' in m else 1.0)


def cycle(c, t, d, m):
    vgrad(c, *CREA_BG)
    pos = [(640, 290), (950, 460), (640, 630), (330, 460)]
    for k, (x, y) in enumerate(pos):
        a = ease(clamp01((t - 0.4 - k * 0.9) / 0.6))
        if a <= 0:
            continue
        rrect(c, x - 110, y - 72, x + 110, y + 72, 22, 0xFFFFFF, a=int(255 * a))
        c.save(); c.translate(x, y)
        if k == 0:
            bean(c, 0, 10, 1.6)
        elif k == 1:
            jar(c, 0, 50, 0.32, grow=1.0, seed_split=1.0, cotton=False)
        elif k == 2:
            c.drawLine(0, 55, 0, -50, paint(0x5DB44E, stroke=6))
            for sgn in (-1, 1):
                c.drawOval(skia.Rect(sgn * 22 - 20, -10, sgn * 22 + 20, 6), paint(0x5DB44E))
            c.drawCircle(-14, -52, 9, paint(0xFFFFFF)); c.drawCircle(-14, -52, 9, paint(0xDDDDDD, stroke=2))
            c.drawCircle(14, -40, 9, paint(0xFFFFFF)); c.drawCircle(14, -40, 9, paint(0xDDDDDD, stroke=2))
            c.drawOval(skia.Rect(8, 16, 68, 30), paint(0x7BC86C))
        else:
            c.drawOval(skia.Rect(-80, -18, 80, 18), paint(0x7BC86C))
            for j in range(4):
                bean(c, -48 + j * 32, 0, 0.5)
        c.restore()
    for k in range(4):
        a = ease(clamp01((t - 1.0 - k * 0.9) / 0.6))
        if a <= 0:
            continue
        x0, y0 = pos[k]; x1, y1 = pos[(k + 1) % 4]
        mx, my = (x0 + x1) / 2, (y0 + y1) / 2
        ox, oy = (mx - 640) * 0.35, (my - 460) * 0.35
        p = skia.Path(); p.moveTo(lerp(x0, mx, 0.5) + ox * 0.5, lerp(y0, my, 0.5) + oy * 0.5)
        p.quadTo(mx + ox, my + oy, lerp(mx, x1, 0.5) + ox * 0.5, lerp(my, y1, 0.5) + oy * 0.5)
        c.drawPath(p, paint(CREA, int(255 * a), stroke=6))


def tree(c, x, y, s=1.0, fruits=False, flowers=False, small=False):
    c.save(); c.translate(x, y); c.scale(s, s)
    rrect(c, -14, -110, 14, 0, 6, 0x8D6440)
    for dx, dy, r in ((0, -170, 80), (-60, -130, 56), (60, -130, 56)):
        c.drawCircle(dx, dy, r, paint(0x3F7D4A))
    if flowers:
        for k in range(7):
            c.drawCircle(-50 + (k * 37) % 100, -190 + (k * 23) % 90, 7, paint(0xF6B3C8))
    if fruits:
        for k in range(6):
            c.drawCircle(-50 + (k * 41) % 100, -180 + (k * 29) % 90, 9, paint(0xE8705F))
    c.restore()


def chemin_arbres(c, t, d, m):
    vgrad(c, 0xD8EEF5, 0xF5FAF7, 0, 420)
    c.drawRect(skia.Rect(0, 420, W, H), paint(0xBFD9A4))
    k = ease(clamp01((t - m['18'][0]) / 1.2)) if '18' in m else 0.0
    if k < 1:
        a = 1 - k
        c.saveLayerAlpha(None, int(255 * a))
        tree(c, 640, 600, 2.0)
        c.drawOval(skia.Rect(620, 626, 660, 648), paint(0xE8DCC4, 140))
        c.restore()
    if k > 0:
        c.saveLayerAlpha(None, int(255 * k))
        c.drawRect(skia.Rect(80, 560, 1200, 600), paint(0xEAD7AE))
        xs = [180, 410, 640, 870, 1100]
        bean(c, xs[0], 560, 1.6)
        c.drawLine(xs[1], 560, xs[1], 500, paint(0x5DB44E, stroke=6))
        c.drawOval(skia.Rect(xs[1] - 26, 490, xs[1], 506), paint(0x5DB44E))
        c.drawOval(skia.Rect(xs[1], 490, xs[1] + 26, 506), paint(0x5DB44E))
        tree(c, xs[2], 570, 0.55)
        tree(c, xs[3], 570, 0.75, flowers=True)
        tree(c, xs[4], 570, 0.9, fruits=True)
        g = 0.5 + 0.5 * math.sin(t * 4)
        glow(c, xs[0], 560, 70, 0xFFE08A, a=200 * g * k)
        c.restore()


def carnet(c, t, d, m):
    window_sill(c, t)
    watering_can(c, 380, 470, 0.9)
    jar(c, 640, 470, 1.2, grow=1.0, seed_split=1.0)
    rrect(c, 800, 380, 1080, 470, 6, 0xFFFFFF)
    c.drawLine(940, 380, 940, 470, paint(0xD8CFC0, stroke=3))
    for j, g in enumerate((0.0, 0.3, 0.7)):
        cx = 840 + j * 90 if j < 2 else 1030
        c.save(); c.translate(cx, 450); c.scale(0.22, 0.22)
        jar(c, 0, 0, 1.0, grow=g, seed_split=1.0 if g else 0.0, cotton=False)
        c.restore()


def fig_graine(c, t):
    jar(c, 640, 600, 1.1, grow=0.75, seed_split=1.0)


def plan_graine(film):
    R = lambda c, t, d, m: refrain(c, t, "C'est Allah qui ouvre la graine.", color=0x2E6B2A, bg=CREA_BG)
    return [
        ('01_cuisine', cuisine_graine, ['01'], 0.8, 0.6, dict(top=True)),
        ('02_soucoupe', soucoupe, ['02', '03', '04', '05'], 0.6, 0.8, dict(top=True)),
        ('03_bocal', bocal, ['06', '07'], 0.6, 2.4, dict(top=True)),
        ('04_pousse', croissance, ['08', '09', '10'], 0.4, 2.0, dict(top=False)),
        ('05_question', pousse_question, ['11', '12'], 0.5, 0.8, dict(top=True)),
        ('06_coran', coran_graine, ['13', '14'], 0.6, 0.8, dict(top=True)),
        ('07_cycle', cycle, ['15', '16'], 0.6, 1.0, dict(top=True)),
        ('08_chemin', chemin_arbres, ['17', '18'], 0.6, 1.4, dict(top=True)),
        ('09_carnet', carnet, ['19', '20'], 0.5, 0.6, dict(top=True)),
        ('10_retenir', R, ['21'], 0.5, 1.8, dict(no_caption=True)),
        ('11_question', lambda c, t, d, m: question_card(c, t, ['Tu arroses ta graine,', 'et le soleil la chauffe.', 'Mais qui ouvre la graine ?'],
                                                         fig_graine), ['22'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= ال : les lettres lunaires =======================
NUIT = 0x1F2E5C
LUNE = 0xF7E39A
QAMAR = 'الْقَمَر'


def crescent(c, x, y, r=70, a=255, bg=None):
    glow(c, x, y, r * 2.4, 0xF7E39A, a=60 * a / 255)
    c.drawCircle(x, y, r, paint(LUNE if bg is None else 0xE9B949, a))
    c.drawCircle(x + r * 0.42, y - r * 0.22, r * 0.86, paint(bg if bg is not None else NUIT, a))


def night(c, t, moon=(980, 150)):
    vgrad(c, NUIT, 0x2B3F75)
    stars(c, t, n=50, seed=3, ymax=600)
    if moon:
        crescent(c, *moon)


def al_colors(text, color, al_color=ORANGE):
    """Les deux premiers groupes (ا et لْ) en couleur."""
    return {0: al_color, 1: al_color, 2: al_color}


def page_mots(c, t, d, m):
    vgrad(c, 0xF6EEDC, 0xEFE2C6)
    fauteuil_papi(c, t, x=-60, y=600)
    rrect(c, 420, 150, 1000, 680, 16, 0xFFFDF5)
    rrect(c, 420, 150, 1000, 680, 16, 0xD8CFC0, stroke=4)
    for k, w in enumerate(['الْحَمْدُ', 'الْفَلَق', 'الْعَصْر', 'الْفِيل']):
        a = ease(clamp01((t - 1.0 - k * 0.8) / 0.5))
        cols = {0: mix(INK, ORANGE, a), 1: mix(INK, ORANGE, a), 2: mix(INK, ORANGE, a)}
        word(c, w, 710, 270 + k * 112, 84, INK, colors=cols)
    label(c, '?', 1110, 420 - 8 * math.sin(t * 3), 110, ORANGE, a=ap(t, m, '01', 2.0))


def qamar(c, t, d, m):
    night(c, t)
    word(c, 'قَمَر', 640, 430, 150, 0xFFFFFF, a=int(255 * ease(clamp01((t - 0.5) / 0.6))))
    label(c, 'qamar · une lune', 640, 540, 40, 0xF3E6CC, a=ap(t, m, '02', 0.8))


def al_arrive(c, t, d, m):
    night(c, t)
    k = ease(clamp01((t - m['03'][0] - 0.4) / 2.0))
    sh = lambda cl: (1 - k) * 380 if cl < 3 else 0
    cols = lambda cl: (ORANGE if k > 0.02 else None) if cl < 3 else 0xFFFFFF
    from v_arabe_compter import glyphs
    from v_lettres import shape
    w = shape(QAMAR, 150)[1]
    glyphs(c, QAMAR, 640 - w / 2, 430, 150, cols, shift=sh)
    if ap(t, m, '04') > 0:
        label(c, 'al-qamar ?', 640, 560, 40, 0xF3E6CC, a=ap(t, m, '05'))


def loupe(c, t, d, m):
    night(c, t)
    size = 190
    w = word(c, QAMAR, 640, 460, size, 0xFFFFFF, colors={1: ORANGE, 2: ORANGE} if ap(t, m, '07') > 0 else {})
    box = cluster_box(QAMAR, size, 1)
    a6 = ap(t, m, '06'); a7 = ap(t, m, '07')
    if box and a6 > 0:
        x0 = 640 - w / 2
        cx, cy = x0 + (box[0] + box[1]) / 2, 460 + (box[2] + box[3]) / 2
        c.drawCircle(cx, cy, 90, paint(ORANGE, int(255 * a6 * (1 - a7)), stroke=10))
    if a6 > 0:
        rrect(c, 110, 300, 330, 520, 20, CREME, a=int(255 * a6))
        word(c, 'قُلْ', 220, 450, 110, INK6, a=int(255 * a6), colors={1: ORANGE, 2: ORANGE})
    if a7 > 0:
        txt_al, txt_rest = 'al', '-qamar'
        size_l = 64
        wa, wr = measure(txt_al, size_l, TF_TITLE), measure(txt_rest, size_l, TF_TITLE)
        x = 640 - (wa + wr) / 2
        draw_text(c, txt_al, x, 640, size_l, ORANGE, tf=TF_TITLE, a=int(255 * a7))
        draw_text(c, txt_rest, x + wa, 640, size_l, 0xFFFFFF, tf=TF_TITLE, a=int(255 * a7))
        for j in range(5):
            hgt = 8 + 10 * abs(math.sin(t * 6 + j))
            c.drawLine(x + 6 + j * 12, 668 - hgt / 2, x + 6 + j * 12, 668 + hgt / 2, paint(ORANGE, int(255 * a7), stroke=5))


def le_la(c, t, d, m):
    night(c, t)
    word(c, QAMAR, 640, 400, 160, 0xFFFFFF, colors={0: ORANGE, 1: ORANGE, 2: ORANGE})
    tag(c, 'ال = le, la', 640, 540, 38, a=ease(clamp01((t - 0.8) / 0.6)))
    tag(c, 'al-qamar = la lune', 640, 620, 38, a=ease(clamp01((t - 2.2) / 0.6)))


def deux_cartes(c, t, d, m):
    peach(c)
    a9, a10 = ap(t, m, '09'), ap(t, m, '10')
    for x, a, w, txt in ((880, a9, 'الْحَمْدُ', 'al-hamdou'), (400, a10, 'الْفِيل', "al-fil · l'éléphant")):
        if a <= 0:
            continue
        rrect(c, x - 200, 200, x + 200, 640, 26, 0xFFFFFF, a=int(255 * a))
        word(c, w, x, 520, 96, INK6, a=int(255 * a), colors={0: ORANGE, 1: ORANGE, 2: ORANGE})
        label(c, txt, x, 600, 32, 0x9A4A0B, a=a)
    if a9 > 0:
        c.save(); c.translate(880, 340)
        poly(c, [(-110, 20), (0, 40), (0, -50), (-100, -60)], 0x2F7D5B)
        poly(c, [(110, 20), (0, 40), (0, -50), (100, -60)], 0x2F7D5B)
        poly(c, [(-100, 10), (-4, 28), (-4, -44), (-92, -52)], 0xFFFDF5)
        poly(c, [(100, 10), (4, 28), (4, -44), (92, -52)], 0xFFFDF5)
        c.restore()
        label(c, 'al-Fatiha', 880, 250, 26, 0x2F7D5B, a=a9)
    if a10 > 0:
        c.save(); c.translate(400, 360); elephant(c, t, 1.3); c.restore()


TROIS = [('الْقَمَر', 'ق'), ('الْحَمْدُ', 'ح'), ('الْفِيل', 'ف')]


def lettre_apres(c, t, d, m):
    """Chaque mot reste à sa place : ال en orange, la lettre juste après en vert DANS le mot (12),
    puis (13) une pastille verte avec cette lettre à côté du mot. Rien ne se superpose."""
    peach(c)
    a11, a12, a13 = ap(t, m, '11'), ap(t, m, '12'), ap(t, m, '13')
    for k, (w, l) in enumerate(TROIS):
        y = 270 + k * 165
        size = 120
        cols = {0: ORANGE, 1: ORANGE, 2: ORANGE}
        if a12 > 0 or a11 > 0.5:
            cols.update({3: mix(INK6, 0x26A05E, a12), 4: mix(INK6, 0x26A05E, a12)})
        ww = word(c, w, 560, y, size, INK6, colors=cols)
        if a13 > 0:   # la pastille, à gauche du mot, sans rien recouvrir
            px = 560 - ww / 2 - 130
            c.drawCircle(px, y - 40, 56, paint(0xFFFFFF, int(255 * a13)))
            c.drawCircle(px, y - 40, 56, paint(0x26A05E, int(255 * a13), stroke=6))
            word(c, l, px, y - 10, 80, 0x26A05E, a=int(255 * a13))


def lunaires(c, t, d, m):
    night(c, t, moon=None)
    crescent(c, 640, 360, 90)
    for k, l in enumerate(['ق', 'ح', 'ف']):
        ang = t * 0.4 + k * 2 * math.pi / 3
        x, y = 640 + 240 * math.cos(ang), 360 + 160 * math.sin(ang)
        glow(c, x, y - 30, 70, 0xFFFFFF, a=60)
        word(c, l, x, y, 90, 0xFFFFFF)
    tag(c, 'les lettres lunaires', 640, 620, 38, a=ease(clamp01((t - 0.6) / 0.6)))
    a = ap(t, m, '15')
    if a > 0:
        c.save(); c.translate(1100, 580)
        rrect(c, -80, -50, 80, 50, 8, 0x9C7A52, a=int(255 * a))
        rrect(c, -86, -62, 86, -40, 6, 0x8D6440, a=int(255 * a))
        c.restore()
        label(c, '?', 1100, 600, 60, 0xFFF6E0, a=a)


def retenir_al(c, t, d, m):
    refrain(c, t, "J'entends le ل : al-qamar !", color=0x9A4A0B, bg=(PECHE, 0xFFF8F1), arabic=None)
    crescent(c, 640, 130, 50, bg=0xFFEBDB)
    word(c, QAMAR, 640, 560, 110, INK6, colors={1: ORANGE, 2: ORANGE},
         a=int(255 * ease(clamp01((t - 1.6) / 0.6))))


def fig_bayt(c, t):
    word(c, 'الْبَيْت', 640, 440, 150, INK)
    c.save(); c.translate(640, 590); c.scale(0.9, 0.9); house(c, t); c.restore()


def plan_lunaire(film):
    return [
        ('01_page', page_mots, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_qamar', qamar, ['02'], 0.6, 0.6, dict(top=True)),
        still('03_al', al_arrive, ['03', '04', '05'], 0.3, 2.4, top=True),
        ('04_loupe', loupe, ['06', '07'], 0.6, 1.0, dict(top=True)),
        ('05_le_la', le_la, ['08'], 0.6, 0.8, dict(top=True)),
        ('06_cartes', deux_cartes, ['09', '10'], 0.6, 0.8, dict(top=True)),
        ('07_apres', lettre_apres, ['11', '12', '13'], 0.6, 1.6, dict(top=True)),
        ('08_lunaires', lunaires, ['14', '15'], 0.6, 1.0, dict(top=True)),
        ('09_retenir', retenir_al, ['16'], 0.6, 2.0, dict(no_caption=True)),
        ('10_question', lambda c, t, d, m: question_card(c, t, ['À toi de lire, sans aide :', 'comment se lit ce mot ?'],
                                                         fig_bayt), ['17'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


PLANS = {'bon-caractere-promesse': plan_promesse, 'pratique-visiter-malade': plan_malade,
         'creation-graine-s-ouvre': plan_graine, 'arabe-al-lunaire': plan_lunaire}

if __name__ == '__main__':
    video = sys.argv[1]
    film = Film(video)
    scenes = film.build(PLANS[video](film))
    if sys.argv[2] == 'frames':
        from kit import save_png
        os.makedirs('/tmp/vid/frames', exist_ok=True)
        for s in scenes:
            for f in (0.35, 0.9):
                save_png(s, s.duration * f, f'/tmp/vid/frames/{video}_{s.name}_{f}.png')
        print(round(sum(s.duration for s in scenes), 1), 's')
    else:
        film.render(f'/tmp/vid/out_{video}', f'/tmp/vid/{video}.mp4')
