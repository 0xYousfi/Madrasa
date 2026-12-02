"""Al-Fatiha — d'après docs/storyboards/coran-al-fatiha.md.
Versets récités par al-Hudhaify (assets/audio/quran) ; texte uthmani de assets/quran/1.json.
La réponse d'Allah (hadith qudsi) n'est pas écrite à l'écran : seulement une lumière douce, et le texte dit."""
import json
import math
import sys

import skia

from decors import ADAM, adult, appear, living_room, question_card, refrain
from film import DEPOT, Film
from kit import (W, H, blink_at, clamp01, draw_arabic, draw_text, ease, kid, lerp, measure, motes, paint, pop,
                 vgrad, TF_TITLE)

V = json.load(open(f'{DEPOT}/assets/quran/1.json'))['verses']
VIOLET, LAV = 0x5B3A9E, 0xEFE6FF


def prayer(c, t, d, m):
    """Adam regarde papa prier, de dos, sur son tapis."""
    living_room(c, t, light=0.6)
    adult(c, 800, 590, 1.15, 0xE7B48C, 0x3B2A20, 0xF4F1E8, pants=0xF4F1E8, back=True, bob=math.sin(t * 1.5) * 0.8)
    kid(c, 250, 470, 1.0, sitting=True, look=0.9, blink=blink_at(t, 0.4), bob=math.sin(t * 2), **ADAM)
    q = pop(t, m['01'][1] - 1.6)
    if q > 0:
        c.save(); c.translate(330, 300); c.scale(q, q)
        c.drawCircle(0, 0, 40, paint(0xFFFFFF))
        draw_text(c, '?', -13, 20, 56, 0x8A4B00, tf=TF_TITLE)
        c.restore()


def mushaf_page(c, t, d, m):
    """La première page du Coran ; les sept versets s'allument un à un sur « sept versets »."""
    vgrad(c, LAV, 0xF8F4FF)
    c.save(); c.translate(W / 2, 330)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-330, -270, 330, 250), 12, 12), paint(0xFFFDF5))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-312, -252, 312, 232), 10, 10), paint(0xC9A24A, stroke=5))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-200, -240, 200, -196), 20, 20), paint(VIOLET))
    draw_arabic(c, 'سُورَةُ الْفَاتِحَةِ', 0, -206, 28, 0xFFFFFF)
    lit = 7 if '04' not in m else int(clamp01((t - m['04'][0]) / max(m['04'][1] - m['04'][0] - 0.5, 1)) * 7.99)
    if t < m.get('04', (99,))[0]:
        lit = 0
    for k, v in enumerate(V):
        y = -150 + k * 54
        on = k < lit
        if on:
            c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-300, y - 36, 300, y + 14), 10, 10), paint(0xF5E7B8))
        draw_arabic(c, v, 0, y, 24 if len(v) < 60 else 18, 0x1D2B24)
        c.drawCircle(-280, y - 10, 13, paint(VIOLET if on else 0xD9CDB0, stroke=3))
        if on:
            draw_text(c, str(k + 1), -285, y - 3, 18, VIOLET, tf=TF_TITLE)
    c.restore()


def secret(c, t, d, m):
    """« Voici un secret » : la lumière du soir entre par la fenêtre."""
    living_room(c, t, light=ease(t / d))
    adult(c, 800, 590, 1.15, 0xE7B48C, 0x3B2A20, 0xF4F1E8, pants=0xF4F1E8, back=True, bob=math.sin(t * 1.5) * 0.8)
    motes(c, t, (300, 150, 1100, 600), n=30, color=0xFFF2C6, seed=0.9)


def dialogue(verse_index, recite_id, answer_id):
    """En bas, le verset récité s'écrit ; en haut, une lumière douce descend (la réponse)."""
    def draw(c, t, d, m):
        vgrad(c, 0xF3EEFF, 0xFFF8EC)
        c.drawRect(skia.Rect(0, 360, W, H), paint(0xFFF6E2))
        c.drawLine(80, 360, W - 80, 360, paint(0xE2D6F0, stroke=2))
        # le verset (pendant la récitation)
        a = appear(t, m, recite_id, 0.6)
        if a > 0:
            v = V[verse_index]
            w = draw_arabic(c, v, W / 2, 480, 64, VIOLET, int(255 * a))
            k = clamp01((t - m[recite_id][0] - 0.8) / max(m[recite_id][1] - m[recite_id][0] - 1.2, 1))
            c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(W / 2 + w / 2 - w * k, 505, W / 2 + w / 2, 512), 3, 3),
                        paint(0xF5A524, int(255 * a)))   # le soulignement suit la récitation (de droite à gauche)
        # la réponse : une lumière qui descend, sans texte
        r = appear(t, m, answer_id)
        if r > 0:
            g = skia.Paint(AntiAlias=True)
            g.setShader(skia.GradientShader.MakeLinear([skia.Point(0, 0), skia.Point(0, 340)],
                                                       [skia.Color(255, 236, 170, int(200 * r)), skia.Color(255, 236, 170, 0)]))
            c.drawRect(skia.Rect(0, 0, W, 340), g)
            for i in range(26):
                y = ((t * 50 + i * 37) % 320)
                c.drawCircle(80 + (i * 97) % 1120, y, 3, paint(0xF5A524, int(180 * r * (1 - y / 320))))
    return draw


def conversation(c, t, d, m):
    vgrad(c, 0xF3EEFF, 0xFFF8EC)
    draw_arabic(c, V[1], W / 2, 250, 44, VIOLET)
    draw_arabic(c, V[5], W / 2, 400, 44, VIOLET)
    for k in range(2):
        ph = (t * 0.5 + k * 0.5) % 1
        p = skia.Path()
        p.addArc(skia.Rect(260, 160 + 200 * k, 1020, 300 + 200 * k), 190 if k == 0 else 10, 160)
        c.drawPath(p, paint(0xF5A524, int(200 * (0.4 + 0.6 * math.sin(ph * math.pi))), stroke=4))


def figure_question(c, t):
    kid(c, 640, 680, 1.05, look=0.2, blink=blink_at(t, 0.4), bob=math.sin(t * 2), **ADAM)


film = Film('coran-al-fatiha')
PLAN = [
    ('01_priere', prayer, ['01'], 0.8, 0.8, dict(top=True)),
    ('02_page', mushaf_page, ['02', '03', '04'], 0.6, 1.2, dict(iris=True)),
    ('03_secret', secret, ['05'], 0.6, 1.4, {}),
    ('04_verset2', dialogue(1, '06', '08'), ['06', '07', '08'], 0.6, 1.4, dict(iris=True, top=True)),
    ('05_verset6', dialogue(5, '09', '10'), ['09', '10'], 0.6, 1.4, dict(top=True)),
    ('06_conversation', conversation, ['11'], 0.6, 1.2, {}),
    ('07_retenir', lambda c, t, d, m: refrain(c, t, 'Avec al-Fatiha, je parle à Allah.', color=VIOLET,
                                              bg=(LAV, 0xF8F4FF)), ['12'], 0.6, 1.8, dict(no_caption=True)),
    ('08_question', lambda c, t, d, m: question_card(c, t, ['Quand on récite al-Fatiha dans la prière,', 'que fait Allah ?'], figure_question),
     ['13'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
]

if __name__ == '__main__':
    scenes = film.build(PLAN)
    if sys.argv[1] == 'frames':
        from kit import save_png
        for s in scenes:
            save_png(s, s.duration * 0.8, f'/tmp/vid/frames/{film.video}_{s.name}.png')
    else:
        film.render(f'/tmp/vid/out_{film.video}', f'/tmp/vid/{film.video}.mp4')
