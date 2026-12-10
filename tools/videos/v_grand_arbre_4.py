"""Le niveau 6 (le grand arbre), série 2 — 4 vidéos d'après docs/storyboards/<id>.md :
Dis du bien ou tais-toi, ال : les lettres solaires, Le tanwin, Je lis al-Ikhlas sans aide.
Usage : python3 v_grand_arbre_4.py <id de la leçon> [frames|render]

Règle absolue : aucun personnage. Ni prophète, ni compagnon, ni personne de l'histoire, ni l'enfant,
ni sa famille : pas de visage, pas de main, pas de doigt, pas de silhouette, pas d'ombre. On voit des
décors, des objets, des oiseaux, la lumière, les lettres et les mots. Ce qui « montre » un mot du
mushaf est un anneau doré, jamais un doigt. Le texte du mushaf vient de assets/quran/<n>.json, jamais
retapé : les couleurs sont des calques posés au rendu. Pas de musique."""
import json
import math
import os
import subprocess
import sys
import wave

import skia

# v_arabe_compter façonne aussi l'arabe des sous-titres (HarfBuzz) : l'importer d'abord.
from v_arabe_compter import coran_rahl, still
import film as film_mod
from decors import question_card
from film import Film, GAP_VERSET, duree_fichier
from kit import (W, H, INK, TF_TITLE, birds, clamp01, cloud, draw_text, ease, lerp, measure, mix, paint,
                 poly, pop, vgrad, wrap)
from v_famille import fauteuil_papi
from v_fleurs_1 import rrect
from v_fleurs_3 import ap
from v_jeune_arbre_1 import glow, label
from v_lettres import AMIRI, F, ORANGE, PECHE, _font, house, peach, shape
from v_pousse_2 import BON, BON_BG
from v_rattrapage import tag
from v_grand_arbre_2 import crescent, night

QFONT = F + 'amiri_quran.ttf'
DEPOT = film_mod.DEPOT
BRUN = 0x4A2A12          # le texte sur les cartes crème
CREME = 0xFFFDF5
SOLEIL = 0xD9480F        # la lettre solaire et sa chadda
MUET = 0xA89F97          # le ل (ou l'alif) qui se tait
LUNAIRE = 0xE07A1F       # le ل qu'on entend ; le soukoun du mushaf
TEAL = 0x11808A          # le tanwin et le « n » entendu
OR = 0xC9A24A            # l'anneau doré
JAUNE_PALE = 0xF5E7B8    # le surlignage d'un verset récité
VERT_OK = 0x26A05E


def sourate(n):
    return json.load(open(os.path.join(DEPOT, 'assets', 'quran', f'{n}.json')))['verses']


V112, V113, V114 = sourate(112), sourate(113), sourate(114)


def after(t, m, rid, delay=0.0, dur=0.6):
    """0 → 1 à la FIN de la réplique rid (+ delay)."""
    if rid not in m:
        return 0.0
    return ease((t - m[rid][1] - delay) / dur)


# ---------- L'arabe façonné, glyphe par glyphe ----------
_MARKS = {}


def mark_gids(mark, base='د', path=QFONT):
    """Les glyphes d'un petit signe (ex. ۢ), trouvés en façonnant base+signe moins base."""
    key = (mark, base, path)
    if key not in _MARKS:
        a = {g[0] for g in shape(base + mark, 100, path)[0]}
        b = {g[0] for g in shape(base, 100, path)[0]}
        _MARKS[key] = a - b
    return _MARKS[key]


def ar(c, text, x, y, size, style=None, a=255, path=AMIRI, dx_of=None):
    """Texte arabe façonné à partir de x (bord gauche). style(groupe, glyphe, signe?) → couleur,
    None (rien), ou ('muet', couleur) : contour en pointillés. Renvoie la largeur."""
    gl, w = shape(text, size, path)
    font = skia.Font(_font(path)[2], size)
    for g, gx, gy, cl, adv in gl:
        st = style(cl, g, adv == 0) if style else INK
        if st is None:
            continue
        dx = dx_of(cl) if dx_of else 0
        if isinstance(st, tuple):   # le contour en pointillés d'une lettre qui se tait
            p = font.getPath(g)
            p.offset(x + dx + gx, y + gy)
            pt = paint(st[1], a, stroke=max(2.0, size / 45))
            pt.setPathEffect(skia.DashPathEffect.Make([size / 16, size / 22], 0))
            c.drawPath(p, pt)
            continue
        b = skia.TextBlobBuilder()
        b.allocRunPos(font, [g], [skia.Point(gx, gy)])
        c.drawTextBlob(b.make(), x + dx, y, paint(st, a))
    return w


def arc(c, text, cx, y, size, style=None, a=255, path=AMIRI, dx_of=None):
    """Comme ar, centré sur cx. Renvoie (bord gauche, largeur)."""
    w = shape(text, size, path)[1]
    ar(c, text, cx - w / 2, y, size, style, a, path, dx_of)
    return cx - w / 2, w


def ar_box(text, size, clusters, path=AMIRI, marks_only=False, gids=None):
    """Boîte (gauche, droite, haut, bas) des glyphes des groupes donnés, depuis le bord gauche et la ligne
    de base ; marks_only : seulement les petits signes ; gids : seulement ces glyphes."""
    gl, w = shape(text, size, path)
    font = skia.Font(_font(path)[2], size)
    xs = []
    for g, gx, gy, cl, adv in gl:
        if cl not in clusters or (marks_only and adv != 0) or (gids is not None and g not in gids):
            continue
        r = font.getPath(g).computeTightBounds()
        if r.width() > 0 or r.height() > 0:
            xs.append((gx + r.left(), gx + r.right(), gy + r.top(), gy + r.bottom()))
    if not xs:
        return None
    return min(b[0] for b in xs), max(b[1] for b in xs), min(b[2] for b in xs), max(b[3] for b in xs)


def clusters_of(text, sub, start=0):
    """Les indices de caractères (groupes possibles) du morceau sub dans text."""
    i = text.index(sub, start)
    return set(range(i, i + len(sub)))


def colored(default, table, marks=None, ghosts=()):
    """Un style simple : table {groupe: couleur} pour tout le groupe ; marks {groupe: couleur} pour ses
    seuls petits signes ; ghosts : groupes qui se taisent (pointillés gris)."""
    marks = marks or {}

    def st(cl, g, is_mark):
        if cl in ghosts:
            return None if is_mark else ('muet', MUET)
        if is_mark and cl in marks:
            return marks[cl]
        return table.get(cl, default)
    return st


def ring(c, x0, x1, y0, y1, color=OR, a=1.0, w=6, pad=14, dashed=False):
    if a <= 0:
        return
    r = skia.Rect(x0 - pad, y0 - pad, x1 + pad, y1 + pad)
    p = paint(color, int(255 * a), stroke=w)
    if dashed:
        p.setPathEffect(skia.DashPathEffect.Make([12, 9], 0))
    c.drawOval(r, p)


def loupe(c, cx, cy, r=90, a=1.0, color=ORANGE):
    if a <= 0:
        return
    c.drawCircle(cx, cy, r, paint(0xFFFFFF, int(40 * a)))
    c.drawCircle(cx, cy, r, paint(color, int(255 * a), stroke=10))
    ang = math.radians(40)
    x0, y0 = cx + r * math.cos(ang), cy + r * math.sin(ang)
    c.drawLine(x0 + 6, y0 + 6, x0 + 70, y0 + 70, paint(color, int(255 * a), stroke=22))


def arrow(c, x0, y0, x1, y1, color=ORANGE, a=1.0, w=6, head=18):
    """Une flèche dessinée (jamais un caractère de police)."""
    if a <= 0:
        return
    c.drawLine(x0, y0, x1, y1, paint(color, int(255 * a), stroke=w))
    ang = math.atan2(y1 - y0, x1 - x0)
    for s in (-1, 1):
        c.drawLine(x1, y1, x1 - head * math.cos(ang + s * 0.5), y1 - head * math.sin(ang + s * 0.5),
                   paint(color, int(255 * a), stroke=w))


def check(c, x, y, s=1.0, color=VERT_OK, a=1.0):
    if a <= 0:
        return
    p = skia.Path()
    p.moveTo(x - 14 * s, y)
    p.lineTo(x - 4 * s, y + 11 * s)
    p.lineTo(x + 16 * s, y - 13 * s)
    c.drawPath(p, paint(color, int(255 * a), stroke=6 * s))


def wave_lines(c, x, y, t, color, a=1.0, n=5):
    if a <= 0:
        return
    for j in range(n):
        h = 8 + 10 * abs(math.sin(t * 6 + j))
        c.drawLine(x + j * 12, y - h / 2, x + j * 12, y + h / 2, paint(color, int(255 * a), stroke=5))


def latin(c, parts, cx, y, size, a=1.0):
    """Une transcription en couleurs : parts = [(texte, couleur)], centrée. Renvoie (x0, largeur)."""
    tot = sum(measure(s, size, TF_TITLE) for s, _ in parts)
    x = cx - tot / 2
    x0 = x
    for s, col in parts:
        draw_text(c, s, x, y, size, col, tf=TF_TITLE, a=int(255 * a))
        x += measure(s, size, TF_TITLE)
    return x0, tot


def card(c, x0, y0, x1, y1, a=1.0, color=CREME):
    if a <= 0:
        return
    rrect(c, x0 + 4, y0 + 8, x1 + 4, y1 + 8, 24, 0xC9A88A, a=int(70 * a))
    rrect(c, x0, y0, x1, y1, 24, color, a=int(255 * a))
    rrect(c, x0, y0, x1, y1, 24, 0xE5D2BC, a=int(255 * a), stroke=4)


def retenir(c, t, text, color, bg, size=60, y=None):
    """La phrase à retenir, ligne par ligne (jamais lettre par lettre : l'arabe resterait lié)."""
    vgrad(c, *bg)
    lines = wrap(text, size, W - 240, TF_TITLE)
    y = y or (H / 2 + 60 - (len(lines) - 1) * size * 0.65)
    for k, ln in enumerate(lines):
        sc = pop(t, 0.4 + k * 0.5, 0.4)
        if sc <= 0:
            continue
        w = measure(ln, size, TF_TITLE)
        c.save(); c.translate(W / 2, y + k * size * 1.3 - size * 0.35); c.scale(sc, sc)
        draw_text(c, ln, -w / 2, size * 0.35, size, color, tf=TF_TITLE)
        c.restore()
    for i in range(12):
        a = clamp01((t - 2.0 - i * 0.08) / 0.4) * (0.5 + 0.5 * math.sin(t * 4 + i))
        if a > 0:
            c.drawCircle(200 + (i * 137) % 880, 200 + (i * 71) % 120 + (i % 2) * 330, 3, paint(0xF5A524, int(200 * a)))


def piece_times(film, rid, m):
    """[(fichier, début, fin)] des morceaux audio d'une réplique, dans le temps du plan."""
    t = m[rid][0]
    out = []
    for p in film.morceaux(rid):
        d = duree_fichier(p)
        out.append((p, t, t + d))
        t += d + GAP_VERSET
    return out


def quran_times(film, rid, m):
    return [(os.path.basename(p)[:6], a, b) for p, a, b in piece_times(film, rid, m) if '/quran/' in p]


# ---------- La page du mushaf ----------
def mushaf_page(c, t, verses, header, x0=300, y0=150, x1=980, y1=700, size=40, styles=None, hi=(),
                basmala=False, ends=None, end_glow=(), a=1.0, step=None):
    """Une page crème à cadre doré, un cartouche, les versets centrés (texte exact, police Amiri Quran),
    chacun suivi de son rond de fin de verset. styles[k] : style du verset k ; hi : versets surlignés ;
    ends : numéros des ronds ; end_glow : ronds allumés. Renvoie les positions [(x gauche, y, largeur)]."""
    al = int(255 * a)
    rrect(c, x0, y0, x1, y1, 14, CREME, a=al)
    rrect(c, x0 + 14, y0 + 14, x1 - 14, y1 - 14, 10, 0xC9A24A, a=al, stroke=5)
    cx = (x0 + x1) / 2
    rrect(c, cx - 170, y0 + 30, cx + 170, y0 + 78, 22, 0x2F7D5B, a=al)
    arc(c, header, cx, y0 + 66, 30, lambda *_: 0xFFFFFF, al, QFONT)
    y = y0 + 140
    if basmala:
        arc(c, 'بِسۡمِ ٱللَّهِ ٱلرَّحۡمَٰنِ ٱلرَّحِيمِ', cx, y, size * 0.8, lambda *_: BRUN, al, QFONT)
        y += size * 1.6
    pos = []
    if step is None:
        step = min(size * 1.9, (y1 - 40 - y) / max(1, len(verses) - 1)) if len(verses) > 1 else 0
    for k, v in enumerate(verses):
        w = shape(v, size, QFONT)[1]
        lx = cx - (w + 52) / 2 + 52
        if k in hi:
            rrect(c, lx - 70, y - size * 1.05, lx + w + 16, y + size * 0.45, 12, JAUNE_PALE, a=al)
        st = (styles or {}).get(k) or (lambda *_: BRUN)
        ar(c, v, lx, y, size, st, al, QFONT)
        n = (ends or {}).get(k)
        if n is not None:   # le rond de fin de verset, dessiné
            ex, ey = lx - 30, y - size * 0.3
            lit = k in end_glow
            if lit:
                glow(c, ex, ey, 46, 0xF5C542, a=160 * a)
            c.drawCircle(ex, ey, 20, paint(0xFFF4D6 if not lit else 0xFFE08A, al))
            c.drawCircle(ex, ey, 20, paint(0xC9A24A, al, stroke=3))
            draw_text(c, str(n), ex - measure(str(n), 22, TF_TITLE) / 2, ey + 8, 22, BRUN, tf=TF_TITLE, a=al)
        pos.append((lx, y, w))
        y += step
    return pos


def petite_boite(c, x, y, a=1.0):
    """Une petite boîte en bois fermée (« pour plus tard »), avec un point d'interrogation."""
    if a <= 0:
        return
    al = int(255 * a)
    rrect(c, x - 70, y - 40, x + 70, y + 40, 8, 0x9C7A52, a=al)
    rrect(c, x - 76, y - 54, x + 76, y - 32, 6, 0x8D6440, a=al)
    c.drawRect(skia.Rect(x - 10, y - 34, x + 10, y - 14), paint(0xE9C46A, al))
    label(c, '?', x, y + 26, 40, 0xFFF6E0, a=a)


# ======================= ال : les lettres solaires =======================
NAS, CHAMS, CHAMS_AL, SAMAD, QAMAR = 'النَّاس', 'شَمْس', 'الشَّمْس', 'الصَّمَد', 'الْقَمَر'
CIEL = (0xBFE3FF, 0xFFF1B8)


def sun_disc(c, x, y, r=70, t=0.0, a=1.0):
    al = int(255 * a)
    glow(c, x, y, r * 2.6, 0xFFE08A, a=110 * a)
    for k in range(8):
        ang = k * math.pi / 4 + t * 0.2
        c.drawLine(x + (r + 14) * math.cos(ang), y + (r + 14) * math.sin(ang), x + (r + 44) * math.cos(ang),
                   y + (r + 44) * math.sin(ang), paint(0xFFB84D, al, stroke=10))
    c.drawCircle(x, y, r, paint(0xFFB84D, al))
    c.drawCircle(x - r * 0.25, y - r * 0.25, r * 0.55, paint(0xFFC96A, al))


def sky_day(c, t):
    vgrad(c, *CIEL)
    for x, y, s in ((220, 230, 1.0), (1080, 280, 0.8)):
        cloud(c, x + 10 * math.sin(t * 0.3 + x), y, s)
    birds(c, t, n=2, y=200, speed=40, scale=0.8)


def solar_style(text, ghost=True, solar_cl=2):
    """ال : le ل (groupe 1) se tait ; la lettre d'après (avec sa chadda) en rouge-soleil."""
    return colored(BRUN, {solar_cl: SOLEIL}, ghosts={1} if ghost else ())


def make_solaire(film):
    def coran_nas(c, t, d, m):
        vgrad(c, 0xF6EEDC, 0xEFE2C6)
        fauteuil_papi(c, t, x=-80, y=640)
        coran_rahl(c, 300, 690, 1.3, glow_a=0.6)
        q = quran_times(film, '01', m)
        _, q0, q1 = q[0]
        card_a = ease((t - q1 - 0.3) / 0.6)
        page_a = 1 - 0.65 * card_a
        mushaf_page(c, t, [V114[0]], 'سُورَةُ النَّاسِ', 470, 170, 1130, 520, size=46,
                    hi=(0,) if q0 - 0.2 <= t <= q1 + 0.3 else (), ends={0: 1}, a=page_a)
        if card_a > 0:
            card(c, 560, 260, 1040, 640, card_a)
            ghost = t > m['01'][1] - 2.4
            st = colored(BRUN, {}, ghosts={1} if ghost else ())
            lx, w = arc(c, NAS, 800, 480, 150, st, int(255 * card_a))
            label(c, 'an-nas', 800, 580, 44, ORANGE, a=card_a)
            if ghost:
                b = ar_box(NAS, 150, {1})
                label(c, '?', lx + b[1] + 40, 480 + b[2] - 10, 70, ORANGE, a=ease((t - m['01'][1] + 2.4) / 0.5))

    def chams(c, t, d, m):
        sky_day(c, t)
        sun_disc(c, 640, 190, 64, t)
        arc(c, CHAMS, 640, 500, 170, lambda *_: BRUN, int(255 * ease((t - 0.3) / 0.6)))
        label(c, 'chams · un soleil', 640, 610, 42, ORANGE, a=ap(t, m, '02', 1.0))

    def al_arrive(c, t, d, m):
        sky_day(c, t)
        sun_disc(c, 640, 190, 64, t)
        k = ease((t - m['03'][0] - 0.2) / 1.6)
        red = ease((t - m['03'][0] - 2.4) / 0.6)
        size = 170
        st = colored(BRUN, {2: mix(BRUN, SOLEIL, red)})
        lx, w = arc(c, CHAMS_AL, 640, 500, size, st, dx_of=lambda cl: (1 - k) * 420 if cl < 2 else 0)
        if red > 0:
            ba, bs = ar_box(CHAMS_AL, size, {0, 1}), ar_box(CHAMS_AL, size, {2})
            y = 500 + bs[3] + 40
            arrow(c, lx + (ba[0] + ba[1]) / 2, y, lx + (bs[0] + bs[1]) / 2 + 20, y, ORANGE, red)
        a4 = ap(t, m, '04')
        if a4 > 0:
            bs = ar_box(CHAMS_AL, size, {2}, marks_only=True)
            ring(c, lx + bs[0], lx + bs[1], 500 + bs[2], 500 + bs[3], SOLEIL, a4, w=5, pad=10)
            tag(c, 'chadda = le petit « w »', 640, 660, 36, a=a4)

    def loupe_lam(c, t, d, m):
        sky_day(c, t)
        sun_disc(c, 640, 170, 56, t)
        size = 190
        a6 = ap(t, m, '06')
        st = colored(BRUN, {2: SOLEIL, 1: mix(BRUN, MUET, a6)})
        lx, w = arc(c, CHAMS_AL, 640, 500, size, st)
        b = ar_box(CHAMS_AL, size, {1})
        loupe(c, lx + (b[0] + b[1]) / 2, 500 + (b[2] + b[3]) / 2 - 10, 110, ap(t, m, '05'))
        tag(c, 'aucun signe', 640, 670, 36, a=a6)

    def ach_chams(c, t, d, m):
        sky_day(c, t)
        sun_disc(c, 640, 160, 52, t)
        size = 200
        lx, w = arc(c, CHAMS_AL, 640, 420, size, solar_style(CHAMS_AL))
        t8 = m['08'][0]
        for j in range(2):   # deux petits ش sortent du ش et se posent dessous
            k = ease((t - t8 - 1.6 - j * 0.7) / 0.7)
            if k > 0:
                bs = ar_box(CHAMS_AL, size, {2})
                x = lerp(lx + (bs[0] + bs[1]) / 2, 560 + j * 160, k)
                y = lerp(420, 545, k)
                arc(c, 'ش', x, y, 80, lambda *_: SOLEIL, int(255 * k))
        a = ease((t - t8 - 3.2) / 0.6)
        if a > 0:
            x0, tw = latin(c, [('a', BRUN), ('ch-ch', SOLEIL), ('ams', BRUN)], 640, 640, 56, a)
            wave_lines(c, x0 + measure('a', 56, TF_TITLE) + 10, 668, t, SOLEIL, a)
        a9 = ap(t, m, '09')
        if a9 > 0:
            card(c, 950, 470, 1210, 600, a9)
            label(c, 'al-chams', 1080, 552, 42, MUET, a=a9)
            c.drawLine(990, 538, 1170, 538, paint(MUET, int(255 * a9), stroke=4))

    def solaire(c, t, d, m):
        sky_day(c, t)
        sun_disc(c, 640, 330, 140, t)
        arc(c, 'ش', 640, 380, 150, lambda *_: SOLEIL)
        tag(c, 'lettre solaire', 640, 600, 40, a=ease((t - 0.8) / 0.6))
        a11 = ap(t, m, '11')
        if a11 > 0:
            coran_rahl(c, 1080, 680, 1.0 * a11, glow_a=0.5)

    def village(c, x, y, a=1.0):
        al = int(255 * a)
        for k, (dx, h, col) in enumerate(((-120, 90, 0xE8D3B0), (-40, 130, 0xF1DFC0), (50, 100, 0xE2C9A0), (130, 80, 0xEAD7B6))):
            rrect(c, x + dx - 36, y - h, x + dx + 36, y, 4, col, a=al)
            for r in range(int(h // 38)):
                for q in (-14, 14):
                    rrect(c, x + dx + q - 8, y - h + 16 + r * 36, x + dx + q + 8, y - h + 34 + r * 36, 3, 0xF7C948, a=al)

    def mini_mushaf(c, x, y, name, a=1.0):
        al = int(255 * a)
        poly(c, [(x - 70, y - 10), (x, y), (x, y - 70), (x - 64, y - 80)], 0x2F7D5B, al)
        poly(c, [(x + 70, y - 10), (x, y), (x, y - 70), (x + 64, y - 80)], 0x2F7D5B, al)
        poly(c, [(x - 62, y - 16), (x - 4, y - 6), (x - 4, y - 66), (x - 56, y - 74)], CREME, al)
        poly(c, [(x + 62, y - 16), (x + 4, y - 6), (x + 4, y - 66), (x + 56, y - 74)], CREME, al)
        label(c, name, x, y + 34, 28, 0x2F7D5B, a=a)

    def deux_cartes(c, t, d, m):
        peach(c)
        a12, a13 = ap(t, m, '12'), ap(t, m, '13')
        if a12 > 0:
            card(c, 690, 150, 1150, 680, a12)
            mini_mushaf(c, 920, 260, 'an-Nas', a12)
            arc(c, NAS, 920, 440, 120, colored(BRUN, {2: SOLEIL}, ghosts={1}), int(255 * a12))
            label(c, 'an-nas · les gens', 920, 512, 34, ORANGE, a=a12)
            village(c, 920, 650, a12)
        if a13 > 0:
            card(c, 130, 150, 590, 680, a13)
            mini_mushaf(c, 360, 260, 'al-Ikhlas', a13)
            arc(c, SAMAD, 360, 470, 120, colored(BRUN, {2: SOLEIL}, ghosts={1}), int(255 * a13))
            label(c, 'as-samad', 360, 560, 38, ORANGE, a=a13)

    def lune_soleil(c, t, d, m):
        # à droite la nuit (lunaire), à gauche le jour (solaire)
        c.save(); c.clipRect(skia.Rect(640, 0, W, H))
        vgrad(c, 0x1F2E5C, 0x2B3F75)
        for k in range(30):
            c.drawCircle(660 + (k * 97) % 600, 40 + (k * 53) % 600, 2, paint(0xFFFFFF, 150 + int(100 * math.sin(t * 2 + k))))
        crescent(c, 960, 220, 60)
        c.restore()
        c.save(); c.clipRect(skia.Rect(0, 0, 640, H))
        vgrad(c, *CIEL)
        sun_disc(c, 320, 220, 60, t)
        c.restore()
        c.drawLine(640, 0, 640, H, paint(0xFFFFFF, 200, stroke=4))
        size = 120
        a15, a17 = ap(t, m, '15'), ap(t, m, '17')
        lq, wq = arc(c, QAMAR, 960, 480, size, colored(0xFFFFFF, {0: LUNAIRE, 1: LUNAIRE}))
        ls, ws = arc(c, CHAMS_AL, 320, 480, size, solar_style(CHAMS_AL))
        a14 = ap(t, m, '14')
        for (lx, txt, col_a, nxt, col) in ((lq, QAMAR, 0xFFFFFF, 3, 0xFFFFFF), (ls, CHAMS_AL, BRUN, 2, BRUN)):
            ba, bn = ar_box(txt, size, {0, 1}), ar_box(txt, size, {nxt})
            y = 480 + 50
            arrow(c, lx + (ba[0] + ba[1]) / 2, y, lx + (bn[0] + bn[1]) / 2 + 14, y, col, a14, w=5, head=14)
        if a15 > 0:
            b = ar_box(QAMAR, size, {1}, marks_only=True)
            ring(c, lq + b[0], lq + b[1], 480 + b[2], 480 + b[3], LUNAIRE, a15, w=5, pad=12)
            tag(c, 'lunaire : on entend le ل', 960, 640, 32, a=ap(t, m, '16'))
        if a17 > 0:
            b = ar_box(CHAMS_AL, size, {2}, marks_only=True)
            ring(c, ls + b[0], ls + b[1], 480 + b[2], 480 + b[3], SOLEIL, a17, w=5, pad=12)
            tag(c, 'solaire : le ل se tait', 320, 640, 32, a=ap(t, m, '18'))

    def fin(c, t, d, m):
        retenir(c, t, 'Une chadda après ال : le ل se tait !', ORANGE, (PECHE, 0xFFF8F1), y=520)
        sun_disc(c, 640, 150, 50, t)
        arc(c, CHAMS_AL, 640, 340, 110, solar_style(CHAMS_AL), int(255 * ease((t - 0.2) / 0.6)))

    def fig_nas(c, t):
        arc(c, NAS, 640, 470, 170, lambda *_: BRUN)

    return [
        ('01_coran', coran_nas, ['01'], 0.8, 1.2, dict(top=True)),
        ('02_chams', chams, ['02'], 0.6, 0.6, dict(top=True)),
        still('03_al', al_arrive, ['03', '04'], 0.3, 1.0, top=True),
        ('04_loupe', loupe_lam, ['05', '06', '07'], 0.5, 2.4, dict(top=True)),
        ('05_ach', ach_chams, ['08', '09'], 0.6, 1.0, dict(top=True)),
        ('06_solaire', solaire, ['10', '11'], 0.6, 0.8, dict(top=True)),
        ('07_cartes', deux_cartes, ['12', '13'], 0.6, 1.0, dict(top=True)),
        ('08_lune_soleil', lune_soleil, ['14', '15', '16', '17', '18'], 0.6, 1.2, dict(top=True)),
        ('09_retenir', fin, ['19'], 0.6, 2.0, dict(no_caption=True)),
        ('10_question', lambda c, t, d, m: question_card(c, t, ['À toi de lire, sans aide :', 'pourquoi « an-nas », sans le ل ?'],
                                                         fig_nas), ['20'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Le tanwin =======================
KITAB, KITABUN, AHADUN, KUFUWAN, HASIDIN, QAMARUN = 'كِتَاب', 'كِتَابٌ', 'أَحَدٌ', 'كُفُوًا', 'حَاسِدٍ', 'قَمَرٌ'


def tanwin_style(text, cl_letter, a_teal=1.0, default=BRUN, extra=None):
    """Les deux signes du tanwin (sur le groupe cl_letter) en bleu-vert."""
    t = dict(extra or {})
    return colored(default, t, marks={cl_letter: mix(default, TEAL, a_teal)})


def livre(c, x, y, s=1.0, a=1.0):
    al = int(255 * a)
    c.save(); c.translate(x, y); c.scale(s, s)
    rrect(c, -110, -70, 110, 70, 14, 0x8E3B33, a=al)
    rrect(c, -100, -60, 100, 60, 10, 0x9E4A40, a=al)
    c.drawRect(skia.Rect(-110, -12, 110, 12), paint(0xE0B24A, al))
    rrect(c, 92, -66, 112, 66, 6, 0xF3E6CC, a=al)
    c.restore()


def table_bois(c):
    vgrad(c, 0xFFEBD9, 0xFFF4EA, 0, 470)
    c.drawRect(skia.Rect(0, 470, W, H), paint(0xC9A27A))
    c.drawRect(skia.Rect(0, 470, W, 486), paint(0xB58E66))


def make_tanwin(film):
    def ahad(c, t, d, m):
        peach(c)
        mushaf_page(c, t, [V112[0]], 'سُورَةُ الإِخۡلَاصِ', 160, 160, 760, 380, size=44, hi=(0,), ends={0: 1})
        card(c, 800, 200, 1140, 600)
        k1 = ease((t - m['01'][0] - 2.4) / 0.5)
        lx, w = arc(c, AHADUN, 970, 470, 140, tanwin_style(AHADUN, 4, k1))
        label(c, '?', 1180, 300 + 6 * math.sin(t * 3), 90, ORANGE, a=ap(t, m, '01', 4.0))

    def kitab(c, t, d, m):
        table_bois(c)
        livre(c, 640, 560, 1.3)
        card(c, 420, 160, 860, 470)
        arc(c, KITAB, 640, 320, 130, lambda *_: BRUN)
        label(c, 'kitab · un livre', 640, 445, 34, ORANGE, a=ap(t, m, '02', 1.0))

    # Le plan 3 montre d'abord كِتَاب, puis كِتَابٌ : on dessine les dammas seulement quand elles arrivent.
    def kitabun_v2(c, t, d, m):
        table_bois(c)
        livre(c, 640, 625, 1.0)
        card(c, 380, 150, 900, 510)
        k = ease((t - m['03'][0] - 1.6) / 1.0)
        size = 160
        st = colored(BRUN, {}, marks={5: TEAL})
        w = shape(KITABUN, size)[1]
        lx = 640 - w / 2

        def st2(cl, g, is_mark):
            if cl == 5 and is_mark:
                return TEAL if k > 0 else None
            return st(cl, g, is_mark)
        ar(c, KITABUN, lx, 380, size, st2, a=255)
        if 0 < k < 1:   # les dammas apparaissent : un petit éclat
            b = ar_box(KITABUN, size, {5}, marks_only=True)
            glow(c, lx + (b[0] + b[1]) / 2, 380 + (b[2] + b[3]) / 2, 60, 0x9EE6E0, a=200 * (1 - k))
        a4 = ap(t, m, '04')
        if a4 > 0:
            b = ar_box(KITABUN, size, {5}, marks_only=True)
            loupe(c, lx + (b[0] + b[1]) / 2, 380 + (b[2] + b[3]) / 2, 70, a4)

    def noun(c, t, d, m):
        table_bois(c)
        livre(c, 1010, 600, 0.9)
        size = 190
        lx, w = arc(c, KITABUN, 600, 400, size, colored(BRUN, {}, marks={5: TEAL}))
        a5 = ap(t, m, '05', 0.5)
        if a5 > 0:
            x0, tw = latin(c, [('kitabou', BRUN), ('n', TEAL)], 600, 585, 60, a5)
            wave_lines(c, x0 + tw - 18, 615, t, TEAL, a5, n=3)
        if '06' in m:   # le ن fantôme : il apparaît, reste, puis s'efface
            t6 = t - m['06'][0] - 0.6
            fa = clamp01(t6 / 1.0) * (1 - clamp01((t6 - 2.2) / 1.2))
            if fa > 0:
                ar(c, 'ن', lx - 150, 400, size * 0.9, lambda *_: ('muet', TEAL), a=int(255 * 0.55 * fa))
        a7 = ap(t, m, '07')
        if a7 > 0:
            rrect(c, 380, 160, 900, 250, 20, CREME, a=int(255 * a7))
            arc(c, 'التَّنْوِين', 540, 230, 64, lambda *_: TEAL, int(255 * a7))
            label(c, 'le tanwin', 780, 222, 38, ORANGE, a=a7)

    def trois(c, t, d, m):
        peach(c)
        specs = [('09', 'ـُ', 'ـٌ', 'oun', 1000), ('10', 'ـِ', 'ـٍ', 'in', 640), ('11', 'ـَ', 'ـً', 'an', 280)]
        a8 = ap(t, m, '08')
        for rid, simple, double, son, x in specs:
            card(c, x - 150, 200, x + 150, 600, a8)
            if a8 <= 0:
                continue
            k = ap(t, m, rid)
            txt = double if k > 0.5 else simple
            col = TEAL if k > 0.5 else BRUN
            arc(c, txt, x, 400, 190, lambda cl, g, mk: col if mk else BRUN, int(255 * a8))
            if k > 0:
                label(c, son, x, 575, 48, TEAL, a=k)

    def kufuwan(c, t, d, m):
        peach(c)
        q13 = quran_times(film, '13', m)
        q14 = quran_times(film, '14', m)
        a12, a13, a14 = ap(t, m, '12'), ap(t, m, '13'), ap(t, m, '14')
        if a13 <= 0:   # temps 1 : ـًا, l'alif ne s'allonge pas
            card(c, 440, 180, 840, 560)
            st = lambda cl, g, mk: (TEAL if mk else (MUET if cl == 2 else BRUN))
            lx, w = arc(c, 'ـًا', 640, 440, 200, st)
            b = ar_box('ـًا', 200, {2})
            a = ap(t, m, '12', 2.0)
            c.drawLine(lx + b[0] - 4, 480, lx + b[1] + 4, 480, paint(ORANGE, int(255 * a), stroke=8))
            label(c, 'pas long', 640, 530, 32, ORANGE, a=a)
            return
        if a14 <= 0:
            card(c, 840, 160, 1180, 500)
            lx, w = arc(c, KUFUWAN, 1010, 340, 120, lambda cl, g, mk: TEAL if (mk and cl == 4) else (MUET if cl == 6 else BRUN))
            label(c, 'koufouwan · égal', 1010, 470, 30, ORANGE)
            if q13:
                _, a0, a1 = q13[0]
                on = a0 - 0.2 <= t <= a1 + 0.3
                pos = mushaf_page(c, t, [V112[3]], 'سُورَةُ الإِخۡلَاصِ', 100, 180, 790, 420, size=44,
                                  hi=(0,) if on else (), ends={0: 4}, a=ease((t - a0 + 1.0) / 0.6))
                if t > a0 - 1.0:
                    lx2, y2, w2 = pos[0]
                    b = ar_box(V112[3], 44, clusters_of(V112[3], 'كُفُوًا'), QFONT)
                    ring(c, lx2 + b[0], lx2 + b[1], y2 + b[2], y2 + b[3], TEAL, ease((t - a0) / 0.6), w=4, pad=10)
            return
        card(c, 840, 160, 1180, 500)
        arc(c, HASIDIN, 1010, 330, 120, lambda cl, g, mk: TEAL if (mk and cl == 5) else BRUN)
        label(c, 'hasidin · un envieux', 1010, 470, 30, ORANGE)
        if q14:
            _, a0, a1 = q14[0]
            on = a0 - 0.2 <= t <= a1 + 0.3
            pos = mushaf_page(c, t, [V113[4]], 'سُورَةُ الفَلَقِ', 100, 180, 790, 420, size=44,
                              hi=(0,) if on else (), ends={0: 5}, a=ease((t - a0 + 1.0) / 0.6))
            if t > a0 - 1.0:
                lx2, y2, w2 = pos[0]
                b = ar_box(V113[4], 44, clusters_of(V113[4], 'حَاسِدٍ'), QFONT)
                ring(c, lx2 + b[0], lx2 + b[1], y2 + b[2], y2 + b[3], TEAL, ease((t - a0) / 0.6), w=4, pad=10)

    def arret(c, t, d, m):
        peach(c)
        a16 = ap(t, m, '16')
        if a16 <= 0:
            card(c, 440, 170, 840, 560)
            arc(c, AHADUN, 640, 420, 150, colored(BRUN, {}, marks={4: TEAL}))
            latin(c, [('ahadou', BRUN), ('n', TEAL)], 640, 520, 50)
            return
        glow_end = ease((t - m['16'][0] - 1.2) / 0.6)
        pos = mushaf_page(c, t, [V112[0]], 'سُورَةُ الإِخۡلَاصِ', 220, 170, 1060, 470, size=56, ends={0: 1},
                          end_glow=(0,) if glow_end > 0.5 else ())
        lx, y, w = pos[0]
        b = ar_box(V112[0], 56, clusters_of(V112[0], 'أَحَدٌ'), QFONT)
        x_mid = lx + (b[0] + b[1]) / 2
        latin(c, [('ahad', BRUN), ('oun', mix(TEAL, 0xD8D0C8, glow_end))], x_mid, 560, 46)
        petite_boite(c, 1120, 620, ap(t, m, '17'))

    def lunes(c, t, d, m):
        vgrad(c, 0x1F2E5C, 0x2B3F75)
        for k in range(36):
            c.drawCircle((k * 97) % W, 30 + (k * 53) % 560, 2, paint(0xFFFFFF, 140 + int(100 * math.sin(t * 2 + k))))
        for x, word, txt, st in ((900, QAMARUN, 'une lune', colored(BRUN, {}, marks={4: TEAL})),
                                 (380, QAMAR, 'la lune', colored(BRUN, {0: LUNAIRE, 1: LUNAIRE}))):
            card(c, x - 200, 180, x + 200, 640)
            crescent(c, x, 270, 44, bg=CREME)
            if word == QAMAR:
                c.save(); c.translate(x - 110, 400); c.scale(0.55, 0.55); house(c, t); c.restore()
            arc(c, word, x, 500, 110, st)
            label(c, txt, x, 590, 38, ORANGE)

    def fin(c, t, d, m):
        retenir(c, t, 'Deux petits signes : j\'entends un « n » !', ORANGE, (PECHE, 0xFFF8F1), size=52, y=540)
        arc(c, KITABUN, 640, 330, 120, colored(BRUN, {}, marks={5: TEAL}), int(255 * ease((t - 0.2) / 0.6)))

    def fig_kitab(c, t):
        arc(c, KITABUN, 560, 480, 160, lambda *_: BRUN)
        livre(c, 960, 450, 0.8)

    return [
        ('01_ahad', ahad, ['01'], 0.8, 1.0, dict(top=True)),
        ('02_kitab', kitab, ['02'], 0.6, 0.6, dict(top=True)),
        still('03_kitabun', kitabun_v2, ['03', '04'], 0.3, 2.4, top=True),
        ('04_noun', noun, ['05', '06', '07'], 0.5, 1.2, dict(top=True)),
        ('05_trois', trois, ['08', '09', '10', '11'], 0.6, 1.0, dict(top=True)),
        ('06_kufuwan', kufuwan, ['12', '13', '14'], 0.6, 1.0, dict(top=True)),
        ('07_arret', arret, ['15', '16', '17'], 0.6, 1.0, dict(top=True)),
        ('08_lunes', lunes, ['18'], 0.6, 1.0, dict(top=True)),
        ('09_retenir', fin, ['19'], 0.6, 2.0, dict(no_caption=True)),
        ('10_question', lambda c, t, d, m: question_card(c, t, ['À toi de lire, sans aide :', 'pourquoi un « n » à la fin ?'],
                                                         fig_kitab), ['20'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Je lis al-Ikhlas sans aide =======================
HDR_IKHLAS = 'سُورَةُ الإِخۡلَاصِ'
SOUKOUN_Q = 'ۡ'


def soukoun_clusters(v):
    return {i - 1 for i, ch in enumerate(v) if ch == SOUKOUN_Q}


def make_ikhlas(film):
    page_box = (330, 150, 1150, 700)

    def page(c, t, hi=(), styles=None, ends=True, end_glow=(), a=1.0, box=page_box, size=44):
        return mushaf_page(c, t, V112, HDR_IKHLAS, *box, size=size, styles=styles, hi=hi, basmala=True,
                           ends={k: k + 1 for k in range(4)} if ends else None, end_glow=end_glow, a=a)

    def word_box(pos, k, sub, size=44, start=0):
        lx, y, w = pos[k]
        b = ar_box(V112[k], size, clusters_of(V112[k], sub, start), QFONT)
        return lx + b[0], lx + b[1], y + b[2], y + b[3]

    def ouverture(c, t, d, m):
        peach(c)
        coran_rahl(c, 170, 690, 1.2, glow_a=0.6)
        q = quran_times(film, '01', m)
        hi = tuple(k for k, (_, a0, a1) in enumerate(q) if a0 - 0.2 <= t <= a1 + 0.2)
        pos = page(c, t, hi=hi)
        if q and t > q[-1][2] + 1.5:
            x0, x1, y0, y1 = word_box(pos, 0, 'قُلۡ')
            ring(c, x0, x1, y0, y1, OR, ease((t - q[-1][2] - 1.5) / 0.6))

    def signes(c, t, d, m):
        peach(c)
        a3 = ap(t, m, '03')
        blink = a3 * (0.5 + 0.5 * math.sin(t * 5))
        styles = {k: colored(BRUN, {}, marks={cl: mix(BRUN, LUNAIRE, blink) for cl in soukoun_clusters(v)})
                  for k, v in enumerate(V112)}
        page(c, t, styles=styles)

    def soukoun(c, t, d, m):
        peach(c)
        card(c, 120, 170, 640, 620)
        card(c, 760, 250, 1140, 560)
        lx, w = arc(c, 'قُلۡ', 380, 470, 230, colored(BRUN, {}, marks={2: LUNAIRE}), path=QFONT)
        lx2, w2 = arc(c, 'قُلْ', 950, 450, 150, colored(BRUN, {}, marks={2: LUNAIRE}))
        label(c, 'le mushaf', 380, 590, 32, ORANGE)
        label(c, "l'école", 950, 530, 32, ORANGE)
        b1 = ar_box('قُلۡ', 230, {2}, QFONT, marks_only=True)
        b2 = ar_box('قُلْ', 150, {2}, marks_only=True)
        a5 = ap(t, m, '05')
        if a5 > 0:
            arrow(c, lx2 + b2[0] - 20, 450 + b2[2], lx + b1[1] + 30, 470 + b1[2], ORANGE, a5)
            tag(c, 'soukoun', 640, 680, 40, a=a5)

    ALLAH = V112[1].split(' ')[0]    # ٱللَّهُ, tel quel dans le mushaf
    HUWA = 'هُوَ'

    def alif(c, t, d, m):
        peach(c)
        size = 210
        k8 = ap(t, m, '08')
        if k8 <= 0:
            lx, w = arc(c, ALLAH, 640, 470, size, lambda *_: BRUN, path=QFONT)
            b = ar_box(ALLAH, size, {0}, QFONT)
            loupe(c, lx + (b[0] + b[1]) / 2, 470 + (b[2] + b[3]) / 2, 85, ap(t, m, '06', 0.8))
            return
        phrase = HUWA + ' ' + ALLAH
        slide = ease((t - m['08'][0] - 1.2) / 1.2)
        n_h = len(HUWA) + 1
        w = shape(phrase, size, QFONT)[1]
        lx = 640 - w / 2
        st = colored(BRUN, {}, ghosts={n_h} if slide > 0.6 else ())
        ar(c, phrase, lx, 470, size, st, path=QFONT, dx_of=lambda cl: (1 - slide) * 500 if cl < n_h else 0)
        if slide > 0.8:   # le pont : du وَ de هُوَ au ل
            bw = ar_box(phrase, size, {2}, QFONT)
            bl = ar_box(phrase, size, {n_h + 1}, QFONT)
            pa = ease((t - m['08'][0] - 2.6) / 0.6)
            p = skia.Path()
            x0, x1 = lx + (bw[0] + bw[1]) / 2, lx + (bl[0] + bl[1]) / 2
            p.moveTo(x0, 470 + 30)
            p.quadTo((x0 + x1) / 2, 470 + 110, x1, 470 + 30)
            c.drawPath(p, paint(ORANGE, int(255 * pa), stroke=6))
            latin(c, [('houwa', BRUN), (' ', BRUN), ('-llahou', ORANGE)], 640, 650, 52, pa)

    def arret(c, t, d, m):
        peach(c)
        a10, a11 = ap(t, m, '10'), ap(t, m, '11')
        styles = {}
        for k in (0, 1):
            letter_cl = len(V112[k]) - 2   # la dernière lettre (et sa voyelle, qui tombe à l'arrêt)
            styles[k] = colored(BRUN, {}, marks={letter_cl: mix(BRUN, MUET, a10)})
        pos = mushaf_page(c, t, V112[:2], HDR_IKHLAS, 250, 170, 1030, 660, size=58, styles=styles,
                          ends={0: 1, 1: 2}, end_glow=(0, 1) if ap(t, m, '09', 1.4) > 0.5 else (), step=170)
        g = ease((t - m['09'][0] - 0.3) / 1.4)   # l'anneau glisse vers le bout de chaque ligne
        for k in range(2):
            lx, y, w = pos[k]
            x = lerp(lx + w - 40, lx + 30, g)
            ring(c, x - 30, x + 30, y - 60, y + 10, OR, ap(t, m, '09'), w=5, pad=6)
        if a11 > 0:
            for k, txt in ((0, 'ahad'), (1, 'as-samad')):
                lx, y, w = pos[k]
                label(c, txt, lx + 60, y + 70, 38, ORANGE, a=a11)

    def plus_tard(c, t, d, m):
        peach(c)
        q = quran_times(film, '12', m)
        on = bool(q) and q[0][1] - 0.2 <= t <= q[0][2] + 0.3
        pos = mushaf_page(c, t, [V112[3]], HDR_IKHLAS, 140, 200, 1000, 470, size=58, hi=(0,) if on else (), ends={0: 4})
        lx, y, w = pos[0]
        v = V112[3]
        b1 = ar_box(v, 58, {v.index('ۥ')}, QFONT)
        b2 = ar_box(v, 58, {len(v) - 3}, QFONT, gids=mark_gids('ۢ'))
        a = ap(t, m, '12', 0.8)
        for b in (b1, b2):
            if b:
                ring(c, lx + b[0], lx + b[1], y + b[2], y + b[3], 0x8C8C8C, a, w=4, pad=12, dashed=True)
        petite_boite(c, 1120, 600, a)

    def ecoute(c, t, d, m):
        peach(c)
        q = quran_times(film, '13', m)
        (_, r1a, r1b), (_, r2a, r2b) = q[0], q[1]
        phase = 0 if t < r1b + 0.3 else (1 if t < r2a - 0.1 else 2)
        # trois pictogrammes : écouter — lire — réécouter
        for k, x in enumerate((380, 640, 900)):   # dans l'ordre de lecture du français
            on = (k == phase) and t > r1a - 0.3
            rrect(c, x - 110, 185, x + 110, 305, 22, 0xFFFFFF if on else CREME, a=255)
            rrect(c, x - 110, 185, x + 110, 305, 22, ORANGE if on else 0xE5D2BC, stroke=5 if on else 3)
            col = ORANGE if on else 0xB9A08A
            if k in (0, 2):
                for j in range(3):
                    c.drawArc(skia.Rect(x - 20 - j * 22, 245 - 20 - j * 22, x - 20 + 20 + j * 22, 245 + 20 + j * 22),
                              -50, 100, False, paint(col, stroke=6))
                c.drawCircle(x - 30, 245, 10, paint(col))
                if k == 2:
                    check(c, x + 60, 285, 1.0, VERT_OK, a=ease((t - r2b) / 0.5))
            else:
                poly(c, [(x - 60, 280), (x, 290), (x, 220), (x - 56, 210)], col)
                poly(c, [(x + 60, 280), (x, 290), (x, 220), (x + 56, 210)], col)
        on = (r1a - 0.2 <= t <= r1b + 0.3) or (r2a - 0.2 <= t <= r2b + 0.3)
        pos = mushaf_page(c, t, [V112[2]], HDR_IKHLAS, 220, 360, 1060, 660, size=60, hi=(0,) if on else (), ends={0: 3})
        if phase == 1:   # le silence : l'anneau avance de mot en mot, de droite à gauche
            lx, y, w = pos[0]
            words = V112[2].split(' ')
            k = min(len(words) - 1, int((t - r1b - 0.3) / ((r2a - r1b - 0.4) / len(words))))
            start = 0
            for j in range(k):
                start = V112[2].index(words[j], start) + len(words[j])
            b = ar_box(V112[2], 60, clusters_of(V112[2], words[k], start), QFONT)
            ring(c, lx + b[0], lx + b[1], y + b[2], y + b[3], OR, 1.0, w=5, pad=10)

    HASARD = [(2, V112[2].split(' ')[1]), (1, V112[1].split(' ')[1]), (2, V112[2].split(' ')[0]),
              (0, V112[0].split(' ')[3]), (2, V112[2].split(' ')[3])]   # يَلِدۡ ٱلصَّمَدُ لَمۡ أَحَدٌ يُولَدۡ

    def hasard(c, t, d, m):
        peach(c)
        pos = page(c, t)
        t0 = m['14'][1] + 0.6
        k = int((t - t0) / 2.0)
        if 0 <= k < len(HASARD):
            v, w = HASARD[k]
            start = V112[v].index(w)
            x0, x1, y0, y1 = word_box(pos, v, w, start=start)
            ring(c, x0, x1, y0, y1, OR, ease((t - t0 - k * 2.0) / 0.3))

    def fin(c, t, d, m):
        retenir(c, t, 'Je ne récite pas : je lis !', ORANGE, (PECHE, 0xFFF8F1), y=560)
        a = ease((t - 0.2) / 0.6)
        lx, w = arc(c, V112[0], 640, 330, 80, lambda *_: BRUN, int(255 * a), QFONT)
        b = ar_box(V112[0], 80, clusters_of(V112[0], V112[0].split(' ')[0]), QFONT)
        ring(c, lx + b[0], lx + b[1], 330 + b[2], 330 + b[3], OR, ease((t - 1.2) / 0.6))

    def fig_q(c, t):
        arc(c, HUWA + ' ' + ALLAH, 640, 480, 150, lambda *_: BRUN, path=QFONT)

    return [
        ('01_page', ouverture, ['01'], 0.8, 1.6, dict(top=True)),
        ('02_signes', signes, ['02', '03'], 0.6, 1.0, dict(top=True)),
        ('03_soukoun', soukoun, ['04', '05'], 0.6, 1.0, dict(top=True)),
        ('04_alif', alif, ['06', '07'], 0.6, 2.4, dict(top=True)),
        still('05_houwa', alif, ['08'], 0.3, 1.4, top=True),
        ('06_arret', arret, ['09', '10', '11'], 0.6, 1.2, dict(top=True)),
        ('07_plus_tard', plus_tard, ['12'], 0.6, 1.0, dict(top=True)),
        ('08_ecoute', ecoute, ['13'], 0.6, 1.4, dict(top=True)),
        ('09_hasard', hasard, ['14'], 0.6, 11.0, dict(top=True)),
        ('10_retenir', fin, ['15'], 0.6, 2.0, dict(no_caption=True)),
        ('11_question', lambda c, t, d, m: question_card(c, t, ['À toi de lire, sans aide :', 'pourquoi « houwa llahou » ?'],
                                                         fig_q), ['16'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


class FilmIkhlas(Film):
    """Entre les deux récitations de 112:3 (réplique 13), 4 s de silence : le temps de lire."""

    def morceaux(self, rid):
        out = super().morceaux(rid)
        if rid == '13':
            q = [i for i, p in enumerate(out) if '/quran/' in p]
            if len(q) == 2:
                sil = '/tmp/vid/silence_3.4.wav'
                if not os.path.exists(sil):
                    os.makedirs('/tmp/vid', exist_ok=True)
                    with wave.open(sil, 'w') as w:
                        w.setnchannels(1); w.setsampwidth(2); w.setframerate(22050)
                        w.writeframes(b'\x00\x00' * int(22050 * 3.4))
                out.insert(q[1], sil)
        return out


# ======================= Dis du bien ou tais-toi =======================
ROUGE = BON
BORDEAUX = 0x7A1A20


def park_bg(c, t):
    vgrad(c, 0xBFE3FF, 0xF4FBFF, 0, 420)
    for x, y, s in ((200, 120, 0.9), (980, 90, 1.1)):
        cloud(c, x + 8 * math.sin(t * 0.3 + x), y, s)
    c.drawRect(skia.Rect(0, 420, W, H), paint(0x8CC98E))
    # le toboggan jaune au fond
    c.drawLine(1010, 420, 1010, 300, paint(0x9A9A9A, stroke=8))
    c.drawLine(1090, 420, 1090, 300, paint(0x9A9A9A, stroke=8))
    rrect(c, 1000, 290, 1100, 306, 4, 0xF2C14E)
    poly(c, [(1000, 300), (1022, 300), (920, 420), (896, 420)], 0xF2C14E)
    # l'allée de gravier
    poly(c, [(520, 420), (760, 420), (1060, H), (220, H)], 0xE4D6BC)
    for k in range(60):
        x = 300 + (k * 137) % 700
        y = 440 + (k * 53) % 260
        c.drawCircle(x, y, 2.5, paint(0xC9B79A))


def bench_pigeons(c, t, turn=0.0, peck=0.0):
    rrect(c, 80, 390, 440, 412, 8, 0x3F8A4A)
    rrect(c, 80, 426, 440, 446, 8, 0x3F8A4A)
    for x in (110, 410):
        c.drawRect(skia.Rect(x - 8, 446, x + 8, 510), paint(0x2E6A38))
    for k in range(4):
        x, y = 140 + k * 80, 380
        if k == 3 and peck > 0:
            x, y = lerp(x, 600, peck), lerp(y, 500, peck)
        pigeon(c, x, y, turn if k < 3 or peck <= 0 else 1.0, t + k, peck=(k == 3 and peck >= 1))


def pigeon(c, x, y, turn=0.0, t=0.0, peck=False):
    """Un pigeon gris de profil ; turn : 0 tête vers la gauche → 1 tête vers l'allée (droite)."""
    d = 1 if turn > 0.5 else -1
    c.drawOval(skia.Rect(x - 26, y - 22, x + 26, y + 10), paint(0x9AA3AD))
    c.drawOval(skia.Rect(x - 18, y - 18, x + 14, y + 4), paint(0x7E8994))
    hy = y - 26 + (8 * abs(math.sin(t * 4)) if peck else 0)
    c.drawCircle(x + d * 22, hy, 12, paint(0x8C96A1))
    c.drawCircle(x + d * 26, hy - 2, 2.5, paint(0x1D2B24))
    poly(c, [(x + d * 33, hy), (x + d * 42, hy + 3), (x + d * 33, hy + 5)], 0xE9B949)
    c.drawLine(x - 6, y + 10, x - 6, y + 22, paint(0xD77A6A, stroke=3))
    c.drawLine(x + 6, y + 10, x + 6, y + 22, paint(0xD77A6A, stroke=3))


def casquette(c, x, y):
    c.drawOval(skia.Rect(x - 46, y - 20, x + 46, y + 18), paint(0x3E6FC4))
    c.drawOval(skia.Rect(x - 34, y - 12, x + 34, y + 10), paint(0x2E58A0))
    poly(c, [(x + 30, y + 4), (x + 86, y + 10), (x + 80, y + 22), (x + 28, y + 16)], 0x3E6FC4)


def ballon(c, x, y, rot=0.0, r=30):
    c.drawCircle(x, y, r, paint(0xE04A3A))
    c.save(); c.translate(x, y); c.rotate(math.degrees(rot))
    c.drawLine(-r, 0, r, 0, paint(0xFFFFFF, 200, stroke=4))
    c.drawArc(skia.Rect(-r * 0.5, -r, r * 0.5, r), 90, 180, False, paint(0xFFFFFF, 200, stroke=4))
    c.restore()


def bulle(c, x, y, s=1.0, thorn=1.0, flower=0.0, a=1.0, dotted=False):
    """La bulle de parole : une épine (mot qui blesse), ou une fleur (mot qui fait du bien)."""
    al = int(255 * a)
    c.save(); c.translate(x, y); c.scale(s, s)
    c.drawOval(skia.Rect(-80, -60, 80, 50), paint(0xFFFFFF, al))
    poly(c, [(-20, 44), (-6, 44), (-34, 80)], 0xFFFFFF, al)
    p = paint(0x8A8A8A, al, stroke=4)
    if dotted:
        p.setPathEffect(skia.DashPathEffect.Make([10, 8], 0))
    c.drawOval(skia.Rect(-80, -60, 80, 50), p)
    if thorn > 0:
        pa = int(al * thorn)
        path = skia.Path()
        path.moveTo(-34, 14); path.quadTo(-4, 6, 22, -30); path.quadTo(4, 2, -30, 24); path.close()
        c.drawPath(path, paint(0x4A4A4A, pa))
        c.drawLine(-46, 20, 30, 0, paint(0x6A6A6A, pa, stroke=5))
    if flower > 0:
        fa = int(al * flower)
        c.drawLine(0, 30, 0, 30 - 50 * flower, paint(0x3F8A3A, fa, stroke=5))
        for k in range(6):
            ang = k * math.pi / 3
            c.drawCircle(18 * flower * math.cos(ang), -22 * flower + 18 * flower * math.sin(ang) - 10, 12 * flower,
                         paint(0xF4A6C0, fa))
        c.drawCircle(0, -32 * flower, 9 * flower, paint(0xF2C14E, fa))
    c.restore()


def nichoir(c, x, y, s=1.0):
    c.save(); c.translate(x, y); c.scale(s, s)
    rrect(c, -60, -60, 60, 70, 6, 0xC9A27A)
    poly(c, [(-76, -56), (0, -120), (76, -56)], 0x3F8A4A)
    c.drawCircle(0, -4, 22, paint(0x5A3A22))
    c.drawLine(0, 30, 0, 44, paint(0x8D6440, stroke=6))
    c.restore()


def oiseau(c, x, y, s=1.0, flap=0.0):
    c.save(); c.translate(x, y); c.scale(s, s)
    c.drawCircle(0, 0, 24, paint(0xE2703A))
    c.drawOval(skia.Rect(-12, -2, 16, 20), paint(0xFFF1DC))
    c.drawCircle(16, -14, 13, paint(0xE2703A))
    c.drawCircle(20, -17, 2.5, paint(0x1D2B24))
    poly(c, [(28, -14), (40, -10), (28, -7)], 0xF2C14E)
    wing = math.sin(flap) * 28
    poly(c, [(-6, -6), (-38, -6 - wing), (-20, 6)], 0xC85A2A)
    c.restore()


def branche(c, t):
    vgrad(c, 0xBFE3FF, 0xF4FBFF)
    c.drawLine(0, 330, 760, 290, paint(0x7A5236, stroke=26))
    for k in range(7):
        x = 60 + k * 100
        c.drawOval(skia.Rect(x, 260 + (k % 2) * 40, x + 60, 290 + (k % 2) * 40), paint(0x5E9B57))
    c.drawLine(560, 292, 560, 330, paint(0x7A5236, stroke=8))
    nichoir(c, 560, 400, 1.1)


def rouleau(c, x, y, n, a=1.0, open_k=0.0, content=None, t=0.0, w=300, h=330, number=True):
    """Un rouleau de papier crème au ruban rouge ; open_k : 0 fermé → 1 déroulé (avec son dessin)."""
    al = int(255 * a)
    if open_k <= 0:
        rrect(c, x - 40, y - 110, x + 40, y + 110, 30, 0xF6EAD2, a=al)
        rrect(c, x - 40, y - 110, x + 40, y + 110, 30, 0xD9C3A0, a=al, stroke=3)
        rrect(c, x - 44, y - 12, x + 44, y + 12, 4, ROUGE, a=al)
    else:
        hh = h * open_k
        rrect(c, x - w / 2, y - hh / 2, x + w / 2, y + hh / 2, 12, 0xFBF3E2, a=al)
        rrect(c, x - w / 2, y - hh / 2, x + w / 2, y + hh / 2, 12, 0xD9C3A0, a=al, stroke=3)
        rrect(c, x - w / 2 - 10, y - hh / 2 - 14, x + w / 2 + 10, y - hh / 2 + 6, 10, 0xEADBBF, a=al)
        rrect(c, x - w / 2 - 10, y + hh / 2 - 6, x + w / 2 + 10, y + hh / 2 + 14, 10, 0xEADBBF, a=al)
        if content and open_k > 0.95:
            content(c, x, y, t)
    if number:
        yy = y + max(130, h * max(open_k, 0) / 2 + 24)
        rrect(c, x - 22, yy, x + 22, yy + 40, 8, 0xFFFFFF, a=al)
        label(c, str(n), x, yy + 32, 30, ROUGE, a=a)


def deux_maisons(c, x, y, t):
    for dx, col in ((-70, 0xF1D9B5), (70, 0xE8C9A0)):
        rrect(c, x + dx - 55, y - 30, x + dx + 55, y + 80, 4, col)
        poly(c, [(x + dx - 65, y - 26), (x + dx, y - 90), (x + dx + 65, y - 26)], 0xC0504D)
        rrect(c, x + dx - 20, y + 6, x + dx + 20, y + 40, 3, 0xBFE3FF)
        rrect(c, x + dx - 24, y + 40, x + dx + 24, y + 52, 3, 0x5E9B57)
        for k in range(3):
            c.drawCircle(x + dx - 14 + k * 14, y + 38, 6, paint(0xF4A6C0))
    rrect(c, x - 14, y + 50, x + 14, y + 80, 2, 0xB5A08A)


def plateau_the(c, x, y, t):
    c.drawOval(skia.Rect(x - 120, y + 10, x + 120, y + 70), paint(0xC9A24A))
    for dx in (-50, 30):
        rrect(c, x + dx - 18, y - 30, x + dx + 18, y + 34, 6, 0xF6EEDC, a=220)
        rrect(c, x + dx - 16, y - 10, x + dx + 16, y + 32, 5, 0xB5653A)
        for k in range(2):
            p = skia.Path()
            p.moveTo(x + dx - 6 + k * 10, y - 36)
            p.quadTo(x + dx + 4 + k * 10 + 6 * math.sin(t * 2 + k), y - 56, x + dx - 6 + k * 10, y - 76)
            c.drawPath(p, paint(0xFFFFFF, 160, stroke=3))
    c.drawOval(skia.Rect(x + 50, y + 22, x + 110, y + 48), paint(0xF3E6CC))
    for k in range(4):
        c.drawOval(skia.Rect(x + 56 + k * 12, y + 24, x + 70 + k * 12, y + 36), paint(0x6E3B1E))


def make_bien(film):
    def parc(c, t, d, m):
        park_bg(c, t)
        bench_pigeons(c, t, turn=ease((t - 1.6) / 0.4))
        k = ease(t / 2.4)
        ballon(c, lerp(600, 860, k), 470 - 10 * abs(math.sin(k * 9)) * (1 - k), rot=k * 8)
        casquette(c, 690, 490)
        for j in range(3):
            c.drawLine(600 + j * 14, 455 + j * 6, 660 + j * 14, 462 + j * 6, paint(0xBFAE90, stroke=3))
        r = ease((t - m['01'][1] + 2.2) / 1.0)
        if r > 0:
            bulle(c, 1010, lerp(760, 330, r), 1.1, thorn=1.0)

    def oiseau_part(c, t, d, m):
        branche(c, t)
        k = ease((t - m['03'][0] - 0.2) / 2.2)
        x, y = lerp(560, 1040, k), lerp(290, 130, k) - 60 * math.sin(k * math.pi)
        s = lerp(1.2, 0.25, k)
        if k < 0.97:
            oiseau(c, x, y, s, flap=t * 18 if k > 0 else 0)
        cloud(c, 1060, 140, 1.2)

    def rouleaux(c, t, d, m):
        vgrad(c, *BON_BG)
        c.drawRect(skia.Rect(0, 520, W, H), paint(0xD8B48A))
        a5 = ap(t, m, '05', 0.8)
        for k, x in enumerate((380, 640, 900)):
            rouleau(c, x, 360, k + 1)
            if a5 > 0:
                c.drawLine(640, 230, x, 268, paint(BORDEAUX, int(160 * a5), stroke=3))
        if a5 > 0:
            rrect(c, 180, 150, 1100, 222, 18, 0xFFFFFF, a=int(230 * a5))
            label(c, 'Celui qui croit en Allah et au Jour dernier…', 640, 200, 36, BORDEAUX, a=a5)

    def trois_conseils(c, t, d, m):
        vgrad(c, *BON_BG)
        c.drawRect(skia.Rect(0, 560, W, H), paint(0xD8B48A))
        o1, o2 = ap(t, m, '06'), ap(t, m, '07')
        rouleau(c, 280, 320, 1, open_k=o1, content=lambda c, x, y, t: deux_maisons(c, x, y, t), t=t)
        rouleau(c, 640, 320, 2, open_k=o2, content=lambda c, x, y, t: plateau_the(c, x, y, t), t=t)
        rouleau(c, 1000, 320, 3)
        a8 = ap(t, m, '08')
        label(c, '?', 1090, 240 + 6 * math.sin(t * 3), 90, BORDEAUX, a=a8)

    def parole(c, t, d, m):
        vgrad(c, *BON_BG)
        k = ease((t - 0.2) / 1.2)
        rouleau(c, 640, 320, 3, open_k=k, w=1040, h=420, number=False)
        if k > 0.95:
            a = ease((t - 1.4) / 0.6)
            parts1 = [('Que celui qui croit en Allah', BORDEAUX)]
            parts2 = [('et au Jour dernier ', BORDEAUX), ('dise du bien', ROUGE)]
            parts3 = [('ou ', BORDEAUX), ('se taise', ROUGE), ('.', BORDEAUX)]
            for j, parts in enumerate((parts1, parts2, parts3)):
                latin(c, parts, 640, 270 + j * 76, 50, a)
            label(c, 'Sahih al-Bukhari 6018 · Sahih Muslim 47', 640, 500, 26, 0x8A6A5A, a=ap(t, m, '11', 0.3))

    def chemins(c, t, d, m):
        park_bg(c, t)
        c.drawRect(skia.Rect(0, 420, W, H), paint(0x8CC98E))
        poly(c, [(600, 430), (680, 430), (300, H), (130, H)], 0xE4D6BC)
        poly(c, [(600, 430), (680, 430), (1150, H), (980, H)], 0xE4D6BC)
        for k in range(6):   # les fleurs à gauche
            c.drawCircle(130 + k * 40, 600 + (k % 2) * 20, 14, paint(0xF4A6C0))
        c.drawOval(skia.Rect(960, 560, 1240, 650), paint(0x7EC4E8))   # l'étang calme
        c.drawRect(skia.Rect(632, 300, 648, 520), paint(0x8D6440))
        a13, a14 = ap(t, m, '13'), ap(t, m, '14')
        poly(c, [(640, 320), (420, 320), (390, 350), (420, 380), (640, 380)], 0xC9A27A)
        poly(c, [(640, 392), (860, 392), (890, 422), (860, 452), (640, 452)], 0xC9A27A)
        label(c, 'dire du bien', 520, 362, 28, 0x5A3A22)
        label(c, 'se taire', 760, 434, 28, 0x5A3A22)
        bulle(c, 260, 480, 0.8, thorn=0, flower=a13, a=max(0.001, a13))
        bulle(c, 1080, 460, 0.8, thorn=0, a=max(0.001, a14), dotted=True)
        a15 = ap(t, m, '15')
        if a15 > 0:
            rrect(c, 560, 170, 860, 290, 6, 0xFFFFFF, a=int(255 * a15))
            for j, txt in enumerate(('dire du bien', 'se taire')):
                draw_text(c, txt, 590, 216 + j * 44, 28, INK, tf=TF_TITLE, a=int(255 * a15))
                check(c, 820, 206 + j * 44, 1.0, VERT_OK, a15)
            bulle(c, 560, 470, 0.55, thorn=1.0, a=1 - 0.7 * a15)

    def coran(c, t, d, m):
        vgrad(c, *BON_BG)
        v = json.load(open(os.path.join(DEPOT, 'assets', 'quran', 'cites', 'versets.json')))['references'][
            'Sourate al-Isra (17), verset 53']['versets'][0]
        debut = v[:v.index('\u06da')].strip()   # وَقُل لِّعِبَادِي يَقُولُواْ ٱلَّتِي هِيَ أَحۡسَنُ (texte exact)
        rrect(c, 150, 170, 1130, 560, 14, CREME)
        rrect(c, 164, 184, 1116, 546, 10, 0xC9A24A, stroke=5)
        red = clusters_of(debut, ' '.join(debut.split(' ')[3:]))   # ٱلَّتِي هِيَ أَحۡسَنُ
        arc(c, debut, 640, 390, 62, colored(BRUN, {cl: ROUGE for cl in red}), path=QFONT)
        label(c, 'Sourate al-Isra (17), verset 53', 640, 500, 30, BORDEAUX, a=ease((t - 0.6) / 0.6))

    def retour(c, t, d, m):
        park_bg(c, t)
        a19 = ap(t, m, '19', 1.4)
        bench_pigeons(c, t, turn=1.0, peck=a19)
        casquette(c, 690, 490)
        ballon(c, lerp(860, 770, a19), 480, rot=a19 * 3)
        r = ease((t - m['18'][0]) / 1.0) if '18' in m else 0
        if r > 0:
            bulle(c, 1010, lerp(760, 330, r), 1.1, thorn=1 - a19, flower=a19)

    def fin(c, t, d, m):
        vgrad(c, *BON_BG)
        c.drawLine(0, 300, 640, 270, paint(0x7A5236, stroke=22))
        nichoir(c, 460, 370, 0.8)
        k = ease((t - 0.2) / 1.4)
        oiseau(c, lerp(1100, 260, k), lerp(80, 250, k) + 40 * math.sin(k * math.pi), 1.0, flap=t * 18 if k < 1 else 0)
        lines = ['Je dis du bien,', 'ou je me tais.']
        for j, ln in enumerate(lines):
            sc = pop(t, 1.4 + j * 0.5, 0.4)
            if sc > 0:
                w = measure(ln, 64, TF_TITLE)
                c.save(); c.translate(780, 470 + j * 84); c.scale(sc, sc)
                draw_text(c, ln, -w / 2, 20, 64, ROUGE, tf=TF_TITLE)
                c.restore()

    def fig_chemins(c, t):
        c.drawRect(skia.Rect(632, 300, 648, 560), paint(0x8D6440))
        poly(c, [(640, 330), (430, 330), (400, 360), (430, 390), (640, 390)], 0xC9A27A)
        poly(c, [(640, 410), (850, 410), (880, 440), (850, 470), (640, 470)], 0xC9A27A)
        bulle(c, 300, 480, 0.7, thorn=0, flower=1.0)
        bulle(c, 980, 520, 0.7, thorn=0, dotted=True)

    return [
        ('01_parc', parc, ['01'], 0.8, 1.2, {}),
        ('02_oiseau', oiseau_part, ['02', '03'], 0.6, 1.4, {}),
        ('03_rouleaux', rouleaux, ['04', '05'], 0.6, 0.8, {}),
        ('04_conseils', trois_conseils, ['06', '07', '08', '09'], 0.4, 2.4, {}),
        ('05_parole', parole, ['10', '11'], 1.4, 1.0, {}),
        ('06_chemins', chemins, ['12', '13', '14', '15'], 0.6, 1.0, {}),
        ('07_coran', coran, ['16'], 0.6, 1.0, {}),
        ('08_retour', retour, ['17', '18', '19'], 0.6, 1.4, {}),
        ('09_retenir', fin, ['20'], 0.6, 2.0, dict(no_caption=True)),
        ('10_question', lambda c, t, d, m: question_card(c, t, ['Pourquoi se taire', 'est-il aussi un bon choix ?'],
                                                         fig_chemins), ['21'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


PLANS = {'arabe-al-solaire': make_solaire, 'arabe-tanwin': make_tanwin, 'arabe-ikhlas-seul': make_ikhlas,
         'bon-caractere-bien-ou-silence': make_bien}

if __name__ == '__main__':
    video = sys.argv[1]
    film = FilmIkhlas(video) if video == 'arabe-ikhlas-seul' else Film(video)
    scenes = film.build(PLANS[video](film))
    if sys.argv[2] == 'frames':
        from kit import save_png
        os.makedirs('/tmp/vid/frames', exist_ok=True)
        only = sys.argv[3].split(',') if len(sys.argv) > 3 else None
        for s in scenes:
            if only and not any(s.name.startswith(o) for o in only):
                continue
            for f in (0.35, 0.9):
                save_png(s, s.duration * f, f'/tmp/vid/frames/{video}_{s.name}_{f}.png')
        print(round(sum(s.duration for s in scenes), 1), 's')
    else:
        film.render(f'/tmp/vid/out_{video}', f'/tmp/vid/{video}.mp4')
