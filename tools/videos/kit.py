"""Petit moteur de dessin pour les vidéos des Explorateurs (style BD animée, vectoriel).

Règle absolue : aucun visage, aucune silhouette, aucune main d'un prophète, d'un compagnon
ou d'une personne pieuse. Seuls les enfants d'aujourd'hui (Adam, Sami, Nour…) sont dessinés.
"""
import math
import subprocess

import numpy as np
import skia

W, H, FPS = 1280, 720, 30
F = '/tmp/fonts/ttf/'
TF_TITLE = skia.Typeface.MakeFromFile(F + 'baloo.ttf')
TF_TEXT = skia.Typeface.MakeFromFile(F + 'nunito800.ttf')
TF_AR = skia.Typeface.MakeFromFile(F + 'amiri.ttf')

INK = 0xFF1D2B24
GREEN = 0xFF1F6F4A


def C(hexrgb, a=255):
    return skia.Color((hexrgb >> 16) & 255, (hexrgb >> 8) & 255, hexrgb & 255, a)


def lerp(a, b, t):
    return a + (b - a) * t


def clamp01(t):
    return max(0.0, min(1.0, t))


def ease(t):
    t = clamp01(t)
    return t * t * (3 - 2 * t)


def mix(c1, c2, t):
    """Mélange deux couleurs 0xRRGGBB."""
    t = clamp01(t)
    r = round(lerp((c1 >> 16) & 255, (c2 >> 16) & 255, t))
    g = round(lerp((c1 >> 8) & 255, (c2 >> 8) & 255, t))
    b = round(lerp(c1 & 255, c2 & 255, t))
    return (r << 16) | (g << 8) | b


def paint(color, a=255, stroke=None, cap=skia.Paint.kRound_Cap):
    p = skia.Paint(AntiAlias=True, Color=C(color, a) if isinstance(color, int) and color <= 0xFFFFFF else color)
    if stroke:
        p.setStyle(skia.Paint.kStroke_Style)
        p.setStrokeWidth(stroke)
        p.setStrokeCap(cap)
        p.setStrokeJoin(skia.Paint.kRound_Join)
    return p


def vgrad(c, top, bottom, y0=0, y1=H, x0=0, x1=W):
    p = skia.Paint(AntiAlias=True)
    p.setShader(skia.GradientShader.MakeLinear(
        [skia.Point(0, y0), skia.Point(0, y1)], [C(top), C(bottom)]))
    c.drawRect(skia.Rect(x0, y0, x1, y1), p)


def poly(c, pts, color, a=255):
    path = skia.Path()
    path.moveTo(*pts[0])
    for p in pts[1:]:
        path.lineTo(*p)
    path.close()
    c.drawPath(path, paint(color, a))


def hills(c, base, amp, color, phase=0.0, n=3, a=255):
    """Collines douces jusqu'en bas de l'image."""
    path = skia.Path()
    path.moveTo(-10, H + 10)
    for i in range(0, W + 41, 40):
        y = base - amp * (0.55 + 0.45 * math.sin(i / W * math.pi * n + phase)) \
            - amp * 0.25 * math.sin(i / 97.0 + phase * 2)
        path.lineTo(i, y)
    path.lineTo(W + 10, H + 10)
    path.close()
    c.drawPath(path, paint(color, a))


# ---------- Texte ----------

def _runs(text):
    """Découpe le texte en morceaux latin / arabe (pour ﷺ et les mots arabes)."""
    runs = []
    for ch in text:
        if ch == ' ':
            is_ar = runs[-1][1] if runs else False
        else:
            o = ord(ch)
            is_ar = 0x0600 <= o <= 0x06FF or 0xFB50 <= o <= 0xFDFF or 0xFE70 <= o <= 0xFEFF
        if runs and runs[-1][1] == is_ar:
            runs[-1][0] += ch
        else:
            runs.append([ch, is_ar])
    return [(s, a) for s, a in runs]


def measure(text, size, tf=TF_TEXT):
    total = 0
    for s, ar in _runs(text):
        f = skia.Font(TF_AR if ar else tf, size * (1.15 if ar else 1))
        total += f.measureText(s)
    return total


def draw_text(c, text, x, y, size, color=INK, tf=TF_TEXT, a=255):
    for s, ar in _runs(text):
        f = skia.Font(TF_AR if ar else tf, size * (1.15 if ar else 1))
        f.setSubpixel(True)
        c.drawString(s, x, y, f, paint(color, a))
        x += f.measureText(s)
    return x


def wrap(text, size, maxw, tf=TF_TEXT):
    words, lines, cur = text.split(' '), [], ''
    for w in words:
        test = (cur + ' ' + w).strip()
        if measure(test, size, tf) <= maxw or not cur:
            cur = test
        else:
            # pas de « » », « ! » ou « ? » seul en début de ligne, ni de « « » seul en fin de ligne :
            # le mot d'avant (ou le guillemet ouvrant) passe à la ligne suivante
            head, tail = cur.split(' '), [w]
            if not w.strip('»!?:;.,…') or head[-1] == '«':
                while len(head) > 1 and not head[-1].strip('»!?:;.,…«'):
                    tail.insert(0, head.pop())
                if len(head) > 1 and not w.strip('»!?:;.,…'):
                    tail.insert(0, head.pop())
            if len(tail) > 1:
                lines.append(' '.join(head))
                cur = ' '.join(tail)
            else:
                lines.append(cur)
                cur = w
    if cur:
        lines.append(cur)
    return lines


def caption(c, text, alpha=1.0, size=38, top=False, age=1.0):
    """Bandeau de narration en bas de l'image."""
    if not text or alpha <= 0:
        return
    lines = wrap(text, size, W - 220)
    lh = size * 1.28
    bh = lh * len(lines) + 40
    y0 = 30 if top else H - 34 - bh
    a = int(255 * alpha)
    k = 0.94 + 0.06 * ease(age / 0.25)
    c.save()
    c.translate(W / 2, y0 + bh / 2)
    c.scale(k, k)
    c.translate(-W / 2, -(y0 + bh / 2))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(70, y0, W - 70, y0 + bh), 26, 26), paint(0xFFFFFF, int(232 * alpha)))
    for i, ln in enumerate(lines):
        tw = measure(ln, size)
        draw_text(c, ln, (W - tw) / 2, y0 + 20 + size * 0.95 + i * lh, size, INK, a=a)
    c.restore()


def captions_at(t, items, fade=0.3):
    """items : [(début, fin, texte)] → (texte, opacité, âge) à l'instant t."""
    for t0, t1, txt in items:
        if t0 <= t < t1:
            a = min(1.0, (t - t0) / fade, (t1 - t) / fade)
            return txt, clamp01(a), t - t0
    return None, 0.0, 0.0


# ---------- Personnages d'aujourd'hui (jamais de personne pieuse) ----------

def blink_at(t, seed=0.0, every=3.3):
    """1 pendant un clignement d'yeux (0,13 s), environ toutes les 3 s."""
    ph = (t + seed * 1.7) % every
    return 1.0 if ph < 0.13 else 0.0


def _limb(c, x, y, angle, w, h, color):
    c.save()
    c.translate(x, y)
    c.rotate(angle)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-w / 2, 0, w / 2, h), w / 2, w / 2), paint(color))
    c.restore()


def kid(c, x, y, s, skin, hair, shirt, pants=0x34506B, back=False, sitting=False, look=0.0,
        hair_style='short', blink=0.0, mood='neutral', walk=None, bob=0.0, head_down=0.0, swing=0.0):
    """Enfant d'aujourd'hui, style BD. (x, y) = pieds ; s = échelle.
    walk : phase de marche (radians) ; bob : respiration ; head_down : 0..1 tête baissée ;
    swing : balancement des jambes quand il est assis."""
    c.save()
    c.translate(x, y)
    c.scale(s, s)
    if sitting:
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-26, -62, 30, -40), 10, 10), paint(pants))
        a = 10 * math.sin(swing)
        _limb(c, 22, -50, a, 16, 52, pants)
        _limb(c, -4, -50, -a, 16, 52, pants)
        body_y = -62
    else:
        a = 28 * math.sin(walk) if walk is not None else 0
        _limb(c, -10, -60, a, 16, 60, pants)
        _limb(c, 10, -60, -a, 16, 60, pants)
        body_y = -56 - (abs(math.sin(walk)) * 4 if walk is not None else 0)
    body_y += bob
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-28, body_y - 62, 28, body_y + 4), 22, 22), paint(shirt))
    arm = 30 * math.sin(walk) if walk is not None else 0
    _limb(c, -30, body_y - 54, -arm + 8, 14, 46, shirt)
    _limb(c, 30, body_y - 54, arm - 8, 14, 46, shirt)
    hy = body_y - 92 + head_down * 8
    if back:
        c.drawCircle(0, hy, 34, paint(skin))
        c.drawCircle(0, hy - 4, 34, paint(hair))
        c.restore()
        return
    if hair_style == 'long':
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-38, hy - 40, 38, hy + 40), 30, 30), paint(hair))
    c.drawCircle(0, hy, 34 if hair_style == 'short' else 28, paint(skin))
    if hair_style == 'short':
        path = skia.Path()
        path.addArc(skia.Rect(-35, hy - 38, 35, hy + 26), 180, 180)
        c.drawPath(path, paint(hair))
    ex = look * 6
    ey = hy + 2 + head_down * 4
    if blink > 0.5:
        c.drawLine(-15 + ex, ey, -7 + ex, ey, paint(INK, stroke=3))
        c.drawLine(7 + ex, ey, 15 + ex, ey, paint(INK, stroke=3))
    else:
        c.drawCircle(-11 + ex, ey, 4.2, paint(INK))
        c.drawCircle(11 + ex, ey, 4.2, paint(INK))
        c.drawCircle(-10 + ex, ey - 1.5, 1.3, paint(0xFFFFFF))
        c.drawCircle(12 + ex, ey - 1.5, 1.3, paint(0xFFFFFF))
    if mood == 'sad':
        c.drawLine(-17 + ex, ey - 12, -6 + ex, ey - 9, paint(INK, stroke=2.5))
        c.drawLine(6 + ex, ey - 9, 17 + ex, ey - 12, paint(INK, stroke=2.5))
        m = skia.Path()
        m.addArc(skia.Rect(-7 + ex, ey + 12, 7 + ex, ey + 22), 200, 140)
        c.drawPath(m, paint(INK, stroke=3))
    else:
        big = 1.4 if mood == 'happy' else 1.0
        m = skia.Path()
        m.addArc(skia.Rect(-9 * big + ex, ey + 4, 9 * big + ex, ey + 4 + 14 * big), 20, 140)
        c.drawPath(m, paint(INK, stroke=3))
        c.drawCircle(-20 + ex, ey + 10, 5, paint(0xF08A7E, 70))
        c.drawCircle(20 + ex, ey + 10, 5, paint(0xF08A7E, 70))
    c.restore()


# ---------- Décor vivant ----------

def birds(c, t, n=3, y=140, speed=60, color=0x5A4A3A, scale=1.0, seed=0):
    for i in range(n):
        x = ((t * speed + i * 170 + seed * 400) % (W + 300)) - 150
        yy = y + 18 * math.sin(i * 1.7 + seed) + 6 * math.sin(t * 1.3 + i)
        flap = math.sin(t * 9 + i * 1.3) * 7 * scale
        p = skia.Path()
        p.moveTo(x - 12 * scale, yy - flap)
        p.quadTo(x - 5 * scale, yy - 3 * scale, x, yy)
        p.quadTo(x + 5 * scale, yy - 3 * scale, x + 12 * scale, yy - flap)
        c.drawPath(p, paint(color, 220, stroke=2.6 * scale))


def cloud(c, x, y, s=1.0, color=0xFFFFFF, a=230):
    for dx, dy, r in ((-40, 8, 28), (0, 0, 38), (42, 8, 30), (20, 16, 26), (-18, 16, 24)):
        c.drawCircle(x + dx * s, y + dy * s, r * s, paint(color, a))


def clouds(c, t, specs, color=0xFFFFFF, a=230):
    for (x0, y, s, sp) in specs:
        x = ((x0 + t * sp) % (W + 300)) - 150
        cloud(c, x, y, s, color, a)


def palm(c, x, y, h, t, seed=0.0, trunk=0x9B7650, leaf=0x5E9B57):
    sway = 4 * math.sin(t * 1.1 + seed)
    p = skia.Path()
    p.moveTo(x - 6, y)
    p.quadTo(x - 14 + sway * 0.3, y - h * 0.5, x + sway - 4, y - h)
    p.lineTo(x + sway + 6, y - h)
    p.quadTo(x - 2 + sway * 0.3, y - h * 0.5, x + 8, y)
    p.close()
    c.drawPath(p, paint(trunk))
    tx, ty = x + sway + 1, y - h
    for k, ang in enumerate((-160, -125, -90, -55, -20, 15, -195)):
        a = math.radians(ang + 6 * math.sin(t * 1.6 + seed + k))
        ln = h * (0.42 if k < 6 else 0.36)
        ex, ey = tx + math.cos(a) * ln, ty + math.sin(a) * ln + ln * 0.35
        q = skia.Path()
        q.moveTo(tx, ty)
        q.quadTo((tx + ex) / 2, (ty + ey) / 2 - ln * 0.35, ex, ey)
        q.quadTo((tx + ex) / 2 + 6, (ty + ey) / 2 - ln * 0.12, tx, ty)
        c.drawPath(q, paint(leaf))


def motes(c, t, box, n=30, color=0xFFF4D0, seed=0):
    x0, y0, x1, y1 = box
    for i in range(n):
        fx = ((i * 0.6180339 + seed) % 1)
        fy = ((i * 0.4142135 + seed * 0.7) % 1)
        x = x0 + fx * (x1 - x0) + 8 * math.sin(t * 0.7 + i)
        y = y1 - ((fy * (y1 - y0) + t * 12) % (y1 - y0))
        a = 0.5 + 0.5 * math.sin(t * 2 + i * 1.9)
        c.drawCircle(x, y, 1.6 + (i % 3) * 0.7, paint(color, int(170 * a)))


def pop(t, t0, d=0.35):
    """Petit rebond d'apparition : 0 → 1,08 → 1."""
    k = clamp01((t - t0) / d)
    if k <= 0:
        return 0.0
    return 1 + 0.08 * math.sin(k * math.pi) if k < 1 else 1.0


# ---------- Rendu ----------

class Scene:
    def __init__(self, name, duration, draw, fade_in=0.5, fade_out=0.5, iris=False):
        self.name, self.duration, self.draw = name, duration, draw
        self.fade_in, self.fade_out, self.iris = fade_in, fade_out, iris


def render_frame(scene, t):
    surf = skia.Surface(W, H)
    c = surf.getCanvas()
    scene.draw(c, t)
    if scene.iris and t < 0.9:
        r = ease(t / 0.9) * math.hypot(W, H) / 2
        hole = skia.Path()
        hole.setFillType(skia.PathFillType.kEvenOdd)
        hole.addRect(skia.Rect(0, 0, W, H))
        hole.addCircle(W / 2, H / 2, max(r, 0.1))
        c.drawPath(hole, paint(0x1D2B24))
        return surf.makeImageSnapshot()
    a = 1.0
    if scene.fade_in and not scene.iris:
        a = min(a, t / scene.fade_in)
    if scene.fade_out:
        a = min(a, (scene.duration - t) / scene.fade_out)
    a = clamp01(a)
    if a < 1:
        c.drawRect(skia.Rect(0, 0, W, H), paint(0xFFFFFF, int(255 * (1 - a))))
    return surf.makeImageSnapshot()


def save_png(scene, t, path):
    render_frame(scene, t).save(path, skia.kPNG)


def encode(scene, path, crf=24):
    import os
    tmp = path + '.part.mp4'
    n = int(round(scene.duration * FPS))
    p = subprocess.Popen(['ffmpeg', '-y', '-loglevel', 'error', '-f', 'rawvideo', '-pix_fmt', 'rgba',
                          '-s', f'{W}x{H}', '-r', str(FPS), '-i', '-', '-c:v', 'libx264', '-preset', 'veryfast',
                          '-crf', str(crf), '-pix_fmt', 'yuv420p', '-r', str(FPS), tmp], stdin=subprocess.PIPE)
    for i in range(n):
        img = render_frame(scene, i / FPS)
        arr = img.toarray(colorType=skia.kRGBA_8888_ColorType)
        p.stdin.write(np.ascontiguousarray(arr).tobytes())
    p.stdin.close()
    if p.wait() == 0:
        os.replace(tmp, path)
    else:
        raise RuntimeError('ffmpeg a échoué pour ' + scene.name)


# ---------- Arabe (lettres liées, de droite à gauche) ----------

import uharfbuzz as hb

_HB = {}


def _hb_font(path):
    if path not in _HB:
        face = hb.Face(hb.Blob.from_file_path(path))
        _HB[path] = (hb.Font(face), face.upem, skia.Typeface.MakeFromFile(path))
    return _HB[path]


def arabic_blob(text, size, path=F + 'amiri_quran.ttf'):
    """Façonne un texte arabe (HarfBuzz) et renvoie (blob skia, largeur)."""
    # Le texte uthmani du paquet quran-json note un tanwin de damma avec U+065E,
    # absent de la police : on l'affiche avec le dammatan ordinaire (U+064C).
    text = text.replace('\u065e', '\u064c')
    font, upem, tf = _hb_font(path)
    buf = hb.Buffer()
    buf.add_str(text)
    buf.guess_segment_properties()
    hb.shape(font, buf, {})
    k = size / upem
    glyphs, pts, x = [], [], 0.0
    for info, pos in zip(buf.glyph_infos, buf.glyph_positions):
        glyphs.append(info.codepoint)
        pts.append(skia.Point(x + pos.x_offset * k, -pos.y_offset * k))
        x += pos.x_advance * k
    builder = skia.TextBlobBuilder()
    builder.allocRunPos(skia.Font(tf, size), glyphs, pts)
    return builder.make(), x


def draw_arabic(c, text, cx, y, size, color=INK, a=255, path=F + 'amiri_quran.ttf'):
    """Dessine un texte arabe centré sur cx ; renvoie sa largeur."""
    blob, w = arabic_blob(text, size, path)
    c.drawTextBlob(blob, cx - w / 2, y, paint(color, a))
    return w
