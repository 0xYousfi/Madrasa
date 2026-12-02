"""Décors et plans communs des vidéos (style BD animée).
Règle absolue : aucune personne de l'histoire sainte n'est dessinée ; seuls les gens d'aujourd'hui."""
import math

import skia

from kit import (W, H, C, INK, TF_TITLE, birds, blink_at, clamp01, clouds, draw_arabic, draw_text, ease, hills,
                 kid, lerp, measure, mix, motes, paint, palm, poly, pop, vgrad, wrap)

ADAM = dict(skin=0xE7B48C, hair=0x3B2A20, shirt=0x2F7D5B, pants=0x2E4A66)
NOUR = dict(skin=0xE7B48C, hair=0xC0504D, shirt=0xF2C14E, pants=0x6A4C93, hair_style='long')
SAMI = dict(skin=0xA8754F, hair=0x1E1611, shirt=0xE0893A, pants=0x3D4F6B)
HOUSE, HOUSE_SH, WIN = 0xF0DDB8, 0xD9BD8E, 0x8C6A44


def adult(c, x, y, s, skin, hair, shirt, pants=0x3B4A5C, beard=False, scarf=None, back=False, look=0.0,
          blink=0.0, bob=0.0, mood='neutral', arm_up=0.0):
    """Parent d'aujourd'hui : un enfant agrandi, plus grand et plus mince."""
    c.save()
    c.translate(x, y)
    c.scale(s, s * 1.12)
    kid(c, 0, 0, 1.0, skin, scarf if scarf else hair, shirt, pants, back=back, look=look, blink=blink,
        bob=bob, mood=mood, hair_style='long' if scarf else 'short')
    if beard and not back:
        p = skia.Path()
        p.addArc(skia.Rect(-30, -160, 30, -116), 25, 130)
        c.drawPath(p, paint(hair, stroke=10))
    if arm_up > 0:   # main levée (salut)
        c.save()
        c.translate(30, -110 + bob)
        c.rotate(-150 * arm_up)
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-7, 0, 7, 46), 7, 7), paint(shirt))
        c.drawCircle(0, 50, 8, paint(skin))
        c.restore()
    c.restore()


# ---------- Intérieurs d'aujourd'hui ----------

def kitchen(c, t, morning=True):
    vgrad(c, 0xFFF6E6, 0xFBEBD0, 0, 470)
    c.drawRect(skia.Rect(0, 470, W, H), paint(0xE9D6B8))
    # fenêtre avec le soleil du matin
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(860, 70, 1140, 300), 10, 10), paint(0xFFFFFF))
    vgrad(c, 0xBFE3F2, 0xFFE9B8 if morning else 0xE7F5FA, 82, 288, 872, 1128)
    c.save(); c.clipRect(skia.Rect(872, 82, 1128, 288))
    c.drawCircle(1060, 250, 40, paint(0xFFE08A))
    clouds(c, t, [(900, 140, 0.35, 10)], a=240)
    c.restore()
    c.drawLine(1000, 82, 1000, 288, paint(0xFFFFFF, stroke=8))
    # placards et plan de travail
    for x in (80, 260, 440):
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(x, 60, x + 160, 200), 8, 8), paint(0xF2C38B))
        c.drawCircle(x + 140, 130, 6, paint(0xB07A45))
    c.drawRect(skia.Rect(60, 330, 640, 350), paint(0xC98E5A))
    c.drawRect(skia.Rect(60, 350, 640, 470), paint(0xF2C38B))
    c.drawCircle(160, 312, 18, paint(0xE8705F))            # bouilloire
    c.drawRect(skia.Rect(150, 290, 170, 296), paint(0x8E3B33))
    # table et bols
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(680, 440, 1180, 462), 8, 8), paint(0xB5804D))
    c.drawRect(skia.Rect(700, 462, 716, 640), paint(0x8D6440))
    c.drawRect(skia.Rect(1144, 462, 1160, 640), paint(0x8D6440))
    for bx in (800, 1060):
        p = skia.Path()
        p.addArc(skia.Rect(bx - 34, 405, bx + 34, 450), 0, 180)
        c.drawPath(p, paint(0xFFFFFF))
        for k in range(2):   # vapeur
            yy = 400 - ((t * 20 + k * 25) % 50)
            c.drawCircle(bx + 6 * math.sin(t * 2 + k), yy, 5, paint(0xFFFFFF, int(140 * (1 - ((t * 20 + k * 25) % 50) / 50))))


def living_room(c, t, light=0.0):
    vgrad(c, mix(0xF3EBDD, 0xF1D9B8, light), mix(0xEADFCB, 0xE6C89F, light), 0, 480)
    c.drawRect(skia.Rect(0, 480, W, H), paint(0xD9C3A0))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(80, 80, 300, 300), 10, 10), paint(0xFFFFFF))
    vgrad(c, mix(0xBFE3F2, 0xF6B26B, light), mix(0xE7F5FA, 0xFBD9A0, light), 92, 288, 92, 288)
    c.drawLine(190, 92, 190, 288, paint(0xFFFFFF, stroke=8))
    # rayon de lumière par la fenêtre
    if light > 0:
        poly(c, [(92, 288), (288, 288), (520, 640), (240, 640)], 0xFFE3A8, int(60 * light))
    # canapé
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(80, 420, 430, 520), 24, 24), paint(0x5B8DB8))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(80, 370, 430, 440), 24, 24), paint(0x4C7AA3))
    # étagère avec livres
    c.drawRect(skia.Rect(980, 160, 1200, 172), paint(0x9C7A52))
    for k, col in enumerate((0xC84C6A, 0x2F7D5B, 0xF2C14E, 0x4C7BD0, 0x7A58B5)):
        c.drawRect(skia.Rect(990 + k * 34, 100 + (k % 2) * 10, 1018 + k * 34, 160), paint(col))
    # tapis de prière
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(640, 560, 960, 600), 6, 6), paint(0x1F6F4A))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(652, 566, 948, 594), 4, 4), paint(0xE2B45A, stroke=3))


# ---------- La Mecque ----------

def mecca(c, t, pan=0.0, warm=0.0, dawn=0.0, kaaba=True):
    top = mix(mix(0x9FD0E6, 0xF2C98A, warm * 0.6), 0xF7B58A, dawn)
    bot = mix(mix(0xFBE6C2, 0xFFD9A0, warm), 0xFFE2B5, dawn)
    vgrad(c, top, bot, 0, 470)
    sx, sy = 980 - pan * 0.2, 170 + 200 * dawn * (1 - ease(t / 8))
    for k in range(10):
        a = math.radians(k * 36 + t * 6)
        p = skia.Path()
        p.moveTo(sx + math.cos(a - 0.08) * 70, sy + math.sin(a - 0.08) * 70)
        p.lineTo(sx + math.cos(a) * (260 + 60 * warm), sy + math.sin(a) * (260 + 60 * warm))
        p.lineTo(sx + math.cos(a + 0.08) * 70, sy + math.sin(a + 0.08) * 70)
        c.drawPath(p, paint(0xFFF3CF, int(40 + 50 * warm)))
    g = skia.Paint(AntiAlias=True)
    g.setShader(skia.GradientShader.MakeRadial(skia.Point(sx, sy), 190, [C(0xFFF2C6, int(140 + 100 * warm)), C(0xFFF2C6, 0)]))
    c.drawCircle(sx, sy, 190, g)
    c.drawCircle(sx, sy, 46 + 10 * warm + 2 * math.sin(t * 2), paint(0xFFF4D2))
    clouds(c, t, [(200, 90, 0.7, 9), (900, 60, 0.5, 6)], a=200)
    birds(c, t, n=4, y=150, speed=45, color=0x7A5A3A, seed=3)
    c.save(); c.translate(-pan * 0.3, 0)
    hills(c, 330, 120, 0xE9C391, phase=0.4, n=2)
    c.restore()
    c.save(); c.translate(-pan * 0.6, 0)
    hills(c, 400, 90, 0xDDB079, phase=1.7, n=3)
    c.restore()
    c.save(); c.translate(-pan, 0)
    c.drawRect(skia.Rect(-200, 430, W + 400, H), paint(0xEFD7AE))
    for i, x in enumerate([40, 150, 240, 330, 760, 860, 960, 1080, 1180, 1290]):
        h = 70 + (i * 37) % 50
        w = 90 + (i * 23) % 30
        c.drawRect(skia.Rect(x, 450 - h, x + w, 452), paint(HOUSE))
        c.drawRect(skia.Rect(x + w - 16, 450 - h, x + w, 452), paint(HOUSE_SH))
        lit = clamp01(dawn * 2 - (i % 3) * 0.3)
        c.drawRect(skia.Rect(x + 20, 450 - h + 22, x + 34, 450 - h + 40), paint(mix(WIN, 0xFFD27A, lit)))
    if kaaba:
        kx, ky = 560, 452
        c.drawRect(skia.Rect(kx, ky - 92, kx + 110, ky), paint(0x232323))
        c.drawRect(skia.Rect(kx + 80, ky - 92, kx + 110, ky), paint(0x111111))
        c.drawRect(skia.Rect(kx, ky - 72, kx + 110, ky - 64), paint(0xC9A24A))
    for k, x in enumerate((400, 720, 1010)):
        palm(c, x, 458, 120 + 20 * (k % 2), t, seed=k)
    c.restore()
    c.drawRect(skia.Rect(0, 560, W, H), paint(0xE8CB98))
    poly(c, [(0, 600), (200, 575), (420, 590), (640, 570), (900, 592), (W, 578), (W, H), (0, H)], 0xDDB984)
    palm(c, 90, 640, 230, t, seed=5, leaf=0x4F8A49)
    palm(c, 1200, 650, 200, t, seed=8, leaf=0x4F8A49)
    motes(c, t, (0, 200, W, 560), n=26, color=0xFFF4D0, seed=0.3)
    if warm > 0:
        c.drawRect(skia.Rect(0, 0, W, H), paint(0xFFB84D, int(40 * warm)))


# ---------- Plans communs ----------

def refrain(c, t, text, color=0x1F6F4A, bg=(0xE3F4E8, 0xF7FBF6), arabic=None, size=62):
    vgrad(c, *bg)
    lines = wrap(text, size, W - 260, TF_TITLE)
    y = H / 2 - (len(lines) - 1) * size * 0.65 + (0 if arabic else 20)
    idx = 0
    for ln in lines:
        x = (W - measure(ln, size, TF_TITLE)) / 2
        for ch in ln:
            sc = pop(t, 0.5 + idx * 0.05, 0.3)
            w = measure(ch, size, TF_TITLE)
            if sc > 0:
                c.save(); c.translate(x + w / 2, y - size * 0.35); c.scale(sc, sc)
                draw_text(c, ch, -w / 2, size * 0.35, size, color, tf=TF_TITLE)
                c.restore()
            x += w
            idx += 1
        y += size * 1.3
    if arabic:
        a = clamp01((t - 0.5 - idx * 0.05) / 0.6)
        draw_arabic(c, arabic, W / 2, y + 40, 64, color, int(255 * a))
    for i in range(14):
        a = clamp01((t - 2.4 - i * 0.08) / 0.4) * (0.5 + 0.5 * math.sin(t * 4 + i))
        if a > 0:
            c.drawCircle(220 + (i * 137) % 840, 140 + (i * 71) % 420, 3, paint(0xF5A524, int(200 * a)))


def question_card(c, t, lines, figure=None):
    vgrad(c, 0xFFF1D6, 0xFFF9EC)
    if figure:
        figure(c, t)
    for i, ln in enumerate(lines):
        sc = pop(t, 0.3 + i * 0.8)
        if sc <= 0:
            continue
        size = 52 if i == len(lines) - 1 else 40
        tw = measure(ln, size, TF_TITLE)
        c.save(); c.translate(W / 2, 120 + i * 72); c.scale(sc, sc)
        draw_text(c, ln, -tw / 2, 0, size, 0x8A4B00 if i == len(lines) - 1 else INK, tf=TF_TITLE)
        c.restore()
    for k in range(3):
        a = 0.4 + 0.6 * max(0, math.sin(t * 3 - k * 0.8))
        c.drawCircle(600 + k * 40, 120 + len(lines) * 72, 9, paint(0x8A4B00, int(255 * a * clamp01(t - 2))))


def appear(t, marks, rid, delay=0.0):
    """0 → 1 au début de la réplique rid (pour caler un effet sur la voix)."""
    if rid not in marks:
        return 1.0
    return ease((t - marks[rid][0] - delay) / 0.6)
