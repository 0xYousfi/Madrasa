"""L'orphelin de La Mecque : la vidéo, d'après docs/storyboards/sira-01-orphelin.md.
Aucune personne de l'histoire n'est montrée : seulement les lieux et les objets.
Seuls Adam et Sami, enfants d'aujourd'hui, sont dessinés."""
import math
import sys

import skia

from kit import (W, H, Scene, caption, captions_at, clamp01, draw_text, ease, encode, hills, kid,
                 lerp, measure, mix, paint, poly, save_png, vgrad, wrap, TF_TITLE, INK, C)

# Personnages d'aujourd'hui
ADAM = dict(skin=0xE7B48C, hair=0x3B2A20, shirt=0x2F7D5B, pants=0x2E4A66)
SAMI = dict(skin=0xA8754F, hair=0x1E1611, shirt=0xE0893A, pants=0x3D4F6B)

SAND1, SAND2, SAND3 = 0xEFCF9B, 0xDDB079, 0xC8925A
HOUSE, HOUSE_SH, WIN = 0xF0DDB8, 0xD9BD8E, 0x8C6A44


# ---------- Décors ----------

def classroom(c, t):
    vgrad(c, 0xF7F0E3, 0xF1E6D2, 0, 470)
    c.drawRect(skia.Rect(0, 470, W, H), paint(0xD8C09B))
    c.drawRect(skia.Rect(0, 462, W, 474), paint(0xC7AC82))
    # tableau
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(250, 70, 830, 300), 10, 10), paint(0x9C7A52))
    c.drawRect(skia.Rect(264, 84, 816, 286), paint(0x2F5D50))
    draw_text(c, 'Lundi', 300, 150, 40, 0xF4F1E8, tf=TF_TITLE)
    c.drawLine(300, 175, 470, 175, paint(0xF4F1E8, 200, stroke=3))
    # fenêtre
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(40, 90, 200, 300), 8, 8), paint(0xFFFFFF))
    vgrad(c, 0xBFE3F2, 0xE7F5FA, 100, 290, 50, 190)
    c.drawLine(120, 100, 120, 290, paint(0xFFFFFF, stroke=6))
    # porte (s'ouvre entre 1 et 2,5 s)
    open_ = ease((t - 1.0) / 1.5)
    c.drawRect(skia.Rect(1030, 150, 1180, 470), paint(0x5E4630))
    dw = 150 * (1 - 0.75 * open_)
    c.drawRect(skia.Rect(1030, 150, 1030 + dw, 470), paint(0xB98A58))
    c.drawCircle(1030 + dw - 18, 320, 6, paint(0xE7C36A))
    # pupitres : rangée du fond puis rangée de devant
    for row, (y, s) in enumerate(((430, 0.8), (560, 1.0))):
        for i, x in enumerate((300, 560, 820)):
            empty_seat = row == 0 and i == 1
            if not empty_seat or t > 5.0:
                pass
            # chaise
            c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(x - 40 * s, y - 70 * s, x + 40 * s, y - 52 * s), 6, 6), paint(0x6C8FB3))
            c.drawRect(skia.Rect(x - 34 * s, y - 52 * s, x - 26 * s, y + 20 * s), paint(0x55728F))
            c.drawRect(skia.Rect(x + 26 * s, y - 52 * s, x + 34 * s, y + 20 * s), paint(0x55728F))
    # les autres élèves sont déjà assis ; seule la place du milieu est vide
    kid(c, 300, 430, 0.8, 0xF1C9A5, 0x6B4423, 0x4C7BD0, sitting=True, look=0.3)
    kid(c, 820, 430, 0.8, 0x8D5A3B, 0x16100C, 0xC84C6A, sitting=True, look=-0.3, hair_style='long')
    # Sami arrive à la place vide (rangée du fond, au milieu) : d'abord son cartable
    bag = ease((t - 2.6) / 1.8)
    if t > 2.6:
        bx = lerp(1100, 600, bag)
        by = lerp(420, 386, bag) - math.sin(bag * math.pi) * 40
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(bx - 26, by - 30, bx + 26, by + 22), 10, 10), paint(0xD8553F))
        c.drawRect(skia.Rect(bx - 26, by - 6, bx + 26, by), paint(0xB8432F))
    if t > 4.6:
        a = clamp01((t - 4.6) / 0.6)
        layer = c.saveLayerAlpha(None, int(255 * a))
        kid(c, 560, 430, 0.8, sitting=True, look=0.2, **SAMI)
        c.restoreToCount(layer)
    # pupitres de la rangée de devant (devant les enfants)
    for x in (300, 560, 820):
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(x - 70, 470, x + 70, 492), 6, 6), paint(0xC9A272))
        c.drawRect(skia.Rect(x - 60, 492, x - 50, 600), paint(0x8D6E4A))
        c.drawRect(skia.Rect(x + 50, 492, x + 60, 600), paint(0x8D6E4A))


def schoolyard(c, t, zoom=1.0, focus=(980, 430), adam=False):
    c.save()
    fx, fy = focus
    c.translate(fx, fy)
    c.scale(zoom, zoom)
    c.translate(-fx, -fy)
    vgrad(c, 0xBFE6F5, 0xEAF7FB, 0, 300)
    c.drawRect(skia.Rect(0, 230, W, 330), paint(0xE6CDA8))          # mur de l'école
    for x in range(0, W, 60):
        c.drawRect(skia.Rect(x, 230, x + 56, 236), paint(0xD3B58B))
    c.drawRect(skia.Rect(0, 330, W, H), paint(0xE3E0D6))            # cour
    c.drawCircle(640, 520, 90, paint(0xFFFFFF, 0, stroke=6))
    path = skia.Path()
    path.addCircle(640, 540, 110)
    c.drawPath(path, paint(0xFFFFFF, 160, stroke=6))
    # arbre
    c.drawRect(skia.Rect(150, 200, 180, 400), paint(0x8B6B47))
    for dx, dy, r in ((-40, 190, 70), (40, 180, 75), (0, 140, 80)):
        c.drawCircle(165 + dx, dy, r, paint(0x6DAA5C))
    # enfants qui jouent au loin
    for i, (x0, sh) in enumerate(((420, 0x4C7BD0), (560, 0xC84C6A), (720, 0x7A58B5))):
        x = x0 + 50 * math.sin(t * 2.2 + i * 2)
        y = 470 - abs(math.sin(t * 6 + i)) * 10
        kid(c, x, y, 0.55, 0xE2AE85 if i != 1 else 0x9B6A45, 0x2C1E15, sh, look=math.sin(t + i))
    c.drawCircle(560 + 120 * math.sin(t * 2.2), 455 - abs(math.sin(t * 4.4)) * 60, 12, paint(0xF2C14E))
    # le banc, et Sami seul
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(900, 392, 1080, 406), 5, 5), paint(0x9C7A52))
    c.drawRect(skia.Rect(912, 406, 922, 440), paint(0x7A5E3E))
    c.drawRect(skia.Rect(1058, 406, 1068, 440), paint(0x7A5E3E))
    kid(c, 990, 440, 0.62, sitting=True, look=-0.6, **SAMI)
    c.restore()
    if adam:
        kid(c, 250, 800, 1.7, back=True, **ADAM)


def mecca(c, t, pan=0.0, warm=0.0):
    sky_top = mix(0x9FD0E6, 0xF2C98A, warm * 0.6)
    sky_bot = mix(0xFBE6C2, 0xFFD9A0, warm)
    vgrad(c, sky_top, sky_bot, 0, 470)
    sun_r = 46 + 10 * warm
    p = skia.Paint(AntiAlias=True)
    p.setShader(skia.GradientShader.MakeRadial(skia.Point(980 - pan * 0.2, 170), sun_r * 4,
                                               [C(0xFFF2C6, int(140 + 100 * warm)), C(0xFFF2C6, 0)]))
    c.drawCircle(980 - pan * 0.2, 170, sun_r * 4, p)
    c.drawCircle(980 - pan * 0.2, 170, sun_r, paint(0xFFF4D2))
    c.save(); c.translate(-pan * 0.3, 0)
    hills(c, 330, 120, 0xE9C391, phase=0.4, n=2)
    c.restore()
    c.save(); c.translate(-pan * 0.6, 0)
    hills(c, 400, 90, 0xDDB079, phase=1.7, n=3)
    c.restore()
    c.save(); c.translate(-pan, 0)
    c.drawRect(skia.Rect(-200, 430, W + 400, H), paint(0xEFD7AE))
    # maisons basses
    xs = [40, 150, 240, 330, 760, 860, 960, 1080, 1180, 1290]
    for i, x in enumerate(xs):
        h = 70 + (i * 37) % 50
        w = 90 + (i * 23) % 30
        c.drawRect(skia.Rect(x, 450 - h, x + w, 452), paint(HOUSE))
        c.drawRect(skia.Rect(x + w - 16, 450 - h, x + w, 452), paint(HOUSE_SH))
        c.drawRect(skia.Rect(x + 20, 450 - h + 22, x + 34, 450 - h + 40), paint(WIN))
    # la Kaaba au loin
    kx, ky = 560, 452
    c.drawRect(skia.Rect(kx, ky - 92, kx + 110, ky), paint(0x232323))
    c.drawRect(skia.Rect(kx + 80, ky - 92, kx + 110, ky), paint(0x111111))
    c.drawRect(skia.Rect(kx, ky - 72, kx + 110, ky - 64), paint(0xC9A24A))
    c.restore()
    # premier plan
    c.drawRect(skia.Rect(0, 560, W, H), paint(0xE8CB98))
    poly(c, [(0, 600), (200, 575), (420, 590), (640, 570), (900, 592), (W, 578), (W, H), (0, H)], 0xDDB984)
    if warm > 0:
        c.drawRect(skia.Rect(0, 0, W, H), paint(0xFFB84D, int(40 * warm)))


def kaaba_shade(c, t):
    s = 1.0 + 0.08 * ease(t / 20)
    c.save()
    c.translate(W / 2, 300)
    c.scale(s, s)
    c.translate(-W / 2, -300)
    vgrad(c, 0xF6D79F, 0xFCEBC9, 0, 400)
    c.drawRect(skia.Rect(0, 400, W, H), paint(0xF1DCB2))
    # la Kaaba, grande, à gauche
    c.drawRect(skia.Rect(110, 60, 470, 410), paint(0x232323))
    c.drawRect(skia.Rect(380, 60, 470, 410), paint(0x141414))
    c.drawRect(skia.Rect(110, 125, 470, 153), paint(0xC9A24A))
    for x in range(130, 460, 36):
        c.drawCircle(x, 139, 5, paint(0xE6C873))
    # son ombre sur le sol
    poly(c, [(470, 410), (470, 360), (1080, 410), (1160, 520), (520, 520)], 0xD7BC8E)
    # la place du grand-père : un tapis dans l'ombre, vide, avec des coussins autour, vides aussi
    reveal = ease((t - 2.0) / 2.0)
    layer = c.saveLayerAlpha(None, int(255 * reveal))
    rug = skia.Rect(700, 420, 990, 482)
    c.drawRRect(skia.RRect.MakeRectXY(rug, 8, 8), paint(0x9E3B2F))
    c.drawRRect(skia.RRect.MakeRectXY(rug.makeInset(10, 8), 6, 6), paint(0xE2B45A, stroke=4))
    for x in range(734, 950, 36):
        poly(c, [(x, 451), (x + 12, 439), (x + 24, 451), (x + 12, 463)], 0xE2B45A)
    for cx, cy in ((655, 455), (1035, 455), (745, 506), (845, 510), (945, 506)):
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(cx - 34, cy - 13, cx + 34, cy + 13), 13, 13), paint(0x3F7E8C))
    c.restoreToCount(layer)
    c.restore()


def alley(c, t):
    k = ease(t / 7)
    vgrad(c, mix(0xA9D4EA, 0xF0A86A, k), mix(0xF7E3C0, 0xF6C98F, k), 0, 400)
    c.drawRect(skia.Rect(0, 520, W, H), paint(0xE2C595))
    poly(c, [(0, 0), (330, 120), (330, 560), (0, H)], 0xE8D0A6)
    poly(c, [(W, 0), (950, 120), (950, 560), (W, H)], 0xDCBF92)
    c.drawRect(skia.Rect(330, 150, 950, 560), paint(HOUSE))
    c.drawRect(skia.Rect(330, 140, 950, 160), paint(HOUSE_SH))
    # porte ouverte, lumière chaude à l'intérieur
    c.drawRect(skia.Rect(560, 330, 720, 560), paint(0xFFD27A))
    p = skia.Paint(AntiAlias=True)
    p.setShader(skia.GradientShader.MakeRadial(skia.Point(640, 470), 240, [C(0xFFE4A3, 160), C(0xFFE4A3, 0)]))
    c.drawCircle(640, 470, 240, p)
    poly(c, [(560, 330), (520, 345), (520, 575), (560, 560)], 0x8A6440)
    c.drawRect(skia.Rect(420, 240, 470, 290), paint(WIN))
    c.drawRect(skia.Rect(810, 240, 860, 290), paint(WIN))


def open_sky(c, t):
    k = ease(t / 15)
    vgrad(c, mix(0x7DB6DA, 0x2C3E6B, k), mix(0xF8DDB0, 0xC98E6A, k), 0, 520)
    for i in range(28):
        x = (i * 211) % W
        y = 30 + (i * 97) % 330
        a = clamp01((t - 6 - (i % 7) * 0.8) / 1.5)
        if a > 0:
            c.drawCircle(x, y, 1.8 + (i % 3) * 0.6, paint(0xFFF7DD, int(220 * a)))
    hills(c, 520, 110, mix(0xD9A96E, 0x5B4A5E, k), phase=0.9, n=2)
    hills(c, 600, 80, mix(0xC8925A, 0x47394E, k), phase=2.2, n=3)


def refrain(c, t):
    vgrad(c, 0xE3F4E8, 0xF7FBF6)
    text = 'Celui qui est seul, je vais vers lui.'
    n = int(clamp01((t - 0.6) / 2.6) * len(text))
    size = 62
    lines = wrap(text, size, W - 260, TF_TITLE)
    shown = 0
    y = H / 2 - (len(lines) - 1) * size * 0.65 + 20
    for ln in lines:
        part = ln[:max(0, n - shown)]
        shown += len(ln) + 1
        tw = measure(ln, size, TF_TITLE)
        draw_text(c, part, (W - tw) / 2, y, size, 0x1F6F4A, tf=TF_TITLE)
        y += size * 1.3


def question(c, t):
    vgrad(c, 0xFFF1D6, 0xFFF9EC)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(470, 330, 810, 350), 6, 6), paint(0x9C7A52))
    c.drawRect(skia.Rect(490, 350, 504, 420), paint(0x7A5E3E))
    c.drawRect(skia.Rect(776, 350, 790, 420), paint(0x7A5E3E))
    kid(c, 640, 420, 0.95, sitting=True, look=-0.4, **SAMI)
    for i, ln in enumerate(('Sami est seul sur son banc.', 'Que peut faire Adam ?')):
        size = 50 if i else 40
        tw = measure(ln, size, TF_TITLE)
        draw_text(c, ln, (W - tw) / 2, 120 + i * 70, size, 0x8A4B00 if i else INK, tf=TF_TITLE)


# ---------- Les plans ----------

def with_captions(draw, items, top=False):
    def f(c, t):
        draw(c, t)
        txt, a = captions_at(t, items)
        caption(c, txt, a, top=top)
    return f


SCENES = [
    Scene('01_classe', 9.0, with_captions(classroom, [
        (0.6, 5.0, "Lundi matin, une chaise vide se remplit dans la classe d'Adam."),
        (5.0, 8.8, "C'est Sami, le nouveau.")])),
    Scene('02_cour', 7.0, with_captions(lambda c, t: schoolyard(c, t), [
        (0.5, 6.8, "À la récré, Sami s'assoit tout seul sur un banc.")])),
    Scene('03_mecque', 17.0, with_captions(lambda c, t: mecca(c, t, pan=ease(t / 17) * 160), [
        (2.0, 7.0, "À La Mecque, il y a très longtemps, est né Muhammad ﷺ."),
        (7.0, 11.5, "Son papa était mort avant sa naissance."),
        (11.5, 16.8, "À six ans, il a perdu sa maman.")]), fade_in=1.2, fade_out=0),
    Scene('04_lumiere', 7.0, with_captions(lambda c, t: mecca(c, t, pan=160, warm=ease(t / 5)), [
        (2.0, 6.8, "Mais Allah ne l'a pas laissé seul.")]), fade_in=0),
    Scene('05_kaaba', 24.0, with_captions(kaaba_shade, [
        (0.8, 6.0, "Son grand-père, Abd al-Muttalib, l'a pris avec lui."),
        (6.0, 11.5, "À l'ombre de la Kaaba, le grand-père avait une place spéciale."),
        (11.5, 16.5, "Ses grands fils s'asseyaient autour, jamais dessus."),
        (18.0, 23.8, "Mais lui laissait le petit Muhammad ﷺ s'y asseoir, près de lui.")])),
    Scene('06_ruelle', 8.0, with_captions(alley, [
        (0.6, 7.8, "Plus tard, son oncle Abou Talib l'a aimé et protégé.")])),
    Scene('07_ciel', 16.0, with_captions(open_sky, [
        (2.0, 9.0, "Dans le Coran, Allah rappelle qu'Il l'a trouvé orphelin et lui a donné un abri."),
        (9.0, 15.8, "Devenu grand, il a dit : qui s'occupe d'un orphelin sera près de lui au Paradis.")])),
    Scene('08_banc', 8.0, with_captions(lambda c, t: schoolyard(c, t, zoom=1 + 0.5 * ease(t / 8), adam=True), [
        (0.6, 3.8, "Sami n'est pas orphelin."),
        (3.8, 7.8, "Mais aujourd'hui, il est seul.")], top=True)),
    Scene('09_retenir', 6.5, refrain),
    Scene('10_question', 5.0, question, fade_out=0.8),
]

if __name__ == '__main__':
    cmd = sys.argv[1]
    if cmd == 'frames':
        for s in SCENES:
            for frac in (0.15, 0.6, 0.95):
                save_png(s, s.duration * frac, f'/tmp/vid/frames/{s.name}_{int(frac*100):02d}.png')
    elif cmd == 'render':
        for s in SCENES:
            encode(s, f'/tmp/vid/out/{s.name}.mp4')
            print('ok', s.name, flush=True)
