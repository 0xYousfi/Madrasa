"""Être propre — d'après docs/storyboards/pratique-proprete.md.
Tout passe par les mains et l'eau. Le siwak est posé sur une pierre, personne autour."""
import math
import sys

import skia

from decors import ADAM, appear, question_card, refrain
from film import Film
from kit import (W, H, C, birds, blink_at, clamp01, clouds, ease, hills, kid, lerp, mix, motes, paint, poly, pop,
                 vgrad)

VERT, EAU = 0x0F6B63, 0xDDF3F1
SKIN = ADAM['skin']


def hand(c, x, y, s, mud=0.0, flip=False):
    """Une petite main d'enfant (paume, quatre doigts, pouce) ; mud : taches de terre."""
    c.save(); c.translate(x, y); c.scale(-s if flip else s, s)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-46, -40, 46, 50), 30, 30), paint(SKIN))
    for k in range(4):
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-42 + k * 22, -100 + abs(k - 1.5) * 8, -24 + k * 22, -20), 9, 9),
                    paint(SKIN))
    c.save(); c.translate(-46, 0); c.rotate(-40)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-10, -50, 10, 6), 10, 10), paint(SKIN))
    c.restore()
    c.drawRect(skia.Rect(-30, 50, 30, 120), paint(ADAM['shirt']))
    if mud > 0:
        for k, (dx, dy, r) in enumerate(((-20, 0, 16), (14, 20, 12), (20, -20, 10), (-30, -60, 8), (4, -78, 7),
                                         (26, -66, 7), (-6, 30, 9))):
            c.drawCircle(dx, dy, r, paint(0x7A5236, int(230 * mud)))
    c.restore()


def cakes(c, x, y, s=1.0, a=255):
    c.save(); c.translate(x, y); c.scale(s, s)
    c.drawOval(skia.Rect(-150, -10, 150, 24), paint(0xFFFFFF, a))
    for k in range(3):
        cx = -80 + k * 80
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(cx - 34, -56, cx + 34, 4), 10, 10), paint(0xE9A85C, a))
        c.drawCircle(cx, -58, 10, paint(0xE8705F, a))
    c.restore()


def scene_mains(c, t, d, m):
    """Gros plan : des mains pleines de terre ; derrière, flou, l'assiette de gâteaux."""
    vgrad(c, 0xFFF6E6, 0xFBEBD0, 0, 430)
    c.drawRect(skia.Rect(0, 430, W, H), paint(0xC98E5A))
    cakes(c, 900, 470, 1.4, 170)
    c.drawRect(skia.Rect(0, 0, W, H), paint(0xFFF6E6, 70))   # le fond est flou, plus pâle
    reach = ease((t - m['01'][1] + 2.5) / 2.0)
    hand(c, 360 + 260 * reach, 560 - 60 * reach + 4 * math.sin(t * 3), 1.5, mud=1.0)
    hand(c, 160, 600 + 4 * math.sin(t * 3 + 1), 1.5, mud=1.0, flip=True)


def scene_goutte(c, t, d, m):
    """Une goutte tombe dans une bassine d'eau claire ; des ronds dans l'eau."""
    vgrad(c, 0xF3FBFA, EAU)
    c.drawOval(skia.Rect(240, 420, 1040, 600), paint(0xB8C4C8))
    c.drawOval(skia.Rect(270, 430, 1010, 570), paint(0xCDEFF5))
    period = 3.0
    for k in range(int(t / period) + 1):
        t0 = 1.0 + k * period
        if t < t0:
            continue
        f = t - t0
        y = lerp(40, 500, clamp01(f / 0.8) ** 2)
        if f < 0.8:
            p = skia.Path()
            p.moveTo(640, y - 34); p.quadTo(662, y, 640, y + 12); p.quadTo(618, y, 640, y - 34)
            c.drawPath(p, paint(0x7EC4E8))
        else:
            for r in range(3):
                rr = (f - 0.8) * 140 - r * 40
                if 0 < rr < 340:
                    c.drawOval(skia.Rect(640 - rr, 500 - rr * 0.2, 640 + rr, 500 + rr * 0.2),
                               paint(0x7EC4E8, int(200 * (1 - rr / 340)), stroke=4))
    motes(c, t, (200, 80, 1080, 420), n=14, color=0xFFFFFF, seed=0.6)


def scene_source(c, t, d, m):
    """Une source d'eau claire entre des pierres."""
    vgrad(c, 0x9FD0E6, 0xEAF7FB, 0, 420)
    clouds(c, t, [(200, 100, 0.6, 7), (900, 70, 0.5, 5)])
    hills(c, 420, 60, 0x9CCB86, phase=0.4, n=2)
    c.drawRect(skia.Rect(0, 420, W, H), paint(0x8DBF73))
    for x, y, r in ((520, 400, 70), (640, 380, 90), (770, 410, 60)):
        c.drawOval(skia.Rect(x - r, y - r * 0.7, x + r, y + r * 0.7), paint(0xA7A39A))
    for k in range(5):   # l'eau qui coule
        off = (t * 120 + k * 40) % 200
        c.drawLine(640 + (k - 2) * 8, 400 + off * 0.3, 640 + (k - 2) * 10, 420 + off, paint(0x9ED8F0, 200, stroke=10))
    c.drawOval(skia.Rect(380, 520, 900, 640), paint(0x7EC4E8))
    for r in range(3):
        rr = ((t * 60 + r * 60) % 180)
        c.drawOval(skia.Rect(640 - rr, 580 - rr * 0.2, 640 + rr, 580 + rr * 0.2), paint(0xFFFFFF, int(160 * (1 - rr / 180)), stroke=3))
    for k, x in enumerate((300, 960, 1060)):
        for j in range(4):
            a = math.radians(-120 + j * 20 + 4 * math.sin(t + k))
            c.drawLine(x, 560, x + math.cos(a) * 60, 560 + math.sin(a) * 60, paint(0x4F8A49, stroke=6))


def scene_siwak(c, t, d, m):
    """Un siwak posé sur une pierre lisse, à côté d'un bol d'eau. Personne."""
    vgrad(c, 0xF6EFE2, 0xEADFCB, 0, 440)
    c.drawRect(skia.Rect(0, 440, W, H), paint(0xD9C3A0))
    z = 1.0 + 0.06 * ease(t / d)
    c.save(); c.translate(W / 2, 470); c.scale(z, z); c.translate(-W / 2, -470)
    c.drawOval(skia.Rect(300, 470, 860, 600), paint(0xB9B4AA))   # la pierre
    c.drawOval(skia.Rect(330, 474, 830, 570), paint(0xCAC5BB))
    c.save(); c.translate(580, 505); c.rotate(-6)   # le siwak
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-220, -14, 160, 14), 12, 12), paint(0x9B7650))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-220, -14, 160, -4), 8, 8), paint(0xB48D62))
    for k in range(14):   # les fibres de la brosse
        yy = -12 + k * 1.8
        c.drawLine(160, yy, 205 + 6 * math.sin(k * 1.7), yy + math.sin(k) * 3, paint(0xE9D9B8, stroke=3))
    c.restore()
    c.drawOval(skia.Rect(900, 470, 1140, 610), paint(0xE2E2DC))   # le bol d'eau
    c.drawOval(skia.Rect(910, 470, 1130, 520), paint(0xA9DCEF))
    c.drawOval(skia.Rect(930, 480, 1060, 500), paint(0xFFFFFF, int(120 + 60 * math.sin(t * 2))))
    c.restore()
    motes(c, t, (200, 100, 1100, 440), n=16, color=0xFFF4D0, seed=0.2)


def scene_reveil(c, t, d, m):
    """Une chambre au réveil, la lumière du matin ; une cruche et une bassine près de la fenêtre."""
    k = ease(t / d)
    vgrad(c, mix(0xE9E0D2, 0xFBEBD0, k), mix(0xDCCFB8, 0xF3DDB8, k), 0, 480)
    c.drawRect(skia.Rect(0, 480, W, H), paint(0xC9AE88))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(760, 90, 1060, 380), 10, 10), paint(0xFFFFFF))
    vgrad(c, mix(0xF7B58A, 0xBFE3F2, k), mix(0xFFE2B5, 0xFFF0C8, k), 102, 368, 772, 1048)
    c.save(); c.clipRect(skia.Rect(772, 102, 1048, 368))
    c.drawCircle(980, 360 - 140 * k, 50, paint(0xFFE08A))
    c.restore()
    c.drawLine(910, 102, 910, 368, paint(0xFFFFFF, stroke=8))
    poly(c, [(772, 368), (1048, 368), (900, H), (500, H)], 0xFFE3A8, int(70 * k))
    c.drawRect(skia.Rect(740, 470, 1100, 486), paint(0x9C7A52))   # la petite table
    c.drawRect(skia.Rect(760, 486, 776, 640), paint(0x8D6440))
    c.drawRect(skia.Rect(1064, 486, 1080, 640), paint(0x8D6440))
    c.drawOval(skia.Rect(780, 430, 960, 476), paint(0xD9A066))   # bassine
    c.drawOval(skia.Rect(792, 432, 948, 452), paint(0xA9DCEF))
    p = skia.Path()   # cruche
    p.moveTo(1000, 470); p.cubicTo(970, 420, 990, 380, 1010, 370); p.lineTo(1050, 370)
    p.cubicTo(1070, 380, 1090, 420, 1060, 470); p.close()
    c.drawPath(p, paint(0xC2603A))
    q = skia.Path(); q.addArc(skia.Rect(1050, 390, 1090, 440), -90, 180)
    c.drawPath(q, paint(0xC2603A, stroke=8))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(60, 400, 520, 520), 20, 20), paint(0xE9DCC8))   # le lit
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(60, 380, 180, 440), 16, 16), paint(0xFFFFFF))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(160, 420, 520, 500), 16, 16), paint(0x8FB8D8))
    motes(c, t, (500, 150, 1100, 640), n=20, color=0xFFF2C6, seed=0.9)


def scene_lavabo(c, t, d, m):
    """Adam se lave les mains au lavabo : l'eau coule, la mousse du savon."""
    vgrad(c, 0xEAF6F5, 0xD6ECEA, 0, 460)
    for x in range(0, W, 80):   # carrelage
        c.drawLine(x, 0, x, 460, paint(0xC8E2DF, stroke=2))
    for y in range(0, 460, 80):
        c.drawLine(0, y, W, y, paint(0xC8E2DF, stroke=2))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(160, 80, 420, 300), 16, 16), paint(0xBFD9E6))   # miroir
    c.drawRect(skia.Rect(0, 460, W, H), paint(0xB9D2CF))
    kid(c, 520, 700, 1.4, look=0.7, blink=blink_at(t, 0.5), mood='happy', bob=math.sin(t * 2) * 1.5, **ADAM)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(560, 560, 940, 620), 26, 26), paint(0xFFFFFF))   # lavabo
    c.drawRect(skia.Rect(720, 620, 780, H), paint(0xF2F2F2))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(600, 486, 690, 506), 8, 8), paint(0xB0B7BD))   # robinet
    c.drawRect(skia.Rect(670, 470, 690, 560), paint(0xB0B7BD))
    c.drawRect(skia.Rect(600, 506, 616, 520), paint(0xB0B7BD))
    for k in range(4):
        c.drawLine(602 + k * 4, 520, 602 + k * 4 + math.sin(t * 20 + k), 560, paint(0x9ED8F0, 220, stroke=4))
    hx = 590 + 10 * math.sin(t * 6)
    hand(c, hx, 556, 0.32)
    hand(c, hx + 30, 556 + 4 * math.cos(t * 6), 0.32, flip=True)
    for i in range(16):   # la mousse
        f = ((t * 0.4 + i / 16) % 1)
        x = hx + 15 + 40 * math.sin(i * 2.3) + 8 * math.sin(t + i)
        y = 540 - f * 120
        c.drawCircle(x, y, 5 + (i % 3) * 3, paint(0xFFFFFF, int(230 * (1 - f))))
        c.drawCircle(x, y, 5 + (i % 3) * 3, paint(0x9ED8F0, int(120 * (1 - f)), stroke=2))


def figure_question(c, t):
    kid(c, 560, 680, 1.0, look=0.5, blink=blink_at(t, 0.4), bob=math.sin(t * 2), **ADAM)
    cakes(c, 800, 650, 0.7)


film = Film('pratique-proprete')
PLAN = [
    ('01_mains', scene_mains, ['01'], 0.8, 1.0, dict(top=True)),
    ('02_goutte', scene_goutte, ['02', '03', '04'], 1.8, 1.0, dict(top=True)),
    ('03_source', scene_source, ['05'], 0.6, 1.2, dict(top=True)),
    ('04_siwak', scene_siwak, ['06', '07', '08'], 1.8, 1.2, dict(top=True)),
    ('05_reveil', scene_reveil, ['09'], 0.6, 1.2, dict(top=True)),
    ('06_lavabo', scene_lavabo, ['10'], 0.6, 1.4, dict(top=True)),
    ('07_retenir', lambda c, t, d, m: refrain(c, t, 'Je suis propre, et Allah aime ça.', color=VERT,
                                              bg=(EAU, 0xF3FBFA)), ['11'], 0.6, 1.8, dict(no_caption=True)),
    ('08_question', lambda c, t, d, m: question_card(c, t, ['Adam a les mains pleines de terre,', 'et le goûter est prêt.',
                                                            'Que fait-il ?'], figure_question),
     ['12'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
]

if __name__ == '__main__':
    scenes = film.build(PLAN)
    film.render(f'/tmp/vid/out_{film.video}', f'/tmp/vid/{film.video}.mp4')
