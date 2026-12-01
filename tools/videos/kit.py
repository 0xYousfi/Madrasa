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
            lines.append(cur)
            cur = w
    if cur:
        lines.append(cur)
    return lines


def caption(c, text, alpha=1.0, size=38, top=False):
    """Bandeau de narration en bas de l'image."""
    if not text or alpha <= 0:
        return
    lines = wrap(text, size, W - 220)
    lh = size * 1.28
    bh = lh * len(lines) + 40
    y0 = 30 if top else H - 34 - bh
    a = int(255 * alpha)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(70, y0, W - 70, y0 + bh), 26, 26), paint(0xFFFFFF, int(232 * alpha)))
    for i, ln in enumerate(lines):
        tw = measure(ln, size)
        draw_text(c, ln, (W - tw) / 2, y0 + 20 + size * 0.95 + i * lh, size, INK, a=a)


def captions_at(t, items, fade=0.35):
    """items : [(début, fin, texte)] → (texte, opacité) à l'instant t."""
    for t0, t1, txt in items:
        if t0 <= t < t1:
            a = min(1.0, (t - t0) / fade, (t1 - t) / fade)
            return txt, clamp01(a)
    return None, 0.0


# ---------- Personnages d'aujourd'hui (jamais de personne pieuse) ----------

def kid(c, x, y, s, skin, hair, shirt, pants=0x34506B, back=False, sitting=False, look=0.0, hair_style='short'):
    """Enfant d'aujourd'hui, style BD simple. (x, y) = pieds ; s = échelle."""
    c.save()
    c.translate(x, y)
    c.scale(s, s)
    if sitting:
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-26, -62, 30, -40), 10, 10), paint(pants))   # cuisses
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(14, -50, 30, 0), 8, 8), paint(pants))        # jambes
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-12, -50, 4, 0), 8, 8), paint(pants))
        body_y = -62
    else:
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-20, -60, -4, 0), 8, 8), paint(pants))
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(4, -60, 20, 0), 8, 8), paint(pants))
        body_y = -56
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-28, body_y - 62, 28, body_y + 4), 22, 22), paint(shirt))  # corps
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-38, body_y - 56, -24, body_y - 8), 7, 7), paint(shirt))   # bras
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(24, body_y - 56, 38, body_y - 8), 7, 7), paint(shirt))
    hy = body_y - 92
    c.drawCircle(0, hy, 34, paint(skin))                                                                   # tête
    if back:
        c.drawCircle(0, hy - 4, 34, paint(hair))
    else:
        if hair_style == 'short':
            path = skia.Path()
            path.addArc(skia.Rect(-35, hy - 38, 35, hy + 26), 180, 180)
            c.drawPath(path, paint(hair))
        else:  # foulard / cheveux longs
            c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-38, hy - 40, 38, hy + 40), 30, 30), paint(hair))
            c.drawCircle(0, hy + 2, 28, paint(skin))
        ex = look * 6
        c.drawCircle(-11 + ex, hy + 2, 4.2, paint(INK))
        c.drawCircle(11 + ex, hy + 2, 4.2, paint(INK))
        smile = skia.Path()
        smile.addArc(skia.Rect(-9 + ex, hy + 6, 9 + ex, hy + 20), 20, 140)
        c.drawPath(smile, paint(INK, stroke=3))
    c.restore()


# ---------- Rendu ----------

class Scene:
    def __init__(self, name, duration, draw, fade_in=0.5, fade_out=0.5):
        self.name, self.duration, self.draw = name, duration, draw
        self.fade_in, self.fade_out = fade_in, fade_out


def render_frame(scene, t):
    surf = skia.Surface(W, H)
    c = surf.getCanvas()
    scene.draw(c, t)
    a = 1.0
    if scene.fade_in:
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
