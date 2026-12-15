"""Les 4 leçons d'arabe du 9 décembre 2026 : compter de 1 à 5 et de 6 à 10, les lettres se
donnent la main, les voyelles longues — d'après docs/storyboards/<id>.md.
Usage : python3 v_arabe_compter.py <id de la leçon> [frames|render]

Règle absolue : aucun personnage. Ni l'enfant, ni sa famille, ni main, ni doigt, ni silhouette.
On voit des objets (dattes, oranges, la théière de Mamie, les clés de Papa, le fauteuil de Papi),
des lettres et des mots. Les sous-titres arabes sont façonnés (HarfBuzz) pour que les lettres
se lient et se lisent de droite à gauche."""
import math
import os
import sys

import skia

import decors
import kit
from decors import kitchen, living_room, refrain
from film import Film
from kit import W, H, INK, TF_TEXT, clamp01, ease, hills, lerp, mix, paint, poly, pop, vgrad
from v_famille import fauteuil_papi
from v_fleurs_1 import Q, rrect
from v_fleurs_2 import elephant
from v_fleurs_3 import ap
from v_jeune_arbre_1 import glow, label
from v_jeune_arbre_2 import lantern
from v_lettres import AMIRI, ORANGE, PECHE, _font, date_fruit, door, peach, shape

VERT = 0x26A05E       # la lettre qui allonge, la bonne forme
JAUNE = 0xF5C542      # les traits de liaison, les points
GRIS = 0x8C8C8C


# ---------- Texte arabe façonné dans les sous-titres et les cartes ----------

def _parts(s):
    """(espaces avant, cœur, espaces après) d'un morceau arabe."""
    core = s.strip(' ')
    lead = len(s) - len(s.lstrip(' '))
    return lead, core, len(s) - len(core) - lead


def _measure(text, size, tf=TF_TEXT):
    total, sp = 0.0, skia.Font(tf, size).measureText(' ')
    for s, ar in kit._runs(text):
        if ar:
            lead, core, trail = _parts(s)
            total += (lead + trail) * sp + (shape(core, size * 1.15)[1] if core else 0)
        else:
            total += skia.Font(tf, size).measureText(s)
    return total


def _draw_text(c, text, x, y, size, color=INK, tf=TF_TEXT, a=255):
    sp = skia.Font(tf, size).measureText(' ')
    for s, ar in kit._runs(text):
        if ar:
            lead, core, trail = _parts(s)
            x += lead * sp
            if core:
                x += glyphs(c, core, x, y, size * 1.15, lambda cl: color, a)
            x += trail * sp
        else:
            f = skia.Font(tf, size)
            f.setSubpixel(True)
            c.drawString(s, x, y, f, paint(color, a))
            x += f.measureText(s)
    return x


def _is_ar(tok):
    core = tok.strip('.,:;!?…«»() ')
    return bool(core) and all(0x0600 <= ord(ch) <= 0x06FF for ch in core.replace(' ', ''))


def _wrap(text, size, maxw, tf=TF_TEXT):
    """Comme kit.wrap, mais une suite de lettres arabes séparées ne se coupe pas."""
    words = []
    for w in text.split(' '):
        if words and _is_ar(w) and _is_ar(words[-1]):
            words[-1] += ' ' + w
        else:
            words.append(w)
    lines, cur = [], ''
    for w in words:
        test = (cur + ' ' + w).strip()
        if _measure(test, size, tf) <= maxw or not cur:
            cur = test
        else:
            lines.append(cur)
            cur = w
    if cur:
        lines.append(cur)
    return lines


for _m in (kit, decors):
    _m.measure, _m.draw_text, _m.wrap = _measure, _draw_text, _wrap


def glyphs(c, text, x, y, size, color_of, a=255, shift=None):
    """Dessine un texte arabe façonné à partir de x (bord gauche) ; color_of(groupe) → couleur ;
    shift(groupe) → décalage horizontal. Renvoie la largeur."""
    gl, w = shape(text, size)
    font = skia.Font(_font(AMIRI)[2], size)
    for g, gx, gy, cl, adv in gl:
        col = color_of(cl)
        if col is None:
            continue
        dx = shift(cl) if shift else 0
        b = skia.TextBlobBuilder()
        b.allocRunPos(font, [g], [skia.Point(gx, gy)])
        c.drawTextBlob(b.make(), x + dx, y, paint(col, a))
    return w


def word(c, text, cx, y, size, color=INK, a=255, colors=None, shift=None):
    """Mot arabe centré ; colors = {indice du caractère: couleur} (le groupe HarfBuzz)."""
    w = shape(text, size)[1]
    glyphs(c, text, cx - w / 2, y, size, lambda cl: (colors or {}).get(cl, color), a, shift)
    return w


def cluster_box(text, size, cluster):
    """Boîte (gauche, droite) d'un groupe dans le mot, depuis le bord gauche."""
    gl, w = shape(text, size)
    font = skia.Font(_font(AMIRI)[2], size)
    xs = []
    for g, gx, gy, cl, adv in gl:
        if cl == cluster:
            r = font.getPath(g).computeTightBounds()
            if r.width() > 0:
                xs.append((gx + r.left(), gx + r.right(), gy + r.top(), gy + r.bottom()))
    if not xs:
        return None
    return min(a[0] for a in xs), max(a[1] for a in xs), min(a[2] for a in xs), max(a[3] for a in xs)


def dashed(c, x0, y0, x1, y1, color=JAUNE, a=255, w=6, step=18):
    n = max(1, int(math.hypot(x1 - x0, y1 - y0) / step))
    for k in range(0, n, 2):
        c.drawLine(lerp(x0, x1, k / n), lerp(y0, y1, k / n), lerp(x0, x1, (k + 1) / n), lerp(y0, y1, (k + 1) / n),
                   paint(color, a, stroke=w))


def tag(c, txt, cx, y, size=34, color=ORANGE, a=1.0):
    label(c, txt, cx, y, size, color, a=a)


def still(name, draw, ids, lead=0.3, tail=0.6, **opts):
    """Un plan qui s'enchaîne sans fondu (même décor que le précédent)."""
    o = dict(fade_in=0, fade_out=0)
    o.update(opts)
    return (name, draw, ids, lead, tail, o)


# ======================= Objets de la famille =======================

def theiere(c, t, x, y, s=1.0):
    """La théière argentée de Mamie sur son plateau doré, avec deux verres."""
    c.save(); c.translate(x, y); c.scale(s, s)
    c.drawOval(skia.Rect(-150, -14, 150, 22), paint(0xD9B44A))
    c.drawOval(skia.Rect(-150, -20, 150, 12), paint(0xE6C766))
    for gx in (-105, 95):    # deux verres de thé
        poly(c, [(gx - 20, -80), (gx + 20, -80), (gx + 15, -6), (gx - 15, -6)], 0xC8662E, 200)
        c.drawLine(gx - 20, -80, gx + 20, -80, paint(0xD9B44A, stroke=4))
    c.drawOval(skia.Rect(-55, -110, 55, -6), paint(0xC9CED6))                     # le corps
    p = skia.Path(); p.moveTo(45, -60); p.cubicTo(90, -70, 95, -110, 120, -130)    # le bec
    c.drawPath(p, paint(0xB4BAC4, stroke=12))
    p = skia.Path(); p.addArc(skia.Rect(-85, -95, -35, -35), 90, 180)              # l'anse
    c.drawPath(p, paint(0xB4BAC4, stroke=9))
    poly(c, [(-28, -108), (28, -108), (0, -150)], 0xB4BAC4)                        # le couvercle pointu
    c.drawCircle(0, -152, 7, paint(0xD9B44A))
    for k in range(3):    # la vapeur
        f = ((t * 0.5 + k / 3) % 1)
        c.drawCircle(125 + 8 * math.sin(t * 2 + k), -140 - f * 70, 7 * (1 - f) + 3, paint(0xFFFFFF, int(170 * (1 - f))))
    c.restore()


def cles(c, x, y, s=1.0):
    """Les clés de Papa : trois clés dorées sur un anneau, un porte-clés feuille verte."""
    c.save(); c.translate(x, y); c.scale(s, s)
    c.drawCircle(0, 0, 22, paint(0xB8902E, stroke=5))
    for k, ang in enumerate((-35, 10, 55)):
        c.save(); c.rotate(ang); c.translate(0, 22)
        c.drawCircle(0, 16, 15, paint(0xE2B84A))
        c.drawCircle(0, 16, 6, paint(0xE3C79A))
        c.drawRect(skia.Rect(-5, 28, 5, 88), paint(0xE2B84A))
        c.drawRect(skia.Rect(5, 66, 15, 74), paint(0xE2B84A)); c.drawRect(skia.Rect(5, 80, 13, 88), paint(0xE2B84A))
        c.restore()
    c.save(); c.rotate(-120); c.translate(0, 30)
    p = skia.Path(); p.moveTo(0, 0); p.cubicTo(30, 20, 30, 60, 0, 80); p.cubicTo(-30, 60, -30, 20, 0, 0)
    c.drawPath(p, paint(0x3FA36B)); c.drawLine(0, 6, 0, 74, paint(0x2E7D4F, stroke=3))
    c.restore()
    c.restore()


def coran_rahl(c, x, y, s=1.0, glow_a=0.0):
    """Un Coran ouvert sur son support en bois croisé."""
    c.save(); c.translate(x, y); c.scale(s, s)
    if glow_a > 0:
        glow(c, 0, -70, 150, color=0xFFF2C6, a=150 * glow_a)
    c.drawLine(-70, 0, 60, -90, paint(0x8D6440, stroke=12)); c.drawLine(70, 0, -60, -90, paint(0x8D6440, stroke=12))
    poly(c, [(-95, -95), (0, -80), (0, -40), (-90, -58)], 0xFFF8E8)
    poly(c, [(95, -95), (0, -80), (0, -40), (90, -58)], 0xFFF8E8)
    c.drawLine(0, -80, 0, -40, paint(0x1F6F4A, stroke=4))
    for k in range(4):
        c.drawLine(-80, -82 + k * 9, -12, -72 + k * 9, paint(0xC9B99A, stroke=2))
        c.drawLine(12, -72 + k * 9, 80, -82 + k * 9, paint(0xC9B99A, stroke=2))
    c.restore()


# ======================= Je compte de 1 à 5 =======================
NB5 = ['وَاحِد', 'اِثْنَان', 'ثَلَاثَة', 'أَرْبَعَة', 'خَمْسَة']
PX, PY = 640, 450
PLATE_Y = PY


def slot_x(k):
    return PX + (2 - k) * 150     # de droite à gauche


def plate(c, t, n_dates, last_a=1.0, words_small=False, counter=True, oy=0):
    """L'assiette vue de haut, les cinq places, et n dattes posées (la dernière arrive)."""
    PY = PLATE_Y + oy
    vgrad(c, 0xF6E3C4, 0xEED3A8)
    for k in range(9):    # le bois de la table
        c.drawLine(0, 90 + k * 80, W, 90 + k * 80 + 10, paint(0xE2C291, stroke=3))
    c.drawOval(skia.Rect(PX - 430, PY - 150, PX + 430, PY + 160), paint(0xE6DCCF))
    c.drawOval(skia.Rect(PX - 420, PY - 155, PX + 420, PY + 150), paint(0xFFFFFF))
    c.drawOval(skia.Rect(PX - 350, PY - 115, PX + 350, PY + 110), paint(0xF4F0EA, stroke=3))
    for k in range(5):
        x = slot_x(k)
        c.drawOval(skia.Rect(x - 34, PY - 62, x + 34, PY + 62), paint(0xE3B98F, stroke=4))
    for k in range(n_dates):
        x, y, s = slot_x(k), PY, 1.1
        if k == n_dates - 1 and last_a < 1:
            e = ease(last_a)
            y = lerp(PY - 360, PY, e)
            s = 1.1 * (0.8 + 0.2 * e)
        c.save(); c.translate(x, y); c.rotate(8 * math.sin(k * 1.7))
        date_fruit(c, t, 0, 0, s)
        c.restore()
        if words_small:
            word(c, NB5[k], x, PY + 115, 40, ORANGE)
    if counter:
        for k in range(5):
            on = k < n_dates
            c.drawCircle(1180 - k * 30, 60, 11, paint(ORANGE if on else 0xE3B98F))


def sit_dattes5(c, t, d, m):
    kitchen(c, t)
    p = skia.Path()     # un petit bol bleu plein de dattes
    p.addArc(skia.Rect(700, 380, 840, 450), 0, 180)
    c.drawPath(p, paint(0x4C7BD0))
    for k in range(4):
        c.save(); c.translate(728 + k * 28, 404 - (k % 2) * 8); c.rotate(70)
        date_fruit(c, t, 0, 0, 0.36)
        c.restore()
    c.drawOval(skia.Rect(860, 412, 990, 446), paint(0xE6DCCF))     # l'assiette vide
    c.drawOval(skia.Rect(866, 408, 984, 440), paint(0xFFFFFF))
    theiere(c, t, 1080, 440, 0.62)
    q = pop(t, d * 0.55)
    if q > 0:
        c.save(); c.translate(930, 300); c.scale(q, q)
        rrect(c, -90, -48, 90, 48, 24, 0xFFFFFF)
        word(c, 'وَاحِد', -20, 18, 44, ORANGE)
        tag(c, '?', 58, 16, 44, ORANGE)
        c.restore()


def nombre(k, rid):
    def draw(c, t, d, m):
        a = ap(t, m, rid)
        plate(c, t, k + 1, last_a=clamp01((t - m[rid][0]) / 0.7))
        word(c, NB5[k], W / 2, 210, 120, ORANGE, int(255 * a))
    return draw


def plate_vide(c, t, d, m):
    plate(c, t, 0)


def cinq(c, t, d, m):
    """Les cinq dattes et le 5, puis l'horizon : la mosquée et les cinq moments de prière."""
    f = clamp01((t - m['10'][0] + 0.4) / 0.8) if '10' in m else 0.0
    if f < 1:
        plate(c, t, 5)
        label(c, '5', W / 2, 250, 150, ORANGE)
    if f > 0:
        c.saveLayer(None, paint(0xFFFFFF, int(255 * f)))
        horizon_prieres(c, t, clamp01((t - m['10'][0]) / max(0.1, m['10'][1] - m['10'][0])))
        c.restore()


ASTRES = [  # (couleur du ciel, astre)
    (0xF7C6C9, 'aube'), (0xBFE3F2, 'midi'), (0xF6C98A, 'apres'), (0xF2A07A, 'coucher'), (0x2A3F6E, 'nuit')]


def mosquee(c, x, y, s=1.0):
    c.save(); c.translate(x, y); c.scale(s, s)
    c.drawRect(skia.Rect(-90, -80, 90, 0), paint(0xFFFFFF))
    c.drawCircle(0, -80, 55, paint(0xFFFFFF))
    c.drawRect(skia.Rect(-90, -80, 90, -70), paint(0xFFFFFF))
    c.drawRect(skia.Rect(110, -190, 140, 0), paint(0xFFFFFF))
    poly(c, [(105, -190), (145, -190), (125, -230)], 0xFFFFFF)
    rrect(c, -22, -50, 22, 0, 18, 0x8D6440)
    c.drawLine(0, -135, 0, -160, paint(0xD9B44A, stroke=4))
    c.restore()


def horizon_prieres(c, t, prog):
    vgrad(c, 0xFBE3D4, 0xE7F1F7, 0, 560)
    hills(c, 560, 18, 0xBFD8A8)
    c.drawRect(skia.Rect(0, 580, W, H), paint(0xA9C98C))
    mosquee(c, W / 2, 590, 1.0)
    for k, (sky, kind) in enumerate(ASTRES):
        sc = pop(prog * 5.5, k * 1.0)
        if sc <= 0:
            continue
        ang = math.pi * (1 - k / 4)
        x, y = W / 2 + 470 * math.cos(ang), 470 - 330 * math.sin(ang)
        c.save(); c.translate(x, y); c.scale(sc, sc)
        c.drawCircle(0, 0, 56, paint(sky))
        if kind == 'nuit':
            a_, b_ = skia.Path(), skia.Path()
            a_.addCircle(0, 0, 30); b_.addCircle(14, -8, 26)
            c.drawPath(skia.Op(a_, b_, skia.PathOp.kDifference_PathOp), paint(0xF2C14E))
            c.drawCircle(-24, 30, 3, paint(0xFFFFFF)); c.drawCircle(26, 22, 3, paint(0xFFFFFF))
        else:
            col = {'aube': 0xFFE7A8, 'midi': 0xFFD23F, 'apres': 0xF7A440, 'coucher': 0xE2553A}[kind]
            if kind == 'coucher':
                c.save(); c.clipRect(skia.Rect(-60, -60, 60, 8)); c.drawCircle(0, 8, 30, paint(col)); c.restore()
                c.drawLine(-40, 8, 40, 8, paint(0xB06A3A, stroke=4))
            else:
                c.drawCircle(0, 0, 30, paint(col))
        c.restore()
        tag(c, str(k + 1), x, y + 92, 34, ORANGE, a=min(1.0, sc))


def a_toi(c, t, d, m):
    plate(c, t, 0)
    s = pop(t, 0.3)
    if s > 0:
        c.save(); c.translate(170, 110); c.scale(s, s)
        rrect(c, -110, -46, 110, 46, 24, 0xFFFFFF)
        tag(c, 'À toi !', 0, 16, 44, ORANGE)
        c.restore()


def compte_seul(c, t, d, m):
    """Silence de 2 s, puis cinq dattes, une par seconde : l'enfant compte."""
    n = 0 if t < 2.0 else min(5, int(t - 2.0) + 1)
    plate(c, t, n, last_a=clamp01((t - 2.0 - (n - 1)) / 0.6) if n else 1)
    s = pop(t, 0.0)
    c.save(); c.translate(170, 110); c.scale(s, s)
    rrect(c, -110, -46, 110, 46, 24, 0xFFFFFF)
    tag(c, 'À toi !', 0, 16, 44, ORANGE)
    c.restore()


def compte_fini(c, t, d, m):
    plate(c, t, 5)


def khamsa(c, t, d, m):
    plate(c, t, 5, words_small=True, counter=False, oy=-40)
    word(c, 'خَمْسَة', W / 2, 190, 120, ORANGE, int(255 * ease(t / 0.8)))
    theiere(c, t, 1150, 330, 0.5)
    label(c, 'Wahid, ithnan, thalatha, arba\'a, khamsa :', W / 2, 640, 40, INK, a=clamp01((t - 0.8) / 0.5))
    label(c, 'je compte en arabe !', W / 2, 695, 46, ORANGE, a=clamp01((t - 1.6) / 0.5))


def plan_1_5(film):
    return [
        ('01_cuisine', sit_dattes5, ['01'], 0.8, 0.6, dict(top=True)),
        ('02_assiette', plate_vide, ['02', '03'], 0.5, 0.4, dict(fade_out=0)),
        still('03_wahid', nombre(0, '04'), ['04'], 0.3, 1.2),
        still('04_ithnan', nombre(1, '05'), ['05'], 0.3, 1.2),
        still('05_thalatha', nombre(2, '06'), ['06'], 0.3, 1.2),
        still('06_arbaa', nombre(3, '07'), ['07'], 0.3, 1.2),
        still('07_khamsa', nombre(4, '08'), ['08'], 0.3, 1.0, fade_out=0.5),
        ('08_cinq', cinq, ['09', '10'], 0.4, 1.4, dict()),
        ('09_atoi', a_toi, ['11', '12'], 0.5, 0.0, dict(fade_out=0)),
        still('10_silence', compte_seul, [], 0.6, 7.0),
        still('11_combien', compte_fini, ['13'], 0.3, 1.2, fade_out=0.5),
        ('12_retenir', khamsa, ['14'], 0.6, 1.4, dict(no_caption=True)),
        ('13_question', Q(['Combien de doigts sur une main ?', 'Dis-le en arabe !']), ['15'], 0.5, 2.2,
         dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Je compte de 6 à 10 =======================
NB10 = ['وَاحِد', 'اِثْنَان', 'ثَلَاثَة', 'أَرْبَعَة', 'خَمْسَة', 'سِتَّة', 'سَبْعَة', 'ثَمَانِيَة', 'تِسْعَة', 'عَشَرَة']


def orange(c, x, y, s=1.0, leaf=False):
    c.drawCircle(x, y, 26 * s, paint(0xF28C28))
    c.drawCircle(x - 8 * s, y - 8 * s, 7 * s, paint(0xF7AE5E))
    if leaf:
        c.save(); c.translate(x + 6 * s, y - 26 * s); c.rotate(-30)
        c.drawOval(skia.Rect(0, -6 * s, 24 * s, 6 * s), paint(0x3FA36B))
        c.restore()


def stall(c, t):
    vgrad(c, 0x9FD0E6, 0xE7F5FA, 0, 470)
    hills(c, 470, 20, 0xBFD8A8)
    c.drawRect(skia.Rect(0, 470, W, H), paint(0xE8CB98))
    for k in range(10):      # l'auvent à rayures
        x0 = 140 + k * 100
        poly(c, [(x0, 110), (x0 + 100, 110), (x0 + 110, 190), (x0 + 10, 190)], 0xF28C28 if k % 2 == 0 else 0xFFFFFF)
    c.drawLine(150, 190, 150, 520, paint(0x8D6440, stroke=10)); c.drawLine(1130, 190, 1130, 520, paint(0x8D6440, stroke=10))
    rrect(c, 120, 430, 1160, 470, 6, 0xB5804D)
    rrect(c, 120, 470, 1160, 520, 6, 0x9C6B40)
    for k, cx in enumerate((330, 560, 790)):     # trois cagettes d'oranges
        rrect(c, cx - 95, 350, cx + 95, 432, 6, 0xC9955A)
        for j in range(6):
            orange(c, cx - 70 + (j % 3) * 70 + (j // 3) * 30, 350 - (j // 3) * 34, 0.9, leaf=(j == 4))
        c.drawLine(cx - 95, 392, cx + 95, 392, paint(0xA8763F, stroke=4))
    rrect(c, 925, 250, 1105, 340, 8, 0x2C2C34)            # l'ardoise
    rrect(c, 925, 250, 1105, 340, 8, 0x8D6440, stroke=6)
    label(c, 'oranges', 1015, 308, 36, 0xFFFFFF)


def basket(c, x, y, n, last_a=1.0, s=1.25):
    """Le panier en osier, n oranges dedans (la dernière tombe)."""
    c.save(); c.translate(x, y); c.scale(s, s)
    p = skia.Path(); p.addArc(skia.Rect(-120, -150, 120, 30), 180, 180)
    c.drawPath(p, paint(0xA8763F, stroke=10))
    for k in range(n):
        ox = -76 + (k % 5) * 38
        oy = -62 - (k // 5) * 32
        if k == n - 1 and last_a < 1:
            oy = lerp(-420, oy, ease(last_a))
        orange(c, ox, oy, 0.9)
    poly(c, [(-130, -40), (130, -40), (100, 60), (-100, 60)], 0xC9955A)
    for k in range(5):
        c.drawLine(-125 + k * 6, -20 + k * 18, 125 - k * 6, -20 + k * 18, paint(0xA8763F, stroke=4))
    c.restore()


def counter10(c, n):
    for k in range(10):
        x = 1200 - (k % 5) * 30
        y = 50 + (k // 5) * 30
        c.drawCircle(x, y, 11, paint(0xF28C28 if k < n else 0xF4D7B5))


def marche(c, t, d, m):
    stall(c, t)
    basket(c, 960, 590, 0, s=0.8)


def panier_bg(c, t):
    vgrad(c, 0xFFF1D6, 0xFFE2B5, 0, 520)
    c.drawRect(skia.Rect(0, 520, W, H), paint(0xB5804D))
    for k in range(4):
        c.drawLine(0, 560 + k * 40, W, 560 + k * 40, paint(0xA06E3E, stroke=3))
    rrect(c, 980, 300, 1220, 520, 8, 0xC9955A)          # la cagette d'où roulent les oranges
    for j in range(8):
        orange(c, 1010 + (j % 4) * 55, 300 - (j // 4) * 40, 0.9)


def deja5(c, t, d, m):
    panier_bg(c, t)
    basket(c, 560, 500, 5)
    a = ease(t / 0.8)
    word(c, 'خَمْسَة', 560, 220, 110, ORANGE, int(255 * a))
    tag(c, 'khamsa · 5', 560, 300, 40, ORANGE, a)


def nombre10(n, rid):
    def draw(c, t, d, m):
        panier_bg(c, t)
        basket(c, 560, 500, n, last_a=clamp01((t - m[rid][0]) / 0.8))
        counter10(c, n)
        word(c, NB10[n - 1], 560, 220, 120, ORANGE, int(255 * ap(t, m, rid)))
    return draw


def dix(c, t, d, m):
    vgrad(c, 0xFFE8B8, 0xFFF4DC, 0, 470)
    c.drawRect(skia.Rect(0, 470, W, H), paint(0xE8CB98))
    rrect(c, 200, 470, 1080, 520, 6, 0xB5804D)
    rrect(c, 200, 520, 1080, 570, 6, 0x9C6B40)
    for k in range(10):
        sc = pop(t, 0.2 + k * 0.12)
        if sc > 0:
            x = 860 - (k % 5) * 110
            y = 380 + (k // 5) * 78
            c.save(); c.translate(x, y); c.scale(sc, sc)
            orange(c, 0, 0, 1.2)
            c.restore()
    a = ease((t - 1.2) / 0.8)
    word(c, 'عَشَرَة', W / 2, 200, 120, ORANGE, int(255 * a))
    tag(c, '\'ashara · 10', W / 2, 290, 40, ORANGE, a)


def panier_compte(c, t, d, m):
    panier_bg(c, t)
    n = 0
    if '11' in m:
        t0, t1 = m['11']
        n = (1 if t > t0 + 0.2 else 0) + (1 if t > (t0 + t1) / 2 else 0)
    last = 0.0
    if n:
        start = m['11'][0] + 0.2 if n == 1 else (m['11'][0] + m['11'][1]) / 2
        last = clamp01((t - start) / 0.7)
    basket(c, 560, 500, n, last_a=last if n else 1)
    counter10(c, n)


def silence10(c, t, d, m):
    """2 s de silence, puis les oranges 3 à 10 tombent, une par seconde."""
    k = 0 if t < 2.0 else min(8, int(t - 2.0) + 1)
    n = 2 + k
    panier_bg(c, t)
    basket(c, 560, 500, n, last_a=clamp01((t - 2.0 - (k - 1)) / 0.7) if k else 1)
    counter10(c, n)


def ashara(c, t, d, m):
    panier_bg(c, t)
    basket(c, 560, 500, 10)
    counter10(c, 10)
    word(c, 'عَشَرَة', 560, 220, 120, ORANGE, int(255 * ease(t / 0.6)))


def retenir10(c, t, d, m):
    vgrad(c, PECHE, 0xFFF8F1)
    for k in range(10):
        sc = pop(t, 0.2 + k * 0.08)
        if sc > 0:
            c.save(); c.translate(1000 - k * 80, 250); c.scale(sc, sc)
            orange(c, 0, 0, 1.0)
            c.restore()
    a = ease((t - 1.2) / 0.6)
    word(c, 'وَاحِد', 1000, 340, 46, ORANGE, int(255 * a))
    word(c, 'عَشَرَة', 280, 340, 46, ORANGE, int(255 * a))
    lines = ['De wahid à \'ashara,', 'je compte jusqu\'à dix en arabe !']
    for i, ln in enumerate(lines):
        b = clamp01((t - 1.8 - i * 0.4) / 0.5)
        label(c, ln, W / 2, 470 + i * 76, 56, ORANGE, a=b)


def plan_6_10(film):
    return [
        ('01_marche', marche, ['01'], 0.8, 0.6, dict(top=True)),
        ('02_khamsa', deja5, ['02', '03'], 0.5, 0.4, dict(fade_out=0)),
        still('03_sitta', nombre10(6, '04'), ['04'], 0.3, 1.2),
        still('04_saba', nombre10(7, '05'), ['05'], 0.3, 1.2),
        still('05_thamaniya', nombre10(8, '06'), ['06'], 0.3, 1.2),
        still('06_tisa', nombre10(9, '07'), ['07'], 0.3, 1.2),
        still('07_ashara', nombre10(10, '08'), ['08'], 0.3, 1.0, fade_out=0.5),
        ('08_dix', dix, ['09'], 0.8, 1.2, dict()),
        ('09_panier', panier_compte, ['10', '11', '12'], 0.5, 0.0, dict(fade_out=0)),
        still('10_silence', silence10, [], 0.6, 10.2),
        still('11_jusqua', ashara, ['13'], 0.3, 1.0, fade_out=0.5),
        ('12_retenir', retenir10, ['14'], 0.6, 1.8, dict(no_caption=True)),
        ('13_question', Q(['Comment dit-on', '« dix » en arabe ?']), ['15'], 0.5, 2.2,
         dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Les lettres se donnent la main =======================
DOTLESS_B = 'ٮ'   # ٮ : ب sans son point, pour poser le point nous-mêmes


def table(c, t):
    vgrad(c, 0xE3C79A, 0xD9B987)
    for k in range(8):
        c.drawLine(0, 60 + k * 90, W, 70 + k * 90, paint(0xD2AF7A, stroke=3))
    rrect(c, 300, 110, 980, 600, 6, 0xEDE6DA)
    rrect(c, 292, 100, 972, 590, 6, 0xFFFFFF)
    c.save(); c.translate(1040, 470); c.rotate(-70)      # le crayon jaune
    rrect(c, -10, -140, 10, 100, 4, 0xF2C14E)
    poly(c, [(-10, 100), (10, 100), (0, 130)], 0xE9D6B8)
    c.drawCircle(0, 126, 3, paint(INK))
    c.restore()
    cles(c, 1130, 120, 0.9)


def feuille(c, t, d, m):
    table(c, t)
    w = shape('جَبَل', 230)[1]
    r = clamp01((t - 0.8) / 3.0)
    c.save()
    c.clipRect(skia.Rect(lerp(W / 2 + w / 2 + 20, W / 2 - w / 2 - 20, r), 100, W / 2 + w / 2 + 40, 590))
    word(c, 'جَبَل', W / 2, 420, 230, INK)
    c.restore()
    q = pop(t, d * 0.55)
    if q > 0:
        c.save(); c.translate(150, 230); c.scale(q, q)
        rrect(c, -100, -80, 100, 80, 30, 0xFFFFFF)
        rrect(c, -100, -80, 100, 80, 30, ORANGE, stroke=4)
        word(c, 'ب', -25, 30, 110, ORANGE)
        tag(c, '?', 50, 24, 60, ORANGE)
        c.restore()


def mains(c, t, d, m):
    """ج ب ل séparées glissent l'une vers l'autre et deviennent جَبَل (ب au milieu, ـبـ)."""
    vgrad(c, PECHE, 0xFFF8F1)
    j = ease((t - 0.6) / 1.6) if '02' in m else 1.0
    y = 400
    if j < 1:
        for k, (ch, off) in enumerate((('ج', 300), ('ب', 0), ('ل', -300))):
            word(c, ch, W / 2 + off * (1 - j) + (1 - k) * 110 * j, y, 200, INK, int(255 * (1 - j)))
    if j > 0:
        gl, w = shape('جَبَل', 230)
        x0 = W / 2 - w / 2
        if j > 0.9 and '03' in m:     # les traits de liaison s'allument
            b1 = cluster_box('جَبَل', 230, 2)
            b0 = cluster_box('جَبَل', 230, 0)
            a = int(200 * ap(t, m, '03'))
            for bx in (b1[1] if b1 else 0, b1[0] if b1 else 0):
                c.drawCircle(x0 + bx, y - 18, 22, paint(JAUNE, a))
        word(c, 'جَبَل', W / 2, y, 230, INK, int(255 * j))


def ba_seul(c, t, d, m):
    vgrad(c, PECHE, 0xFFF8F1)
    size = 380
    w = shape('ب', size)[1]
    word(c, 'ب', W / 2, 420, size, ORANGE)
    bx = cluster_box('ب', size, 0)
    a = ease((t - 0.8) / 0.6)
    if bx and a > 0:     # le point, entouré de jaune
        cx = W / 2 - w / 2 + (bx[0] + bx[1]) / 2
        c.drawCircle(cx, 420 + bx[3] - 28, 46 * (0.9 + 0.1 * math.sin(t * 3)), paint(JAUNE, int(255 * a), stroke=8))


FORMES = [('début', 'بـ', '05', 'ـر'), ('milieu', 'ـبـ', '06', None), ('fin', 'ـب', '07', None)]


def trois_formes(c, t, d, m):
    vgrad(c, PECHE, 0xFFF8F1)
    xs = [1000, 640, 280]     # de droite à gauche
    line_a = ap(t, m, '08')
    for k, (nom, f, rid, _) in enumerate(FORMES):
        sc = pop(t, m[rid][0]) if rid in m else 1.0
        x = xs[k]
        rrect(c, x - 160, 150, x + 160, 520, 30, 0xFFFFFF)
        if sc <= 0:
            continue
        c.save(); c.translate(x, 380); c.scale(sc, sc)
        word(c, f, 0, 0, 200, ORANGE)
        c.restore()
        tag(c, nom, x, 580, 42, ORANGE)
    if line_a > 0:
        dashed(c, 120, 470, lerp(120, 1160, line_a), 470, JAUNE, 255, 7)
        if '08' in m and t > m['08'][0] + 0.8:
            puls = 0.5 + 0.5 * math.sin((t - m['08'][0]) * 4)
            for x in xs:
                c.drawCircle(x, 440, 34, paint(JAUNE, int(120 * puls), stroke=6))


SIX = ['ا', 'د', 'ذ', 'ر', 'ز', 'و']


def six_lettres(c, t, d, m):
    vgrad(c, PECHE, 0xFFF8F1)
    t0, t1 = m.get('10', (0, d))
    for k, ch in enumerate(SIX):
        sc = pop(t, t0 + (t1 - t0) * (0.55 + k * 0.07))
        x = 1090 - k * 180
        if sc <= 0:
            continue
        c.save(); c.translate(x, 380); c.scale(sc, sc)
        rrect(c, -70, -150, 70, 110, 22, 0xFFF3E0)
        word(c, ch, 0, 30, 150, 0x4A4A4A)
        c.restore()
        dashed(c, x - 88, 230, x - 88, 500, JAUNE, int(255 * min(1, sc)), 5, 14)


def bab(c, t, d, m):
    """بَاب : l'alif lâche la main, le dernier ب reste seul."""
    vgrad(c, PECHE, 0xFFF8F1)
    c.save(); c.translate(160, 470); c.scale(1.6, 1.6)
    door(c, t)
    c.restore()
    size = 260
    gap = 70 * ease(ap(t, m, '11', 0.8))
    w = shape('بَاب', size)[1]
    x0 = W / 2 + 60 - w / 2
    glyphs(c, 'بَاب', x0, 450, size, lambda cl: ORANGE if cl == 3 else (GRIS if cl == 2 else INK),
           shift=lambda cl: -gap if cl == 3 else 0)
    if gap > 1:
        al = cluster_box('بَاب', size, 2)
        if al:
            xg = x0 + al[0] - gap / 2 - 8
            dashed(c, xg, 250, xg, 520, JAUNE, 255, 6, 16)
        last = cluster_box('بَاب', size, 3)
        if last and '12' in m:
            a = ap(t, m, '12')
            cx = x0 + (last[0] + last[1]) / 2 - gap
            c.drawCircle(cx, 400, 120, paint(0xFFE9B8, int(120 * a)))
            glyphs(c, 'بَاب', x0, 450, size, lambda cl: ORANGE if cl == 3 else None, shift=lambda cl: -gap)
    if t < 2.2:
        tag(c, 'la porte', 160, 640, 40, ORANGE, a=ease(t / 0.8))


def retenir_mains(c, t, d, m):
    refrain(c, t, 'Les lettres se donnent la main, et les points ne bougent pas !', color=ORANGE,
            bg=(PECHE, 0xFFF8F1))
    word(c, 'جَبَل', W / 2, 600, 110, ORANGE, int(255 * clamp01((t - 2.2) / 0.6)))


def plan_mains(film):
    return [
        ('01_feuille', feuille, ['01'], 0.8, 0.6, dict(top=True)),
        ('02_mains', mains, ['02', '03'], 0.6, 0.6, dict(top=True)),
        ('03_ba', ba_seul, ['04'], 0.5, 0.8, dict(top=True)),
        ('04_formes', trois_formes, ['05', '06', '07', '08', '09'], 0.5, 0.8, dict(top=True)),
        ('05_six', six_lettres, ['10'], 0.5, 1.2, dict(top=True)),
        ('06_bab', bab, ['11', '12', '13'], 2.4, 1.4, dict(top=True)),
        ('07_retenir', retenir_mains, ['14'], 0.6, 1.8, dict(no_caption=True)),
        ('08_question', Q(['Dans بَاب, quelle lettre', 'lâche la main ?']), ['15'], 0.5, 2.2,
         dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Les voyelles longues =======================

def salon_soir(c, t, ribbons=0.0, letters=0.0):
    living_room(c, t, light=0.0)
    c.drawRect(skia.Rect(0, 0, W, H), paint(0x1E2A4E, 70))
    fauteuil_papi(c, t, x=860, y=640)
    rrect(c, 470, 520, 650, 540, 6, 0x8D6440)       # petite table
    c.drawRect(skia.Rect(545, 540, 575, 640), paint(0x8D6440))
    coran_rahl(c, 560, 520, 0.9, glow_a=0.6)
    if ribbons > 0:
        for k, (w_, dy) in enumerate(((80, 0), (220, 60))):
            y = 320 + dy + 6 * math.sin(t * 1.5 + k)
            rrect(c, 560 - w_ / 2, y - 12, 560 + w_ / 2, y + 12, 12, 0xE9D6B8, a=int(255 * ribbons))
    if letters > 0:
        for k, ch in enumerate(('ا', 'و', 'ي')):
            a = clamp01(letters * 3 - k)
            if a > 0:
                word(c, ch, 660 - k * 100, 330, 80, 0xD9B44A, int(255 * a))


def sit_papi(c, t, d, m):
    salon_soir(c, t, ribbons=clamp01((t - 2.0) / 1.0))


def courtes(c, t, d, m):
    vgrad(c, PECHE, 0xFFF8F1)
    t0, t1 = m.get('02', (0, 1))
    for k, s in enumerate(('بَ', 'بِ', 'بُ')):
        x = 920 - k * 280
        mid = t0 + (t1 - t0) * (0.55 + k * 0.13)
        z = 1 + 0.12 * math.exp(-((t - mid) / 0.25) ** 2)
        c.save(); c.translate(x, 380); c.scale(z, z)
        word(c, s, 0, 0, 200, ORANGE)
        c.restore()
        q = 4 * math.sin(t * 30) * ap(t, m, '03') * (1 - ap(t, m, '03', 1.2))
        rrect(c, x - 30 + q, 500, x + 30 + q, 516, 8, VERT)


def bar(c, x, y, n, color=VERT, a=255):
    """Une barre de durée : 1 temps (court) ou 2 temps (long), de droite à gauche."""
    rrect(c, x - 30 * n, y, x + 30 * n, y + 16, 8, color, a=a)


def allonge(base, longue, cl, rid1, rid2, picture, mot, mot_cl):
    """base (بَ) + la lettre qui arrive (cl = son groupe) → longue (بَا) ; puis l'objet et le mot."""
    def draw(c, t, d, m):
        vgrad(c, PECHE, 0xFFF8F1)
        a = ease(ap(t, m, rid1, 0.6) * 1.0)
        b = ap(t, m, rid2)
        x = 860 if b > 0 else W / 2
        x = lerp(W / 2, 860, ease(b))
        size = 200
        if a <= 0:
            word(c, base, x, 380, size, ORANGE)
            bar(c, x, 530, 1)
        else:
            w = shape(longue, size)[1]
            glyphs(c, longue, x - w / 2, 380, size, lambda k: VERT if k == cl else ORANGE,
                   shift=lambda k: -260 * (1 - a) if k == cl else 0)
            s = 1 + 0.15 * math.sin(math.pi * clamp01((t - m[rid1][0] - 1.0) / 1.2))
            bar(c, x, 530, 1 + clamp01((a - 0.5) * 2) * s)
        if b > 0:
            c.save(); c.translate(330, 330); c.scale(b, b)
            picture(c, t)
            c.restore()
            word(c, mot, 330, 560, 120, INK, int(255 * b), colors={mot_cl: VERT})
    return draw


def porte(c, t):
    c.scale(1.5, 1.5)
    door(c, t)


def elephant_pic(c, t):
    elephant(c, t, 1.4, 0x9AA3AD)


def lanterne_pic(c, t):
    lantern(c, 0, 0, 1.6, 0.5 + 0.5 * clamp01(t / 2))


def ba_baa(c, t, d, m):
    vgrad(c, PECHE, 0xFFF8F1)
    rows = (('بَ', 1, 360), ('بَا', 2, 600))
    t0, t1 = m.get('10', (0, 1))
    mid = t0 + (t1 - t0) * 0.55
    for k, (s, n, y) in enumerate(rows):
        a = ease(t / 0.6)
        if k == 0:
            word(c, s, 860, y, 150, ORANGE, int(255 * a))
        else:
            word(c, s, 860, y, 150, ORANGE, int(255 * a), colors={2: VERT})
        bar(c, 560, y - 40, n, VERT, int(255 * a))
        # le petit rond parcourt la barre pendant le son (vite en haut, deux fois plus long en bas)
        start, dur = (t0 + 0.9, 0.45) if k == 0 else (mid + 0.5, 0.9)
        p = clamp01((t - start) / dur)
        if 0 < p < 1:
            c.drawCircle(560 + 30 * n - 60 * n * p, y - 32, 14, paint(ORANGE))


def salon_lettres(c, t, d, m):
    salon_soir(c, t, letters=clamp01((t - 0.8) / 2.5))


def retenir_long(c, t, d, m):
    refrain(c, t, 'Alif, waw, ya : ils allongent la voix !', color=ORANGE, bg=(PECHE, 0xFFF8F1))
    for k, ch in enumerate(('ا', 'و', 'ي')):
        sc = pop(t, 2.3 + k * 0.3)
        if sc > 0:
            x = 840 - k * 200
            c.save(); c.translate(x, 600); c.scale(sc, sc)
            rrect(c, -60, -80, 60, 50, 18, VERT)
            word(c, ch, 0, 20, 90, 0xFFFFFF)
            c.restore()


def plan_longues(film):
    return [
        ('01_salon', sit_papi, ['01'], 0.8, 0.6, dict(top=True)),
        ('02_courtes', courtes, ['02', '03'], 0.5, 0.6, dict(top=True)),
        ('03_baa', allonge('بَ', 'بَا', 2, '04', '05', porte, 'بَاب', 2), ['04', '05'], 0.5, 1.0, dict(top=True)),
        ('04_bii', allonge('بِ', 'بِي', 2, '06', '07', elephant_pic, 'فِيل', 2), ['06', '07'], 0.5, 1.0, dict(top=True)),
        ('05_bouu', allonge('بُ', 'بُو', 2, '08', '09', lanterne_pic, 'نُور', 2), ['08', '09'], 0.5, 1.0,
         dict(top=True)),
        ('06_ba_baa', ba_baa, ['10', '11'], 2.4, 1.2, dict(top=True)),
        ('07_coran', salon_lettres, ['12'], 0.6, 1.0, dict(top=True)),
        ('08_retenir', retenir_long, ['13'], 0.6, 1.8, dict(no_caption=True)),
        ('09_question', Q(['Dans نُور, quelle lettre', 'allonge le son « ou » ?']), ['14'], 0.5, 2.2,
         dict(no_caption=True, fade_out=0.8)),
    ]


PLANS = {'arabe-nombres-1-5': plan_1_5, 'arabe-nombres-6-10': plan_6_10,
         'arabe-lettres-se-lient': plan_mains, 'arabe-voyelles-longues': plan_longues}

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
        film.render(f'/tmp/vid/out_{video}', f'/tmp/vid/{video}.mp4')
