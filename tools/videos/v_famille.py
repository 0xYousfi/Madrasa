"""Les vidéos du pilote « la famille de l'enfant » (docs/histoire/famille.md).

L'enfant (« tu ») et sa famille (Maman, Papa, Papi) restent hors champ : la caméra voit ce que
l'enfant voit, et la famille se reconnaît à ses objets (la tasse de Papa, le fauteuil et le livre
de Papi). Les autres plans des vidéos d'origine sont repris tels quels, sans personnages.
Usage : python3 v_famille.py <id> frames|render"""
import contextlib
import math
import sys

import skia

import v_croire_allah_createur as VC
import v_graine_fin as VG
from decors import living_room, question_card, refrain
from film import Film
from kit import (W, H, TF_TITLE, blink_at, clamp01, draw_text, ease, lerp, paint, poly, pop, vgrad)


@contextlib.contextmanager
def personne(*modules):
    """Le temps d'un dessin, les personnages des anciens plans ne sont plus dessinés."""
    saved = [(m, m.kid, getattr(m, 'adult', None)) for m in modules]
    for m in modules:
        m.kid = lambda *a, **k: None
        if hasattr(m, 'adult'):
            m.adult = lambda *a, **k: None
    try:
        yield
    finally:
        for m, k, a in saved:
            m.kid = k
            if a is not None:
                m.adult = a


def sans_personne(draw, *modules):
    def f(c, t, d, m):
        with personne(*modules):
            draw(c, t, d, m)
    return f


# ---------- Les objets de la famille ----------

def tasse_papa(c, x, y, t, s=1.0):
    """La tasse de Papa, à sa place : on sait qu'il est là."""
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(x - 26 * s, y - 50 * s, x + 26 * s, y), 8, 8), paint(0x4C7BD0))
    p = skia.Path()
    p.addArc(skia.Rect(x + 16 * s, y - 40 * s, x + 46 * s, y - 14 * s), -90, 180)
    c.drawPath(p, paint(0x4C7BD0, stroke=7 * s))
    for k in range(2):
        yy = y - 60 * s - ((t * 18 + k * 22) % 44)
        c.drawCircle(x + 6 * math.sin(t * 2 + k), yy, 5 * s, paint(0xFFFFFF, int(150 * (1 - ((t * 18 + k * 22) % 44) / 44))))


def fauteuil_papi(c, t, x=820, y=600, book_open=1.0):
    """Le fauteuil de Papi, son livre ouvert, la lampe du soir."""
    g = skia.Paint(AntiAlias=True)
    g.setShader(skia.GradientShader.MakeRadial(skia.Point(x + 230, 250), 320,
                                               [skia.Color4f.FromColor(0x66FFD98A), skia.Color4f.FromColor(0x00FFD98A)]))
    c.drawCircle(x + 230, 250, 320, g)
    c.drawLine(x + 230, 600, x + 230, 260, paint(0x6B4A2E, stroke=8))   # la lampe
    poly(c, [(x + 180, 260), (x + 280, 260), (x + 255, 200), (x + 205, 200)], 0xF2C14E)
    # le fauteuil
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(x - 150, 330, x + 110, 520), 40, 40), paint(0x8E3B33))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(x - 170, 450, x + 130, 560), 26, 26), paint(0xA8473D))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(x - 190, 420, x - 120, 570), 24, 24), paint(0x7A3029))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(x + 80, 420, x + 150, 570), 24, 24), paint(0x7A3029))
    c.drawRect(skia.Rect(x - 170, 560, x - 150, y), paint(0x5A3A22))
    c.drawRect(skia.Rect(x + 110, 560, x + 130, y), paint(0x5A3A22))
    # le coussin où tu vas t'asseoir, près de lui
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(x - 400, 560, x - 250, 600), 18, 18), paint(0xF2C14E))
    # le livre ouvert sur l'accoudoir
    o = ease(book_open)
    c.save(); c.translate(x + 115, 410)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-70 * o - 4, -8, 70 * o + 4, 8), 4, 4), paint(0x1F6F4A))
    c.drawRect(skia.Rect(-66 * o, -14, 0, 2), paint(0xFFF8E8))
    c.drawRect(skia.Rect(0, -14, 66 * o, 2), paint(0xFFF8E8))
    c.restore()
    # une tasse de thé fumante
    tasse_papa(c, x - 230, 600, t, 0.6)


def papi_raconte(c, t, d, m):
    """« Le soir, Papi s'assoit près de toi. Il te raconte une histoire. »"""
    living_room(c, t, light=0.8)
    c.drawRect(skia.Rect(600, 550, 1000, 610), paint(0xD9C3A0))   # le tapis de prière est rangé
    c.drawRect(skia.Rect(0, 0, W, H), paint(0x1B2A4A, 70))   # le soir
    fauteuil_papi(c, t, book_open=clamp01((t - 1.0) / 1.2))
    s = pop(t, d * 0.55)
    if s > 0:   # les étoiles d'une histoire qui commence
        for k in range(7):
            a = k * 0.9 + t * 0.6
            c.drawCircle(935 + math.cos(a) * 90 * s, 330 + math.sin(a) * 40 * s - 30 * s, 5, paint(0xFFF2C6, int(220 * s)))


# ---------- croire-allah-createur ----------

def dessin_pov(c, t, d, m):
    """Tu dessines : on voit ta feuille, le crayon dessine la maison, l'arbre, le soleil."""
    vgrad(c, 0xE0A66E, 0xC98A55)
    for k in range(6):
        c.drawLine(0, 120 * k + 40, W, 120 * k + 60, paint(0xB97F4C, stroke=3))   # le bois de la table
    c.save(); c.translate(250, 60); c.rotate(-2)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(0, 0, 780, 560), 8, 8), paint(0xFFFFFF))
    k = clamp01((t - 0.3) / max(m['01'][1] - 1.0, 1))
    tip = (120, 400)
    if k > 0.05:
        c.drawRect(skia.Rect(80, 280, 280, 460), paint(0xF5B971, stroke=7))
        poly(c, [(60, 288), (180, 180), (300, 288)], 0xE8705F)
        c.drawRect(skia.Rect(150, 370, 210, 460), paint(0x8B6B47, stroke=6))
        tip = (280, 300)
    if k > 0.3:
        c.drawLine(420, 460, 420, 330, paint(0x8B6B47, stroke=12))
        c.drawCircle(420, 300, 62, paint(0x6DAA5C))
        tip = (470, 280)
    if k > 0.55:
        c.drawCircle(650, 120, 50, paint(0xF2C14E))
        for a in range(0, 360, 45):
            r = math.radians(a + t * 20)
            c.drawLine(650 + math.cos(r) * 62, 120 + math.sin(r) * 62, 650 + math.cos(r) * 84, 120 + math.sin(r) * 84,
                       paint(0xF2C14E, stroke=6))
        tip = (700, 160)
    if k > 0.75:
        for j in range(5):
            x = 520 + j * 50
            c.drawCircle(x, 455, 12, paint((0xE8705F, 0xB98AE0, 0xF2C14E)[j % 3]))
            c.drawLine(x, 467, x, 500, paint(0x6DAA5C, stroke=4))
        tip = (740, 470)
    c.restore()
    # le crayon, tenu hors champ : il bouge sur la feuille
    px, py = 250 + tip[0] + 14 * math.sin(t * 9), 60 + tip[1] + 8 * math.cos(t * 7)
    if t > m['01'][1] - 1.6:
        px, py = 250 + tip[0] + 60, 60 + tip[1] - 90   # le crayon s'arrête, en l'air
    c.save(); c.translate(px, py); c.rotate(35)
    c.drawRect(skia.Rect(-8, -170, 8, 0), paint(0x4C7BD0))
    poly(c, [(-8, 0), (8, 0), (0, 22)], 0xF2D6A0)
    c.restore()
    q = pop(t, m['01'][1] - 1.4)
    if q > 0:
        c.save(); c.translate(1120, 140); c.scale(q, q)
        c.drawCircle(0, 0, 56, paint(0xFFFFFF))
        draw_text(c, '?', -20, 28, 80, 0x8A4B00, tf=TF_TITLE)
        c.restore()


def monde_famille(c, t, d, m):
    """Le monde fleurit ; sur « ta famille », une maison s'éclaire ; sur « Et toi aussi ! », un cœur."""
    with personne(VC):
        VC.world_blooms(c, t, d, m)
    f = VC.appear(t, m, '06')
    if f > 0:
        lay = c.saveLayerAlpha(None, int(255 * f))
        x, y = 640, 620
        c.drawRect(skia.Rect(x - 110, y - 150, x + 110, y), paint(0xF5E3C8))
        poly(c, [(x - 135, y - 145), (x, y - 250), (x + 135, y - 145)], 0xC85A4A)
        for wx in (x - 70, x + 30):
            c.drawRect(skia.Rect(wx, y - 115, wx + 44, y - 70), paint(0xFFE08A))
        c.drawRect(skia.Rect(x - 22, y - 70, x + 22, y), paint(0x8B5E3C))
        c.restoreToCount(lay)
    h = pop(t, m['07'][0]) if '07' in m else 0
    if h > 0:
        b = 1 + 0.08 * max(0, math.sin(t * 6))
        c.save(); c.translate(640, 300); c.scale(h * b, h * b)
        p = skia.Path()
        p.moveTo(0, 50); p.cubicTo(-90, -8, -50, -75, 0, -33); p.cubicTo(50, -75, 90, -8, 0, 50)
        c.drawPath(p, paint(0xE04B5A))
        c.restore()


def figure_yeux(c, t):
    """Deux yeux grands ouverts, et un papillon."""
    for k, x in enumerate((560, 720)):
        c.drawOval(skia.Rect(x - 60, 470, x + 60, 560), paint(0xFFFFFF))
        c.drawOval(skia.Rect(x - 60, 470, x + 60, 560), paint(0x1D2B24, stroke=5))
        c.drawCircle(x + 10 * math.sin(t * 1.5), 515, 24, paint(0x6A4C3A))
        c.drawCircle(x + 10 * math.sin(t * 1.5), 515, 11, paint(0x1D2B24))
    if int(t * 3) % 11 == 0:
        c.drawRect(skia.Rect(480, 465, 800, 565), paint(0xFFF5E4))   # un clin d'œil
    bx, by = 640 + 160 * math.sin(t * 0.9), 420 + 30 * math.cos(t * 1.7)
    fl = abs(math.sin(t * 10))
    c.drawOval(skia.Rect(bx - 22 * fl, by - 14, bx, by + 10), paint(0xF5A524))
    c.drawOval(skia.Rect(bx, by - 14, bx + 22 * fl, by + 10), paint(0xF5A524))


# ---------- pratique-invocation-repas ----------

def diner_pov(c, t, d, m):
    """Au dîner : ta fourchette pioche partout ; en face, la tasse de Papa ; Papa sourit (sa bulle)."""
    with personne(VG):
        VG.repas_diner(c, t, d, m)
    tasse_papa(c, 1100, 440, t)


def repas_toi(c, t, d, m):
    """Tu manges de la main droite, devant toi ; à la fin, « al-hamdu lillah »."""
    with personne(VG):
        VG.repas_adam(c, t, d, m)
    tasse_papa(c, 1100, 440, t)


# ---------- coran-adam ----------

def tache(c, t, d, m):
    with personne(VG):
        VG.adam_chambre(c, t, d, m)


def porte_torchon(c, t, d, m):
    """La porte s'ouvre ; un torchon arrive sur la tache, qui s'efface."""
    living_room(c, t)
    c.drawRect(skia.Rect(1080, 250, 1240, 600), paint(0x5A3A22))
    op = ease(t / 0.8)
    c.drawRect(skia.Rect(1080, 250, lerp(1240, 1100, op), 600), paint(0x7A5232))
    k = ease(clamp01((t - 1.6) / 1.4))
    c.drawOval(skia.Rect(440 + 120 * k, 580 + 20 * k, 780 - 120 * k, 642 - 20 * k), paint(0xF29E38, int(220 * (1 - k))))
    x = lerp(1160, 640, ease(clamp01((t - 0.6) / 1.2)))
    wipe = 30 * math.sin(t * 9) * clamp01((t - 1.6) / 0.3) * (1 - clamp01((t - 3.0) / 0.3))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(x - 40 + wipe, 590, x + 40 + wipe, 622), 6, 6), paint(0xFFFFFF))
    c.drawLine(x - 40 + wipe, 600, x + 40 + wipe, 600, paint(0x4C7BD0, stroke=3))
    s = pop(t, 2.8)
    if s > 0:   # le pardon : quelques étincelles
        for j in range(6):
            a = j * 1.05 + t
            c.drawCircle(640 + math.cos(a) * 140 * s, 560 + math.sin(a) * 50 * s, 6, paint(0xF5A524, int(220 * s)))


def figure_verre(c, t):
    """Le verre renversé et sa tache, sur le tapis."""
    c.drawOval(skia.Rect(480, 600, 820, 650), paint(0xF29E38, 220))
    c.save(); c.translate(600, 610); c.rotate(-90)
    poly(c, [(-22, 0), (22, 0), (28, -70), (-28, -70)], 0xE7F3F8)
    c.restore()


def plan(video):
    film = Film(video)
    Q = lambda lines, fig=None: (lambda c, t, d, m: question_card(c, t, lines, fig))
    if video == 'croire-allah-createur':
        old = {p[0]: p for p in VC.PLAN}
        P = [
            ('01_dessin', dessin_pov, ['01'], 0.8, 1.0, {}),
            old['02_page'],
            ('03_monde', monde_famille, ['04', '05', '06', '07'], 0.8, 1.2, dict(top=True)),
            old['04_sens'],
            old['05_merci'],
            ('06_retenir', lambda c, t, d, m: refrain(c, t, "Allah m'a donné la vie : Al-hamdu lillah !",
                                                      arabic='الْحَمْدُ لِلَّهِ'), ['14'], 0.6, 1.8, dict(no_caption=True)),
            ('07_question', Q(['Tu veux remercier Allah', 'pour tes yeux.', 'Que peux-tu dire ?'], figure_yeux),
             ['15'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
        ]
        return film, P
    _, old = VG.plan(video)
    old = {p[0]: p for p in old}
    if video == 'coran-adam':
        P = [
            ('01_chambre', tache, ['01'], 0.8, 1.0, dict(top=True)),
            ('01b_papi', papi_raconte, ['01b'], 0.6, 1.4, dict(top=True)),
            old['02_ciel'], old['03_jardin'], old['04_arbre'], old['05_pardon'],
            ('06_porte', porte_torchon, [], 0.6, 3.6, {}),
            old['07_retenir'],
            ('08_question', Q(['Tu as renversé ton jus.', 'Que peux-tu faire, comme Adam ?'], figure_verre), ['11'], 0.5,
             2.2, dict(no_caption=True, fade_out=0.8)),
        ]
    elif video == 'pratique-invocation-repas':
        P = [
            ('01_diner', diner_pov, ['01'], 0.8, 1.0, dict(top=True)),
            old['02_autrefois'], old['03_conseils'], old['04_temps'],
            ('05_toi', repas_toi, ['08', '09'], 0.6, 2.0, dict(top=True)),
            old['06_retenir'],
            ('07_question', Q(["Qu'a conseillé le Prophète ﷺ", "à 'Umar pendant le repas ?"]), ['11'], 0.5, 2.2,
             dict(no_caption=True, fade_out=0.8)),
        ]
    return film, P


if __name__ == '__main__' and len(sys.argv) > 2:
    film, PLAN = plan(sys.argv[1])
    scenes = film.build(PLAN)
    if sys.argv[2] == 'frames':
        from kit import render_frame
        import os
        os.makedirs('/tmp/vid/fam', exist_ok=True)
        for s in scenes:
            for f in (0.3, 0.85):
                render_frame(s, s.duration * f).save(f'/tmp/vid/fam/{film.video}_{s.name}_{int(f * 100)}.png', skia.kPNG)
    else:
        film.render(f'/tmp/vid/out_fam_{film.video}', f'/tmp/vid/{film.video}.mp4')
