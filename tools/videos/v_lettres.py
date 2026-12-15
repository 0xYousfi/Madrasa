"""Les lettres ا ب ت ث, puis ج ح خ et د ذ — un petit cours en vidéo, d'après docs/storyboards/arabe-*.md.
La lettre est l'héroïne : on la voit, on l'entend, on la trace, on la répète, on la retrouve dans des mots.
Lettres dessinées avec la police Amiri ; les points sont posés à la main pour pouvoir les animer.
Usage : python3 v_lettres.py <id de la leçon> [frames|render]"""
import json
import math
import sys

import skia
import uharfbuzz as hb

from decors import ADAM, NOUR, adult, appear, kitchen, living_room, question_card, refrain
from film import DEPOT, GAP_VERSET, Film, duree_fichier
from kit import (F, W, H, C, INK, TF_TITLE, TF_TEXT, blink_at, clamp01, draw_arabic, draw_text, ease, kid, lerp,
                 measure, mix, motes, paint, poly, pop, vgrad)

ORANGE, PECHE = 0x9A4A0B, 0xFFEBD9
EAU = 0x7EC4E8
AMIRI = F + 'amiri.ttf'

# ---------- Lettres : formes et points ----------

_FONT = {}


def _font(path=AMIRI):
    if path not in _FONT:
        face = hb.Face(hb.Blob.from_file_path(path))
        _FONT[path] = (hb.Font(face), face.upem, skia.Typeface.MakeFromFile(path))
    return _FONT[path]


def shape(text, size, path=AMIRI):
    """[(glyphe, x, y, groupe)], largeur — groupe 0 = la première lettre (à droite)."""
    font, upem, tf = _font(path)
    buf = hb.Buffer()
    buf.add_str(text)
    buf.guess_segment_properties()
    hb.shape(font, buf, {})
    k = size / upem
    out, x = [], 0.0
    for info, pos in zip(buf.glyph_infos, buf.glyph_positions):
        out.append((info.codepoint, x + pos.x_offset * k, -pos.y_offset * k, info.cluster, pos.x_advance * k))
        x += pos.x_advance * k
    return out, x


def draw_word(c, text, cx, y, size, color=INK, hi=None, a=255, path=AMIRI):
    """Mot arabe centré ; la première lettre (à droite) en couleur hi."""
    gl, w = shape(text, size, path)
    tf = _font(path)[2]
    font = skia.Font(tf, size)
    if hi is not None:   # un surligneur doux derrière la première lettre
        xs = [(x, x + adv) for g, x, yy, cl, adv in gl if cl == 0 and adv > 0]
        if xs:
            x0, x1 = min(a for a, b in xs), max(b for a, b in xs)
            c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(cx - w / 2 + x0 - size * 0.06, y - size * 0.85,
                                                         cx - w / 2 + x1 + size * 0.06, y + size * 0.4),
                                              size * 0.12, size * 0.12), paint(0xF5A524, int(70 * a / 255)))
    for g, x, yy, cl, adv in gl:
        col = hi if (hi is not None and cl == 0) else color
        b = skia.TextBlobBuilder()
        b.allocRunPos(font, [g], [skia.Point(x, yy)])
        c.drawTextBlob(b.make(), cx - w / 2, y, paint(col, a))
    return w


def glyph_path(ch, size, path=AMIRI):
    gl, w = shape(ch, size, path)
    font = skia.Font(_font(path)[2], size)
    p = font.getPath(gl[0][0])
    return p, w


DOTLESS = {'alif': 'ا', 'ba': 'ٮ', 'ta': 'ٮ', 'tha': 'ٮ'}
DOTS = {'alif': (0, 'none'), 'ba': (1, 'below'), 'ta': (2, 'above'), 'tha': (3, 'above')}


def dot(c, x, y, s, color, a=255):
    """Un point de l'écriture arabe : un petit losange."""
    p = skia.Path()
    p.moveTo(x, y - s * 0.62); p.lineTo(x + s * 0.55, y); p.lineTo(x, y + s * 0.62); p.lineTo(x - s * 0.55, y)
    p.close()
    c.drawPath(p, paint(color, a))


def dot_places(bounds, n, where, size):
    """Positions des points d'une barque (ب ت ث) d'après la forme de la lettre."""
    cx = (bounds.left() + bounds.right()) / 2
    s = size * 0.095
    if where == 'below':
        return [(cx, bounds.bottom() + s * 1.3)], s
    y = bounds.top() + (bounds.bottom() - bounds.top()) * 0.18
    if n == 2:
        return [(cx - s * 0.75, y), (cx + s * 0.75, y)], s
    if n == 3:
        return [(cx - s * 0.75, y), (cx + s * 0.75, y), (cx, y - s * 1.25)], s
    return [(cx, y)], s


def letter(c, key, cx, base, size, color=ORANGE, reveal=1.0, dots=None, dot_a=None, ghost=False, a=255):
    """Dessine la lettre : reveal 0 → 1 (tracé de droite à gauche, ou de haut en bas pour l'alif) ;
    dots = nombre de points visibles ; dot_a = [opacité de chaque point] (sinon pleins)."""
    if key in HOOK:
        return hook_letter(c, key, cx, base, size, color, reveal, dots, dot_a, ghost, a)
    if key in PAIR:
        return pair_letter(c, key, cx, base, size, color, reveal, dot_a, ghost, a)
    p, w = glyph_path(DOTLESS[key], size)
    b = p.computeTightBounds()
    c.save()
    c.translate(cx - (b.left() + b.right()) / 2, base)
    if ghost:
        c.drawPath(p, paint(color, 50))
    if reveal > 0:
        c.save()
        if reveal < 1:
            if key == 'alif':
                c.clipRect(skia.Rect(b.left() - 20, b.top() - 20, b.right() + 20, lerp(b.top(), b.bottom(), reveal)))
            else:
                c.clipRect(skia.Rect(lerp(b.right(), b.left(), reveal), b.top() - 40, b.right() + 40, b.bottom() + 40))
        c.drawPath(p, paint(color, a))
        c.restore()
    n, where = DOTS[key]
    if n:
        places, s = dot_places(b, n, where, size)
        shown = n if dots is None else dots
        for k, (x, y) in enumerate(places[:shown]):
            da = 1.0 if dot_a is None else dot_a[k]
            if da > 0:
                dot(c, x, y, s, color, int(a * da))
    c.restore()
    return b


def pencil(c, x, y, ang=-35):
    c.save(); c.translate(x, y); c.rotate(ang)
    c.drawRect(skia.Rect(0, -9, 110, 9), paint(0xF2C14E))
    c.drawRect(skia.Rect(90, -9, 110, 9), paint(0xE8705F))
    poly(c, [(0, -9), (0, 9), (-22, 0)], 0xF5D7A8)
    poly(c, [(-14, -3), (-14, 3), (-22, 0)], 0x3A3A3A)
    c.restore()


def water(c, t, y, color=EAU):
    p = skia.Path()
    p.moveTo(0, y)
    for x in range(0, W + 20, 20):
        p.lineTo(x, y + 6 * math.sin(x / 60 + t * 2))
    p.lineTo(W, H); p.lineTo(0, H); p.close()
    c.drawPath(p, paint(color, 120))
    q = skia.Path()
    q.moveTo(0, y)
    for x in range(0, W + 20, 20):
        q.lineTo(x, y + 6 * math.sin(x / 60 + t * 2))
    c.drawPath(q, paint(color, stroke=5))


def label(c, txt, cx, y, size=44, color=ORANGE, a=255):
    tw = measure(txt, size, TF_TITLE)
    draw_text(c, txt, cx - tw / 2, y, size, color, tf=TF_TITLE, a=a)


def bubble(c, txt, x, y, sc, size=44):
    if sc <= 0:
        return
    tw = measure(txt, size, TF_TITLE)
    c.save(); c.translate(x, y); c.scale(sc, sc)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-tw / 2 - 26, -size, tw / 2 + 26, size * 0.55), 30, 30), paint(0xFFFFFF))
    poly(c, [(-18, size * 0.5), (6, size * 0.5), (-28, size * 1.2)], 0xFFFFFF)
    draw_text(c, txt, -tw / 2, size * 0.1, size, ORANGE, tf=TF_TITLE)
    c.restore()


def sparkles(c, t, a, cx=W / 2, cy=330, r=260, n=14):
    for i in range(n):
        ang = math.radians(i * 360 / n + t * 25)
        rr = r + 18 * math.sin(t * 3 + i)
        c.drawCircle(cx + math.cos(ang) * rr * 1.3, cy + math.sin(ang) * rr * 0.6, 4, paint(0xF5A524, int(200 * a)))


# ---------- Plans communs du cours ----------

def peach(c):
    vgrad(c, PECHE, 0xFFF8F1)


def intro(key):
    """La lettre apparaît en grand, avec son nom ; elle flotte comme une barque (ou se tient droite)."""
    def draw(c, t, d, m):
        peach(c)
        boat = key != 'alif'
        if boat:
            water(c, t, 560)
        sc = pop(t, 0.3, 0.5)
        if sc > 0:
            c.save(); c.translate(W / 2, 440); c.scale(sc, sc)
            if boat:
                c.rotate(3 * math.sin(t * 1.6))
            c.translate(-W / 2, -440)
            letter(c, key, W / 2, 440 + (6 * math.sin(t * 1.6) if boat else 0), 360)
            c.restore()
        label(c, key, W / 2, 660, 60, a=int(255 * appear(t, m, list(m)[0], 0.8)))
        if key == 'alif':   # « comme un bâton » : un bâton à côté
            k = appear(t, m, '03')
            if k > 0:
                c.save(); c.translate(900, 470); c.rotate(-4 + 3 * math.sin(t))
                c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-12, -300 * k, 12, 0), 12, 12), paint(0x9B7650))
                c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-12, -300 * k, -2, 0), 6, 6), paint(0xB48D62))
                c.restore()
    return draw


def trace(key, rid):
    """On trace la lettre ensemble : la forme en pointillé, le crayon, puis les points un par un."""
    def draw(c, t, d, m):
        peach(c)
        for y in (250, 470):   # lignes du cahier
            c.drawLine(140, y, W - 140, y, paint(0xF0C9A8, stroke=3))
        t0, t1 = m[rid]
        n = DOTS[key][0]
        body = clamp01((t - t0 - 0.3) / max((t1 - t0) * (0.55 if n else 0.85), 1))
        b = letter(c, key, W / 2, 470, 380, reveal=ease(body), dots=0, ghost=True)
        c.save(); c.translate(W / 2 - (b.left() + b.right()) / 2, 470)
        if body < 1:
            if key == 'alif':
                px, py = (b.left() + b.right()) / 2 + 20, lerp(b.top(), b.bottom(), ease(body))
            else:
                px, py = lerp(b.right(), b.left(), ease(body)), b.bottom() - (b.bottom() - b.top()) * 0.25
            pencil(c, px + 14, py - 14)
        # la flèche du sens d'écriture
        a = clamp01(1 - body * 2) * clamp01(t - t0)
        if a > 0:
            if key == 'alif':
                c.drawLine(b.right() + 70, b.top(), b.right() + 70, b.bottom() - 30, paint(0x2F7D5B, int(255 * a), stroke=8))
                poly(c, [(b.right() + 52, b.bottom() - 40), (b.right() + 88, b.bottom() - 40), (b.right() + 70, b.bottom())], 0x2F7D5B, int(255 * a))
            else:
                y = b.top() - 60
                c.drawLine(b.right(), y, b.left() + 30, y, paint(0x2F7D5B, int(255 * a), stroke=8))
                poly(c, [(b.left() + 40, y - 18), (b.left() + 40, y + 18), (b.left(), y)], 0x2F7D5B, int(255 * a))
        c.restore()
        if n:   # les points : un, deux, trois
            d0 = t0 + (t1 - t0) * 0.6
            span = (t1 - d0) / n
            al = [pop(t, d0 + k * span, 0.3) for k in range(n)]
            letter(c, key, W / 2, 470, 380, reveal=0, dots=n, dot_a=[min(1, x) for x in al])
            if t > d0 and body >= 1 and al[-1] < 1:
                k = min(n - 1, int((t - d0) / span))
                places, s = dot_places(b, n, DOTS[key][1], 380)
                px, py = places[k]
                pencil(c, W / 2 - (b.left() + b.right()) / 2 + px + 14, 470 + py - 14)
    return draw


def repeat(key, rid):
    """« Répète après moi » : la lettre et des ondes de son, puis « À toi ! » et un silence pour l'enfant."""
    def draw(c, t, d, m):
        peach(c)
        t0, t1 = m[rid]
        letter(c, key, W / 2, 470, 340)
        speak = t0 + (t1 - t0) * 0.6 <= t <= t1 + 0.3
        for r in range(4):
            rr = 210 + r * 40 + ((t * 80) % 40)
            a = int(180 * (1 - (rr - 210) / 160)) if speak else 0
            for side in (-1, 1):
                q = skia.Path()
                st = -30 if side > 0 else 150
                q.addArc(skia.Rect(W / 2 - rr, 330 - rr, W / 2 + rr, 330 + rr), st, 60)
                c.drawPath(q, paint(ORANGE, a, stroke=6))
        k = pop(t, t1 + 0.5)
        if k > 0:
            bubble(c, 'À toi !', 1010, 160, k, 50)
            for i in range(3):   # le temps de répéter
                a = clamp01((t - t1 - 0.8 - i * 0.6) / 0.3)
                c.drawCircle(980 + i * 30, 240, 9, paint(ORANGE, int(255 * a)))
    return draw


def direction(c, t, d, m):
    """« On lit de droite à gauche » : trois cases numérotées 1, 2, 3 depuis la droite, et une flèche."""
    peach(c)
    for k in range(3):
        sc = pop(t, 0.4 + k * 0.4)
        if sc <= 0:
            continue
        x = 960 - k * 320
        c.save(); c.translate(x, 330); c.scale(sc, sc)
        col = ORANGE if k == 0 else 0xD9B79A
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-120, -120, 120, 120), 24, 24), paint(0xFFFFFF))
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-120, -120, 120, 120), 24, 24), paint(col, stroke=8))
        label(c, str(k + 1), 0, 40, 110, col)
        c.restore()
    a = clamp01((t - 1.8) / 0.4)
    if a > 0:
        x1 = lerp(1100, 180, ease((t - 1.8) / 2))
        c.drawLine(1100, 520, x1, 520, paint(0x2F7D5B, int(255 * a), stroke=10))
        poly(c, [(x1 + 30, 498), (x1 + 30, 542), (x1 - 10, 520)], 0x2F7D5B, int(255 * a))
    if t > 1.0:
        c.save(); c.translate(960, 180 + 8 * math.sin(t * 4))   # la flèche « on commence ici »
        poly(c, [(-22, -40), (22, -40), (0, 0)], 0xF5A524)
        c.restore()


def word_card(word, rid, picture, cx=W / 2, after=0.0, size=150):
    """Le mot s'écrit ; sa première lettre (à droite) en couleur ; le dessin à côté."""
    def draw(c, t, d, m):
        a = appear(t, m, rid, after)
        if a <= 0:
            return
        sc = pop(t, m[rid][0] + after)
        c.save(); c.translate(cx, 420); c.scale(sc * 0.88, sc * 0.88)
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-260, -230, 260, 230), 30, 30), paint(0xFFFFFF))
        draw_word(c, word, 0, -40, size, INK, hi=ORANGE)
        c.save(); c.translate(0, 120); picture(c, t); c.restore()
        c.restore()
    return draw


def assad_hamza(c, t, d, m):
    """أَسَد et son lion ; puis la hamza ء de l'alif surlignée en vert (08b) ; puis أُمّ, maman (08c)."""
    peach(c)
    k = ease(clamp01((t - m['08c'][0]) / 0.8)) if '08c' in m else 0.0
    cards = [('أَسَد', '08', lion, lerp(W / 2, 900, k), 1.0)]
    if k > 0:
        cards.append(('أُمّ', '08c', heart, 380, k))
    for word, rid, picture, cx, a in cards:
        sc = pop(t, m[rid][0]) * 0.88 if rid in m else 0.88
        if sc <= 0:
            continue
        c.save(); c.translate(cx, 420); c.scale(sc, sc)
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-260, -230, 260, 230), 30, 30), paint(0xFFFFFF, int(255 * a)))
        draw_word(c, word, 0, -40, 150, INK if a >= 1 else INK & 0xFFFFFF, hi=ORANGE, a=int(255 * a))
        c.save(); c.translate(0, 120); picture(c, t); c.restore()
        hb_a = appear(t, m, '08b', 0.2) if '08b' in m else 0.0
        if hb_a > 0:   # la hamza, en vert, au-dessus de l'alif (la première lettre, à droite)
            gl, w = shape(word, 150)
            font = skia.Font(_font()[2], 150)
            tops = []
            for g, x, yy, cl, adv in gl:
                if cl == 0:
                    r = font.getPath(g).computeTightBounds()
                    if r.width() > 0:
                        tops.append((x + r.left(), x + r.right(), yy + r.top()))
            if tops:
                x0, x1, top = min(q[0] for q in tops), max(q[1] for q in tops), min(q[2] for q in tops)
                hx, hy = -w / 2 + (x0 + x1) / 2, -40 + top + 22
                c.drawCircle(hx, hy, 34, paint(0x26A05E, int(255 * hb_a), stroke=7))
        c.restore()
    hb_a = appear(t, m, '08b', 0.6) if '08b' in m else 0.0
    if hb_a > 0 and k < 1:
        a = hb_a * (1 - k)
        draw_word(c, 'ء', 1150, 330, 130, 0x26A05E, a=int(255 * a))
        label(c, 'hamza', 1150, 420, 40, 0x26A05E, a=int(255 * a))


def heart(c, t):
    p = skia.Path(); p.moveTo(0, 50); p.cubicTo(-80, -10, -40, -70, 0, -30); p.cubicTo(40, -70, 80, -10, 0, 50)
    c.drawPath(p, paint(0xE8705F))


def two_words(w1, w2):
    def draw(c, t, d, m):
        peach(c)
        w1(c, t, d, m)
        w2(c, t, d, m)
    return draw


# ---------- Petits dessins ----------

def lion(c, t):
    for k in range(14):
        a = math.radians(k * 360 / 14)
        c.drawCircle(math.cos(a) * 62, math.sin(a) * 62, 26, paint(0xC9772B))
    c.drawCircle(0, 0, 58, paint(0xF2B85C))
    for s in (-1, 1):
        c.drawCircle(s * 22, -12, 7, paint(INK))
    c.drawOval(skia.Rect(-14, 6, 14, 22), paint(0x8A4B2A))
    q = skia.Path(); q.addArc(skia.Rect(-18, 10, 18, 36), 20, 140)
    c.drawPath(q, paint(0x8A4B2A, stroke=4))


def door(c, t):
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-55, -70, 55, 80), 50, 50), paint(0x9C6B40))
    c.drawRect(skia.Rect(-55, 0, 55, 80), paint(0x9C6B40))
    c.drawCircle(30, 20, 7, paint(0xF2C14E))


def house(c, t):
    c.drawRect(skia.Rect(-70, -20, 70, 80), paint(0xF5B971))
    poly(c, [(-90, -15), (0, -85), (90, -15)], 0xE8705F)
    c.drawRect(skia.Rect(-18, 20, 18, 80), paint(0x9C6B40))
    c.drawRect(skia.Rect(30, 0, 58, 26), paint(0xBFE3F2))


def date_fruit(c, t, x=0, y=0, s=1.0):
    c.drawOval(skia.Rect(x - 26 * s, y - 50 * s, x + 26 * s, y + 50 * s), paint(0x7A3B1E))
    c.drawOval(skia.Rect(x - 12 * s, y - 38 * s, x - 2 * s, y + 10 * s), paint(0xA0582E))


def dates(c, t):
    for k, x in enumerate((-60, 0, 60)):
        c.save(); c.translate(x, 0); c.rotate(-20 + k * 20)
        date_fruit(c, t)
        c.restore()


def fig(c, t):
    p = skia.Path()
    p.moveTo(0, -80); p.cubicTo(30, -60, 75, 10, 50, 55); p.cubicTo(30, 85, -30, 85, -50, 55); p.cubicTo(-75, 10, -30, -60, 0, -80)
    c.drawPath(p, paint(0x6A3E7A))
    c.drawRect(skia.Rect(-5, -96, 5, -76), paint(0x5E7A3A))
    c.drawOval(skia.Rect(-24, -20, -8, 30), paint(0x8E5BA0))


def three(c, t):
    label(c, '3', 0, 60, 150, 0x2F7D5B)


# ---------- Les situations ----------

def sit_grandpere(c, t, d, m):
    """Adam regarde son grand-père lire le Coran ; des lettres s'envolent du livre."""
    living_room(c, t, light=0.3)
    adult(c, 560, 640, 1.1, 0xE7B48C, 0xE6E6E6, 0x6B7B8C, beard=True, look=0.3, blink=blink_at(t, 0.5),
          bob=math.sin(t * 1.4) * 0.8)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(500, 540, 620, 590), 6, 6), paint(0x2F7D5B))   # le Mushaf ouvert
    c.drawRect(skia.Rect(507, 545, 557, 585), paint(0xFFFDF5))
    c.drawRect(skia.Rect(563, 545, 613, 585), paint(0xFFFDF5))
    kid(c, 780, 640, 0.95, look=-0.7, blink=blink_at(t, 1.3), bob=math.sin(t * 2), **ADAM)
    for k, ch in enumerate('ابتثجحخدذرزسشصضطظعغفقكلمنهوي'):
        f = ((t * 0.12 + k / 28) % 1)
        x = 560 + 240 * math.sin(k * 2.1) * math.sqrt(f)
        y = 540 - f * 420
        draw_word(c, ch, x, y, 34, ORANGE, a=int(220 * math.sin(math.pi * f)))
    q = pop(t, m['01'][1] - 2.0)
    if q > 0:
        bubble(c, '?', 860, 330, q, 60)


def sit_bismillah(c, t, d, m):
    """Nour dit « Bismillah » avant de manger ; Adam se demande comment ça s'écrit."""
    kitchen(c, t)
    kid(c, 860, 640, 0.95, look=-0.4, blink=blink_at(t, 0.6), mood='happy', **NOUR)
    kid(c, 1060, 640, 0.95, look=-0.6, blink=blink_at(t, 1.6), **ADAM)
    k = pop(t, 0.6)
    if k > 0 and t < m['01'][0] + (m['01'][1] - m['01'][0]) * 0.55:
        bubble(c, 'Bismillah !', 820, 330, k, 40)
    q = pop(t, m['01'][1] - 2.4)
    if q > 0:
        bubble(c, '?', 1100, 340, q, 60)


def sit_dattes(c, t, d, m):
    """Une boîte de dattes sur la table, un mot arabe sur l'étiquette."""
    vgrad(c, 0xFFF6E6, 0xFBEBD0, 0, 420)
    c.drawRect(skia.Rect(0, 420, W, H), paint(0xB5804D))
    z = 1 + 0.1 * ease(t / d)
    c.save(); c.translate(W / 2, 470); c.scale(z, z)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-300, -140, 300, 120), 18, 18), paint(0xE9C39B))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-300, -140, 300, -100), 18, 18), paint(0xD6A877))
    for k in range(7):
        c.save(); c.translate(-240 + k * 80, 60); c.rotate(10 * math.sin(k))
        date_fruit(c, t, 0, 0, 0.8)
        c.restore()
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-150, -90, 150, 10), 14, 14), paint(0xFFFDF5))
    draw_word(c, 'تَمْر', 0, -10, 90, INK, hi=ORANGE if t > m['01'][1] - 2.2 else None)
    c.restore()


def sit_compter(c, t, d, m):
    """Adam et papa comptent sur leurs doigts ; papa écrit « trois » au tableau."""
    vgrad(c, 0xF3EBDD, 0xEADFCB, 0, 480)
    c.drawRect(skia.Rect(0, 480, W, H), paint(0xD9C3A0))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(640, 80, 1180, 400), 14, 14), paint(0x2E5E4E))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(640, 80, 1180, 400), 14, 14), paint(0x9C7A52, stroke=12))
    adult(c, 560, 640, 1.1, 0xE7B48C, 0x3B2A20, 0x4C7BD0, beard=True, look=0.5, blink=blink_at(t, 0.5), mood='happy')
    kid(c, 300, 640, 0.95, look=0.5, blink=blink_at(t, 1.2), mood='happy', **ADAM)
    t0, t1 = m['01']
    for k, n in enumerate(('1', '2')):
        sc = pop(t, t0 + 1.8 + k * 0.9)
        if sc > 0 and t < t0 + 5.5:
            bubble(c, n, 300 + k * 120, 300, sc, 50)
    w = clamp01((t - t0 - (t1 - t0) * 0.45) / 1.5)
    if w > 0:
        c.save()
        c.clipRect(skia.Rect(lerp(1180, 640, w), 80, 1180, 400))
        draw_word(c, 'ثَلَاثَة', 910, 300, 130, 0xFFFFFF, hi=0xF5C16C if t > t1 - 2.0 else 0xFFFFFF)
        c.restore()


# ---------- Plans propres à certaines lettres ----------

def allah_word(c, t, d, m):
    peach(c)
    a = appear(t, m, '07')
    draw_word(c, 'الله', W / 2, 420, 260, INK, hi=ORANGE, a=int(255 * a))
    sparkles(c, t, a * (0.5 + 0.5 * math.sin(t * 3)))


BASMALA = json.load(open(f'{DEPOT}/assets/quran/1.json'))['verses'][0]


def basmala(film):
    def draw(c, t, d, m):
        vgrad(c, PECHE, 0xFFF8F1)
        ps = film.morceaux('07')
        tv = m['07'][0]
        for p in ps:
            dd = duree_fichier(p)
            if '/quran/' in p:
                v0, v1 = tv, tv + dd
            tv += dd + GAP_VERSET
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(110, 250, W - 110, 480), 26, 26), paint(0xFFFDF5))
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(122, 262, W - 122, 468), 20, 20), paint(0xC9A24A, stroke=4))
        g = 0.5 + 0.5 * math.sin(t * 4)
        w = draw_word(c, BASMALA, W / 2, 400, 84, INK, hi=mix(ORANGE, 0xF5A524, g), path=F + 'amiri_quran.ttf')
        if v0 <= t <= v1 + 0.3:
            k = clamp01((t - v0 - 0.3) / max(v1 - v0 - 0.6, 1))
            c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(W / 2 + w / 2 - w * k, 430, W / 2 + w / 2, 437), 3, 3), paint(0xF5A524))
        # une flèche montre la première lettre, à droite
        c.save(); c.translate(W / 2 + w / 2 - 40, 210 + 8 * math.sin(t * 4))
        poly(c, [(-22, -40), (22, -40), (0, 0)], 0xF5A524)
        c.restore()
    return draw


def points_change(c, t, d, m):
    """ب, puis son point s'efface et deux points descendent au-dessus : ت."""
    peach(c)
    water(c, t, 560)
    t0, t1 = m['03']
    mid = t0 + (t1 - t0) * 0.45
    fade = 1 - clamp01((t - mid) / 0.8)
    c.save(); c.translate(W / 2, 440); c.rotate(3 * math.sin(t * 1.6)); c.translate(-W / 2, -440)
    letter(c, 'ba', W / 2, 440, 380, dot_a=[fade])
    drop = [clamp01((t - mid - 1.0 - k * 0.6) / 0.6) for k in range(2)]
    p, _ = glyph_path(DOTLESS['ta'], 380)
    b = p.computeTightBounds()
    places, s = dot_places(b, 2, 'above', 380)
    for k, (x, y) in enumerate(places):
        if drop[k] > 0:
            yy = lerp(y - 300, y, ease(drop[k]))
            dot(c, W / 2 - (b.left() + b.right()) / 2 + x, 440 + yy, s, ORANGE)
    c.restore()
    if drop[1] >= 1:
        label(c, 'ta', W / 2, 660, 60)


def three_dots(c, t, d, m):
    peach(c)
    water(c, t, 560)
    t0, t1 = m['05']
    al = [clamp01((t - t0 - 0.6 - k * 0.9) / 0.6) for k in range(3)]
    c.save(); c.translate(W / 2, 440); c.rotate(3 * math.sin(t * 1.6)); c.translate(-W / 2, -440)
    p, _ = glyph_path(DOTLESS['tha'], 380)
    b = p.computeTightBounds()
    letter(c, 'tha', W / 2, 440, 380, dots=0)
    places, s = dot_places(b, 3, 'above', 380)
    for k, (x, y) in enumerate(places):
        if al[k] > 0:
            dot(c, W / 2 - (b.left() + b.right()) / 2 + x, 440 + lerp(y - 300, y, ease(al[k])), s, ORANGE)
    c.restore()


def mouth(c, t, d, m):
    """Un schéma de profil : les dents, le bout de la langue entre elles, un petit souffle."""
    peach(c)
    c.save(); c.translate(520, 360)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-260, -170, 120, 170), 120, 120), paint(0xF4C9B8))   # la bouche, en coupe
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-230, -60, 110, 60), 50, 50), paint(0x8E3B46))
    for k in range(3):   # dents du haut et du bas
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(60 - k * 34, -62, 88 - k * 34, -18), 8, 8), paint(0xFFFFFF))
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(60 - k * 34, 18, 88 - k * 34, 62), 8, 8), paint(0xFFFFFF))
    out = appear(t, m, '03', 0.5)
    tip = 70 + 50 * out
    p = skia.Path()   # la langue, qui avance entre les dents
    p.moveTo(-200, 40); p.cubicTo(-120, -20, 0, -14, tip, -4); p.cubicTo(tip + 14, 0, tip + 14, 8, tip, 12)
    p.cubicTo(0, 24, -120, 50, -200, 50); p.close()
    c.drawPath(p, paint(0xE36F7E))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-262, -172, 122, 172), 120, 120), paint(0xC98E7A, stroke=6))
    c.restore()
    if out > 0.8:   # le souffle
        for k in range(4):
            f = ((t * 0.8 + k / 4) % 1)
            x = 680 + f * 360
            c.drawLine(x, 360 - 40 + k * 26, x + 60, 360 - 40 + k * 26, paint(0x7EC4E8, int(220 * (1 - f)), stroke=6))
    letter(c, 'tha', 1050, 300, 170)


def thalatha(c, t, d, m):
    peach(c)
    t0, t1 = m['07']
    a = clamp01((t - t0 - 1.6) / 0.6)
    if a > 0:
        g = 0.5 + 0.5 * math.sin(t * 4)
        draw_word(c, 'ثَلَاثَة', W / 2 + 120, 400, 220, INK, hi=mix(ORANGE, 0xF5A524, g), a=int(255 * a))
    b = clamp01((t - t0 - (t1 - t0) * 0.5) / 0.5)
    if b > 0:
        label(c, '3', 260, 440, 220, 0x2F7D5B, a=int(255 * b))
        for k in range(3):
            sc = pop(t, t0 + (t1 - t0) * 0.6 + k * 0.4)
            if sc > 0:
                dot(c, 200 + k * 60, 520, 26 * sc, ORANGE)
    q = pop(t, t0 + 0.4)
    if q > 0 and a <= 0:
        bubble(c, '?', W / 2, 360, q, 90)


def family(c, t, d, m):
    """Les trois barques ب ت ث côte à côte ; chacune s'allume quand on la nomme."""
    peach(c)
    water(c, t, 570)
    t0, t1 = m['09']
    keys = ['ba', 'ta', 'tha']
    for k, key in enumerate(keys):   # de droite à gauche : ب, ت, ث
        x = 960 - k * 330
        sc = pop(t, 0.4 + k * 0.4)
        if sc <= 0:
            continue
        on = '09' in m and t0 + (t1 - t0) * k / 3 <= t < t0 + (t1 - t0) * (k + 1) / 3 + 0.3
        col = ORANGE if on or t > t1 else 0xC9A58C
        c.save(); c.translate(x, 430 + 5 * math.sin(t * 1.6 + k)); c.rotate(3 * math.sin(t * 1.6 + k)); c.scale(sc, sc)
        letter(c, key, 0, 0, 230, color=col)
        c.restore()
        label(c, str(k + 1), x, 640, 50, col)


def figure(key):
    def f(c, t):
        kid(c, 640, 680, 1.05, look=0.2, blink=blink_at(t, 0.4), bob=math.sin(t * 2), **ADAM)
    return f


# ---------- La famille du crochet : ج ح خ ----------

HOOK = {'jim': 'ج', 'ha': 'ح', 'kha': 'خ'}
_HOOK_DOT = {}


def hook_dot(key, size):
    """Le point de ج ou خ, pris dans la police elle-même : la lettre moins le crochet ح."""
    if key == 'ha':
        return None
    k = (key, size)
    if k not in _HOOK_DOT:
        pj, _ = glyph_path(HOOK[key], size)
        ph, _ = glyph_path('ح', size)
        _HOOK_DOT[k] = skia.Op(pj, ph, skia.PathOp.kDifference_PathOp)
    return _HOOK_DOT[k]


def hook_letter(c, key, cx, base, size, color=ORANGE, reveal=1.0, dots=None, dot_a=None, ghost=False, a=255,
                drop=0.0):
    """Le crochet ح (tracé de droite à gauche), puis le point de ج ou de خ ; drop : le point tombe d'en haut."""
    p, _ = glyph_path('ح', size)
    b = p.computeTightBounds()
    c.save()
    c.translate(cx - (b.left() + b.right()) / 2, base)
    if ghost:
        c.drawPath(p, paint(color, 50))
    if reveal > 0:
        c.save()
        if reveal < 1:
            c.clipRect(skia.Rect(lerp(b.right() + 10, b.left() - 10, reveal), b.top() - 200, b.right() + 40, b.bottom() + 40))
        c.drawPath(p, paint(color, a))
        c.restore()
    d = hook_dot(key, size)
    if d is not None and (dots is None or dots > 0):
        da = 1.0 if dot_a is None else dot_a[0]
        if da > 0:
            c.save(); c.translate(0, -drop)
            c.drawPath(d, paint(color, int(a * da)))
            c.restore()
    c.restore()
    return b


def sit_affiche(c, t, d, m):
    """Une affiche au mur avec ج ح خ ; Lina la regarde ; les points clignotent l'un après l'autre."""
    vgrad(c, 0xF6EEDD, 0xEEDFC4, 0, 500)
    c.drawRect(skia.Rect(0, 500, W, H), paint(0xD9C3A0))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(300, 70, 1060, 400), 16, 16), paint(0xFFFDF5))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(300, 70, 1060, 400), 16, 16), paint(0xE2B45A, stroke=8))
    on = int(t * 1.2) % 3 if t > m['01'][0] + (m['01'][1] - m['01'][0]) * 0.6 else -1
    for k, key in enumerate(('jim', 'ha', 'kha')):   # de droite à gauche
        hook_letter(c, key, 900 - k * 220, 270, 150, ORANGE if on in (-1, k) else 0xD9B79A)
    kid(c, 1120, 660, 1.0, look=-0.8, blink=blink_at(t, 0.5), bob=math.sin(t * 2),
        skin=0xC99A73, hair=0x2B1D14, shirt=0x8E6CC9, pants=0x4A3F7A, hair_style='long')


def hook_intro(c, t, d, m):
    """Le crochet apparaît, tout seul, et se balance un peu."""
    peach(c)
    sc = pop(t, 0.3, 0.5)
    if sc > 0:
        c.save(); c.translate(W / 2, 360); c.scale(sc, sc); c.rotate(3 * math.sin(t * 1.4)); c.translate(-W / 2, -360)
        hook_letter(c, 'ha', W / 2, 330, 330, dots=0)
        c.restore()
    for k in range(3):   # trois petites places vides : la famille
        x = 900 - k * 280
        a = clamp01((t - 1.6 - k * 0.3) / 0.4)
        c.drawCircle(x, 650, 12, paint(ORANGE, int(120 * a)))


def hook_word(key, rid, rid_word, word, picture, name):
    """La lettre à gauche (son point arrive), son nom ; puis le mot et son dessin à droite."""
    def draw(c, t, d, m):
        peach(c)
        t0 = m[rid][0] if rid in m else -10.0
        fall = clamp01((t - t0 - 0.4) / 0.8)
        hook_letter(c, key, 340, 360, 300, dot_a=[clamp01(fall * 3)], drop=(1 - ease(fall)) * 260)
        label(c, name, 340, 660, 60, a=int(255 * clamp01((t - t0) / 0.5)))
        if key == 'ha':   # le souffle (fort, gorge serrée)
            for k in range(4):
                f = ((t * 0.6 + k / 4) % 1)
                c.drawLine(520 + f * 120, 300 + k * 24, 560 + f * 120, 300 + k * 24, paint(0x7EC4E8, int(200 * (1 - f)), stroke=5))
        if rid_word in m:
            word_card(word, rid_word, picture, cx=900, size=130)(c, t, d, m)
    return draw


def camel_icon(c, t):
    col = 0xC99A6B
    for lx in (-40, -22, 28, 44):
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(lx - 5, -10, lx + 5, 50), 5, 5), paint(0xA97E55))
    c.drawOval(skia.Rect(-62, -50, 66, 0), paint(col))
    c.drawOval(skia.Rect(-30, -78, 30, -30), paint(col))
    p = skia.Path()
    p.moveTo(52, -36); p.cubicTo(80, -60, 74, -90, 90, -96); p.lineTo(112, -92); p.lineTo(112, -80)
    p.cubicTo(98, -80, 92, -52, 66, -10); p.close()
    c.drawPath(p, paint(col))
    c.drawCircle(102, -90, 3, paint(INK))


def milk_glass(c, t):
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-40, -80, 40, 60), 10, 10), paint(0xDDEBF2))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-34, -50, 34, 54), 8, 8), paint(0xFFFFFF))
    c.drawOval(skia.Rect(-34, -58, 34, -42), paint(0xF7F7F7))


def bread(c, t):
    c.drawOval(skia.Rect(-100, -50, 100, 50), paint(0xD99A52))
    c.drawOval(skia.Rect(-80, -40, 80, 30), paint(0xE8B470))
    for k in range(3):
        c.drawLine(-40 + k * 40, -22, -20 + k * 40, 8, paint(0xC07A3A, stroke=5))


def trace_hooks(c, t, d, m):
    """« Traçons-les » : les trois crochets se tracent ensemble, puis les points se posent."""
    peach(c)
    for y in (250, 470):
        c.drawLine(100, y, W - 100, y, paint(0xF0C9A8, stroke=3))
    t0, t1 = m['12']
    body = ease(clamp01((t - t0 - 0.2) / max((t1 - t0) * 0.55, 1)))
    for k, key in enumerate(('jim', 'ha', 'kha')):
        x = 960 - k * 320
        dot = pop(t, t0 + (t1 - t0) * 0.6 + k * 0.5)
        hook_letter(c, key, x, 380, 230, reveal=body, dots=1, dot_a=[min(1, dot) if body >= 1 else 0], ghost=True)
    if body < 1:
        pencil(c, lerp(1060, 860, body) - 0 * body, 330)


def hook_family(c, t, d, m):
    """Les trois lettres côte à côte ; chacune s'allume quand on la nomme ; le point clignote."""
    peach(c)
    t0, t1 = m['13']
    for k, key in enumerate(('jim', 'ha', 'kha')):
        x = 960 - k * 320
        sc = pop(t, 0.3 + k * 0.4)
        if sc <= 0:
            continue
        g = 0.5 + 0.5 * math.sin(t * 5 + k)
        c.save(); c.translate(x, 360); c.scale(sc, sc); c.translate(-x, -360)
        hook_letter(c, key, x, 360, 240, dot_a=[0.55 + 0.45 * g])
        c.restore()
        label(c, ('djim', 'ha', 'kha')[k], x, 640, 50)


def fig_lina(c, t):
    kid(c, 640, 680, 1.05, look=0.2, blink=blink_at(t, 0.4), bob=math.sin(t * 2),
        skin=0xC99A73, hair=0x2B1D14, shirt=0x8E6CC9, pants=0x4A3F7A, hair_style='long')


# ---------- Le petit coin : د ذ ----------

PAIR = {'dal': ('د', 'د'), 'dhal': ('د', 'ذ')}
_PAIR_DOT = {}


def pair_dot(key, size):
    """Le point de ذ, pris dans la police : ذ moins د."""
    base, full = PAIR[key]
    if base == full:
        return None
    k = (key, size)
    if k not in _PAIR_DOT:
        pf, _ = glyph_path(full, size)
        pb, _ = glyph_path(base, size)
        _PAIR_DOT[k] = skia.Op(pf, pb, skia.PathOp.kDifference_PathOp)
    return _PAIR_DOT[k]


def pair_letter(c, key, cx, base, size, color=ORANGE, reveal=1.0, dot_a=None, ghost=False, a=255, drop=0.0):
    p, _ = glyph_path(PAIR[key][0], size)
    b = p.computeTightBounds()
    c.save()
    c.translate(cx - (b.left() + b.right()) / 2, base)
    if ghost:
        c.drawPath(p, paint(color, 50))
    if reveal > 0:
        c.save()
        if reveal < 1:
            c.clipRect(skia.Rect(lerp(b.right() + 10, b.left() - 10, reveal), b.top() - 200, b.right() + 40, b.bottom() + 40))
        c.drawPath(p, paint(color, a))
        c.restore()
    d = pair_dot(key, size)
    if d is not None:
        da = 1.0 if dot_a is None else dot_a[0]
        if da > 0:
            c.save(); c.translate(0, -drop)
            c.drawPath(d, paint(color, int(a * da)))
            c.restore()
    c.restore()
    return b


def sit_chocolats(c, t, d, m):
    """Une boîte de chocolats, un mot arabe en lettres d'or ; Lina la regarde."""
    vgrad(c, 0xFFF6E6, 0xFBEBD0, 0, 420)
    c.drawRect(skia.Rect(0, 420, W, H), paint(0xB5804D))
    z = 1 + 0.08 * ease(t / d)
    c.save(); c.translate(560, 450); c.scale(z, z)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-280, -150, 280, 120), 20, 20), paint(0x5A2E1E))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-262, -132, 262, 102), 14, 14), paint(0xC9A24A, stroke=5))
    g = 0.6 + 0.4 * math.sin(t * 3)
    draw_word(c, 'ذَهَب', 0, 10, 130, mix(0xC9A24A, 0xFFE08A, g))
    c.restore()
    kid(c, 1080, 660, 1.0, look=-0.8, blink=blink_at(t, 0.5), bob=math.sin(t * 2),
        skin=0xC99A73, hair=0x2B1D14, shirt=0x8E6CC9, pants=0x4A3F7A, hair_style='long')


def pair_intro(c, t, d, m):
    peach(c)
    sc = pop(t, 0.3, 0.5)
    if sc > 0:
        c.save(); c.translate(W / 2, 360); c.scale(sc, sc); c.translate(-W / 2, -360)
        pair_letter(c, 'dal', W / 2, 430, 380)
        c.restore()
    for k in range(2):
        a = clamp01((t - 1.4 - k * 0.3) / 0.4)
        c.drawCircle(760 - k * 280, 660, 12, paint(ORANGE, int(120 * a)))


def pair_word(key, rid, rid_word, word, picture, name):
    def draw(c, t, d, m):
        peach(c)
        t0 = m[rid][0] if rid in m else -10.0
        fall = clamp01((t - t0 - 0.4) / 0.8)
        pair_letter(c, key, 340, 430, 330, dot_a=[clamp01(fall * 3)], drop=(1 - ease(fall)) * 260)
        label(c, name, 340, 660, 60, a=int(255 * clamp01((t - t0) / 0.5)))
        if rid_word in m:
            word_card(word, rid_word, picture, cx=900, size=130)(c, t, d, m)
    return draw


def mouth_dhal(c, t, d, m):
    """Comme pour ث : la langue entre les dents ; puis la voix (des ondes dans la gorge)."""
    peach(c)
    c.save(); c.translate(520, 360)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-260, -170, 120, 170), 120, 120), paint(0xF4C9B8))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-230, -60, 110, 60), 50, 50), paint(0x8E3B46))
    for k in range(3):
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(60 - k * 34, -62, 88 - k * 34, -18), 8, 8), paint(0xFFFFFF))
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(60 - k * 34, 18, 88 - k * 34, 62), 8, 8), paint(0xFFFFFF))
    out = appear(t, m, '07', 0.5)
    tip = 70 + 50 * out
    p = skia.Path()
    p.moveTo(-200, 40); p.cubicTo(-120, -20, 0, -14, tip, -4); p.cubicTo(tip + 14, 0, tip + 14, 8, tip, 12)
    p.cubicTo(0, 24, -120, 50, -200, 50); p.close()
    c.drawPath(p, paint(0xE36F7E))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-262, -172, 122, 172), 120, 120), paint(0xC98E7A, stroke=6))
    voice = appear(t, m, '08')
    if voice > 0:   # la voix : des ondes qui vibrent dans la gorge
        for r in range(3):
            rr = 20 + r * 18 + ((t * 40) % 18)
            q = skia.Path()
            q.addArc(skia.Rect(-200 - rr, 120 - rr, -200 + rr, 120 + rr), 200, 140)
            c.drawPath(q, paint(ORANGE, int(220 * voice * (1 - rr / 80)), stroke=5))
    c.restore()
    letter(c, 'dhal', 1050, 330, 170)


def bear(c, t):
    c.drawCircle(-46, -56, 22, paint(0x8B5A3C)); c.drawCircle(46, -56, 22, paint(0x8B5A3C))
    c.drawCircle(0, 0, 70, paint(0x9C6B48))
    c.drawOval(skia.Rect(-30, 6, 30, 46), paint(0xD9B08A))
    c.drawCircle(-24, -14, 7, paint(INK)); c.drawCircle(24, -14, 7, paint(INK))
    c.drawOval(skia.Rect(-10, 12, 10, 24), paint(INK))


def gold(c, t):
    for k, (x, y) in enumerate(((-60, 20), (60, 20), (0, -30))):
        poly(c, [(x - 60, y + 30), (x + 60, y + 30), (x + 44, y - 20), (x - 44, y - 20)], 0xE5B93C)
        poly(c, [(x - 44, y - 20), (x + 44, y - 20), (x + 34, y - 8), (x - 34, y - 8)], 0xF7D774)
    g = 0.5 + 0.5 * math.sin(t * 5)
    c.drawCircle(70, -60, 6 * g + 2, paint(0xFFFFFF))


def no_link(c, t, d, m):
    """ذَهَب : après ذ, la lettre suivante ne s'y accroche pas ; un petit espace s'allume."""
    peach(c)
    gl, w = shape('ذَهَب', 220)
    draw_word(c, 'ذَهَب', W / 2, 430, 220, INK, hi=ORANGE)
    a = appear(t, m, '11', 0.8)
    if a > 0:
        xs = [(x, x + adv) for g, x, yy, cl, adv in gl if cl == 0 and adv > 0]
        if xs:
            x0 = W / 2 - w / 2 + min(xa for xa, xb in xs)
            g = 0.5 + 0.5 * math.sin(t * 5)
            c.drawLine(x0 - 6, 230, x0 - 6, 470, paint(0x2F7D5B, int(255 * a * g), stroke=6))
            label(c, 'pas d\'attache !', W / 2, 620, 46, 0x2F7D5B, a=int(255 * a))


def pair_family(c, t, d, m):
    peach(c)
    for k, key in enumerate(('dal', 'dhal')):
        x = 820 - k * 400
        sc = pop(t, 0.3 + k * 0.4)
        if sc <= 0:
            continue
        g = 0.5 + 0.5 * math.sin(t * 5 + k)
        c.save(); c.translate(x, 360); c.scale(sc, sc); c.translate(-x, -360)
        pair_letter(c, key, x, 430, 300, dot_a=[0.55 + 0.45 * g])
        c.restore()
        label(c, key, x, 660, 50)


# ---------- Les plans de chaque lettre ----------

# Les vidéos dont les sous-titres et les cartes montrent des mots arabes de plusieurs lettres :
# on les dessine façonnés (lettres liées, de droite à gauche), comme dans v_arabe_compter.py.
FACONNE = {'arabe-lettres-jim-ha-kha', 'arabe-lettres-dal-dhal', 'arabe-lettres-ra-zay-sin-shin',
           'arabe-lettres-sad-dad-ta-dha', 'arabe-syllabes', 'arabe-mots-coran'}


def faconner(video):
    """Installe le texte arabe façonné de v_arabe_compter (kit/decors : draw_text, measure, wrap)."""
    if video in FACONNE:
        import v_arabe_compter  # noqa: F401  (l'import remplace les fonctions de texte)


def plan(video):
    film = Film(video)
    faconner(video)
    R = lambda txt: (lambda c, t, d, m: refrain(c, t, txt, color=ORANGE, bg=(PECHE, 0xFFF8F1)))
    Q = lambda lines, key: (lambda c, t, d, m: question_card(c, t, lines, figure(key)))
    if video == 'arabe-01-lettre-alif':
        P = [
            ('01_situation', sit_grandpere, ['01'], 0.8, 0.8, dict(top=True)),
            ('02_lettre', intro('alif'), ['02', '03'], 0.6, 1.0, dict(iris=True, top=True)),
            ('03_tracer', trace('alif', '04'), ['04'], 0.6, 1.2, dict(top=True)),
            ('04_repeter', repeat('alif', '05'), ['05'], 0.4, 3.0, dict(top=True)),
            ('05_sens', direction, ['06'], 0.6, 1.0, dict(top=True)),
            ('06_allah', allah_word, ['07'], 0.6, 1.2, dict(top=True)),
            ('07_assad', assad_hamza, ['08', '08b', '08c'], 0.6, 1.6, dict(top=True)),
            ('08_retenir', R('ا : tout droit, comme un bâton !'), ['09'], 0.6, 1.8, dict(no_caption=True)),
            ('09_question', Q(['Quel mot commence par la lettre ا ?', 'Regarde bien à droite !'], 'alif'), ['10'], 0.5, 2.2,
             dict(no_caption=True, fade_out=0.8)),
        ]
    elif video == 'arabe-02-lettre-ba':
        P = [
            ('01_situation', sit_bismillah, ['01'], 0.8, 0.8, dict(top=True)),
            ('02_lettre', intro('ba'), ['02', '03'], 0.6, 1.0, dict(iris=True, top=True)),
            ('03_tracer', trace('ba', '04'), ['04'], 0.6, 1.2, dict(top=True)),
            ('04_repeter', repeat('ba', '05'), ['05'], 0.4, 3.0, dict(top=True)),
            ('05_sens', direction, ['06'], 0.6, 1.0, dict(top=True)),
            ('06_bismillah', basmala(film), ['07'], 0.6, 1.2, dict(top=True)),
            ('07_mots', two_words(word_card('بَاب', '08', door, cx=920, size=130),
                                  word_card('بَيْت', '08', house, cx=360, after=2.6, size=130)), ['08'], 0.6, 1.6,
             dict(top=True)),
            ('08_retenir', R('ب : une barque, un point dessous !'), ['09'], 0.6, 1.8, dict(no_caption=True)),
            ('09_question', Q(['Quel mot commence par la lettre ب ?', 'Regarde bien à droite !'], 'ba'), ['10'], 0.5, 2.2,
             dict(no_caption=True, fade_out=0.8)),
        ]
    elif video == 'arabe-lettres-jim-ha-kha':
        P = [
            ('01_situation', sit_affiche, ['01'], 0.8, 0.8, dict(top=True)),
            ('02_crochet', hook_intro, ['02'], 0.6, 0.8, dict(iris=True, top=True)),
            ('03_jim', hook_word('jim', '03', '05', 'جَمَل', camel_icon, 'djim'), ['03'], 0.6, 0.6, dict(top=True)),
            ('04_jim_repeter', repeat('jim', '04'), ['04'], 0.4, 3.0, dict(top=True)),
            ('05_jim_mot', hook_word('jim', '03', '05', 'جَمَل', camel_icon, 'djim'), ['05'], 0.4, 1.2, dict(top=True)),
            ('06_ha', hook_word('ha', '06', '08', 'حَلِيب', milk_glass, 'ha'), ['06'], 0.6, 0.6, dict(top=True)),
            ('07_ha_repeter', repeat('ha', '07'), ['07'], 0.4, 3.0, dict(top=True)),
            ('08_ha_mot', hook_word('ha', '06', '08', 'حَلِيب', milk_glass, 'ha'), ['08'], 0.4, 1.2, dict(top=True)),
            ('09_kha', hook_word('kha', '09', '11', 'خُبْز', bread, 'kha'), ['09'], 0.6, 0.6, dict(top=True)),
            ('10_kha_repeter', repeat('kha', '10'), ['10'], 0.4, 3.0, dict(top=True)),
            ('11_kha_mot', hook_word('kha', '09', '11', 'خُبْز', bread, 'kha'), ['11'], 0.4, 1.2, dict(top=True)),
            ('12_tracer', trace_hooks, ['12'], 0.6, 1.2, dict(top=True)),
            ('13_famille', hook_family, ['13'], 0.6, 1.2, dict(top=True)),
            ('14_retenir', R('ج dans le ventre, ح rien, خ dessus !'), ['14'], 0.6, 1.8, dict(no_caption=True)),
            ('15_question', lambda c, t, d, m: question_card(c, t, ['Quelle lettre a', 'un point au-dessus ?'], fig_lina),
             ['15'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
        ]
    elif video == 'arabe-lettres-dal-dhal':
        P = [
            ('01_situation', sit_chocolats, ['01'], 0.8, 0.8, dict(top=True)),
            ('02_coin', pair_intro, ['02'], 0.6, 0.8, dict(iris=True, top=True)),
            ('03_dal', pair_word('dal', '03', '05', 'دُبّ', bear, 'dal'), ['03'], 0.6, 0.6, dict(top=True)),
            ('04_dal_repeter', repeat('dal', '04'), ['04'], 0.4, 3.0, dict(top=True)),
            ('05_dal_mot', pair_word('dal', '03', '05', 'دُبّ', bear, 'dal'), ['05'], 0.4, 1.2, dict(top=True)),
            ('06_dhal', pair_word('dhal', '06', '10', 'ذَهَب', gold, 'dhal'), ['06'], 0.6, 0.6, dict(top=True)),
            ('07_bouche', mouth_dhal, ['07', '08'], 0.4, 1.0, dict(top=True)),
            ('08_dhal_repeter', repeat('dhal', '09'), ['09'], 0.4, 3.0, dict(top=True)),
            ('09_dhal_mot', pair_word('dhal', '06', '10', 'ذَهَب', gold, 'dhal'), ['10'], 0.4, 1.2, dict(top=True)),
            ('10_attache', no_link, ['11'], 0.6, 1.4, dict(top=True)),
            ('11_famille', pair_family, [], 0.6, 2.0, dict(top=True)),
            ('12_retenir', R('د sans point, ذ avec un point !'), ['12'], 0.6, 1.8, dict(no_caption=True)),
            ('13_question', lambda c, t, d, m: question_card(c, t, ['Quel mot veut dire', '« l\'or » en arabe ?'], fig_lina),
             ['13'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
        ]
    elif video == 'arabe-lettre-ta':
        P = [
            ('01_situation', sit_dattes, ['01'], 0.8, 0.8, dict(top=True)),
            ('02_points', points_change, ['02', '03'], 0.6, 1.2, dict(iris=True, top=True)),
            ('03_tracer', trace('ta', '04'), ['04'], 0.6, 1.2, dict(top=True)),
            ('04_repeter', repeat('ta', '05'), ['05'], 0.4, 3.0, dict(top=True)),
            ('05_mots', two_words(word_card('تَمْر', '06', dates, cx=920, size=130),
                                  word_card('تِين', '06', fig, cx=360, after=2.4, size=130)), ['06', '07'], 0.6, 1.6,
             dict(top=True)),
            ('06_retenir', R('Deux points dessus : c\'est ت !'), ['08'], 0.6, 1.8, dict(no_caption=True)),
            ('07_question', Q(['Quel mot commence par la lettre ت ?', 'Regarde bien à droite !'], 'ta'), ['09'], 0.5, 2.2,
             dict(no_caption=True, fade_out=0.8)),
        ]
    else:
        P = [
            ('01_situation', sit_compter, ['01'], 0.8, 0.8, dict(top=True)),
            ('02_lettre', intro('tha'), ['02'], 0.6, 0.8, dict(iris=True, top=True)),
            ('03_bouche', mouth, ['03'], 0.4, 1.4, dict(top=True)),
            ('04_repeter', repeat('tha', '04'), ['04'], 0.4, 3.0, dict(top=True)),
            ('05_points', three_dots, ['05'], 0.6, 1.0, dict(top=True)),
            ('06_tracer', trace('tha', '06'), ['06'], 0.6, 1.2, dict(top=True)),
            ('07_thalatha', thalatha, ['07'], 1.8, 1.4, dict(top=True)),
            ('08_famille', family, ['08', '09'], 0.6, 1.4, dict(top=True)),
            ('09_retenir', R('ب un point, ت deux, ث trois !'), ['10'], 0.6, 1.8, dict(no_caption=True)),
            ('10_question', Q(['Quel mot veut dire', '« trois » en arabe ?'], 'tha'), ['11'], 0.5, 2.2,
             dict(no_caption=True, fade_out=0.8)),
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
            for f in (0.3, 0.85):
                save_png(s, s.duration * f, f'/tmp/vid/frames/{film.video}_{s.name}_{f}.png')
        sys.exit()
    film.render(f'/tmp/vid/out_{film.video}', f'/tmp/vid/{film.video}.mp4')
