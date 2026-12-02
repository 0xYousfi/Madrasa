"""La naissance du Prophète ﷺ — d'après docs/storyboards/sira-naissance.md.
Aucune personne de l'histoire n'est montrée (ni mère, ni bébé, ni armée) : la ville, la Kaaba, la lumière.
Aucune date (seulement « un lundi »), aucune fête."""
import math
import sys

import skia

from decors import NOUR, adult, appear, living_room, mecca, question_card, refrain
from film import Film
from kit import (F, W, H, birds, blink_at, clamp01, clouds, draw_arabic, draw_text, ease, hills, kid, lerp, mix,
                 motes, paint, palm, pop, vgrad, TF_TITLE)

SIRA, SIRA_BG = 0x1F4E8C, 0xE1EEFF


def album(c, t, d, m):
    """Nour et maman regardent des photos de Nour bébé."""
    living_room(c, t, light=0.2)
    adult(c, 330, 470, 1.0, 0xC98F66, 0x2A1E16, 0x2F7D5B, scarf=0x1F4E8C, look=0.6, blink=blink_at(t, 0.8),
          mood='happy', bob=math.sin(t * 1.6))
    kid(c, 520, 470, 0.95, sitting=True, look=-0.2, blink=blink_at(t, 0.2), mood='happy', bob=math.sin(t * 2), **NOUR)
    # l'album ouvert, avec deux photos (un bébé emmailloté vu de loin : Nour)
    c.save(); c.translate(760, 330)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-10, 0, 380, 220), 10, 10), paint(0x8D4F3A))
    for k in range(2):
        x = 10 + k * 185
        c.drawRect(skia.Rect(x, 12, x + 165, 208), paint(0xFFFDF5))
        c.drawRect(skia.Rect(x + 12, 24, x + 153, 160), paint((0xFDE2E4, 0xE1EEFF)[k]))
        c.drawOval(skia.Rect(x + 45, 70, x + 125, 130), paint(0xFFFFFF))
        c.drawCircle(x + 70, 92, 16, paint(0xE7B48C))
    c.restore()
    q = appear(t, m, '02', 1.0)
    if q > 0:   # « le Prophète ﷺ, tu sais où il est né ? » : une petite carte qui s'éclaire
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(940, 170, 1200, 300), 14, 14), paint(0xFFFFFF, int(240 * q)))
        draw_arabic(c, 'مكة', 1070, 255, 58, SIRA, int(255 * q), path=F + 'amiri.ttf')
        c.drawCircle(1170, 200, 8, paint(0xE8705F, int(255 * q)))


def valley(c, t, d, m):
    """La Mecque entre les montagnes, puis on s'approche de la Kaaba."""
    z = appear(t, m, '04')
    c.save()
    c.translate(615, 420)
    c.scale(1 + 0.6 * z, 1 + 0.6 * z)
    c.translate(-615, -420)
    mecca(c, t, pan=0)
    c.restore()


def calm_hills(c, t, d, m):
    """« Allah avait protégé la Kaaba » : des collines paisibles, une route vide ; aucune armée n'est montrée."""
    vgrad(c, 0xA9D4EA, 0xFBEBD0, 0, 430)
    clouds(c, t, [(200, 100, 0.7, 10), (900, 70, 0.5, 7)])
    birds(c, t, n=5, y=130, speed=35, seed=4)
    hills(c, 380, 140, 0xE9C391, phase=0.6, n=2)
    hills(c, 450, 100, 0xDDB079, phase=2.0, n=3)
    c.drawRect(skia.Rect(0, 470, W, H), paint(0xEFD7AE))
    p = skia.Path()
    p.moveTo(560, 470)
    p.cubicTo(700, 560, 400, 620, 640, H + 10)
    c.drawPath(p, paint(0xE2C595, stroke=60))
    kx = 940
    c.drawRect(skia.Rect(kx, 400, kx + 70, 460), paint(0x232323))
    c.drawRect(skia.Rect(kx, 412, kx + 70, 418), paint(0xC9A24A))
    g = skia.Paint(AntiAlias=True)   # une lumière tranquille autour de la Kaaba
    g.setShader(skia.GradientShader.MakeRadial(skia.Point(kx + 35, 430), 160, [skia.Color(255, 244, 210, 140), skia.Color(255, 244, 210, 0)]))
    c.drawCircle(kx + 35, 430, 160, g)
    for k, x in enumerate((180, 1160)):
        palm(c, x, 560 + 30 * k, 200, t, seed=k + 2)


def dawn(c, t, d, m):
    """« Un lundi, un bébé est né » : le jour se lève sur La Mecque ; son nom apparaît dans le ciel."""
    mecca(c, t, pan=60, dawn=1.0)
    n = appear(t, m, '09', 0.8)
    if n > 0:
        sc = pop(t, m['09'][0] + 0.8)
        c.save(); c.translate(W / 2, 170); c.scale(sc, sc)
        g = skia.Paint(AntiAlias=True)
        g.setShader(skia.GradientShader.MakeRadial(skia.Point(0, -20), 200, [skia.Color(255, 255, 255, int(150 * n)), skia.Color(255, 255, 255, 0)]))
        c.drawCircle(0, -20, 200, g)
        draw_arabic(c, 'محمد', 0, 30, 120, SIRA, int(255 * n), path=F + 'amiri.ttf')
        c.restore()
    s = appear(t, m, '10')
    if s > 0:
        for i in range(14):
            r = math.radians(i * 26 + t * 30)
            c.drawCircle(W / 2 + math.cos(r) * 170, 150 + math.sin(r) * 70, 4, paint(0xF5A524, int(220 * s)))


def calendar(c, t, d, m):
    """« Il jeûnait le lundi » : une page de calendrier, lundi entouré."""
    vgrad(c, SIRA_BG, 0xF6FAFF)
    c.save(); c.translate(W / 2, 330)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-300, -220, 300, 220), 18, 18), paint(0xFFFFFF))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-300, -220, 300, -130), 18, 18), paint(0xE8705F))
    c.drawRect(skia.Rect(-300, -150, 300, -130), paint(0xE8705F))
    for x in (-180, 180):
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(x - 12, -250, x + 12, -190), 10, 10), paint(0x8D8D8D))
    tw = len('LUNDI')
    draw_text(c, 'LUNDI', -88, -160, 52, 0xFFFFFF, tf=TF_TITLE)
    draw_arabic(c, 'يوم الاثنين', 0, 30, 84, SIRA, path=F + 'amiri.ttf')
    k = ease((t - m['11'][0] - 0.6) / 1.2)
    p = skia.Path()
    p.addArc(skia.Rect(-230, -70, 230, 90), -90, 360 * k)
    c.drawPath(p, paint(0xF5A524, stroke=8))
    c.restore()


def figure_question(c, t):
    kid(c, 640, 680, 1.05, look=-0.2, blink=blink_at(t, 0.4), bob=math.sin(t * 2), **NOUR)


film = Film('sira-naissance')
PLAN = [
    ('01_album', album, ['01', '02'], 0.8, 0.8, dict(top=True)),
    ('02_vallee', valley, ['03', '04'], 0.6, 0.8, dict(fade_in=1.0, fade_out=0)),
    ('03_collines', calm_hills, ['05', '06'], 0.8, 1.0, dict(fade_in=0)),
    ('04_aube', dawn, ['07', '08', '09', '10'], 0.8, 1.4, {}),
    ('05_lundi', calendar, ['11', '12'], 0.6, 1.4, dict(iris=True)),
    ('06_retenir', lambda c, t, d, m: refrain(c, t, 'Un lundi, à La Mecque : Muhammad ﷺ !', color=SIRA, bg=(SIRA_BG, 0xF6FAFF), size=52),
     ['13'], 0.6, 1.8, dict(no_caption=True)),
    ('07_question', lambda c, t, d, m: question_card(c, t, ['Quel jour de la semaine', 'est né le Prophète ﷺ ?'], figure_question),
     ['14'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
]

if __name__ == '__main__':
    scenes = film.build(PLAN)
    if sys.argv[1] == 'frames':
        from kit import save_png
        for s in scenes:
            save_png(s, s.duration * 0.8, f'/tmp/vid/frames/{film.video}_{s.name}.png')
    else:
        film.render(f'/tmp/vid/out_{film.video}', f'/tmp/vid/{film.video}.mp4',
                    ambiance=[(sum(x.duration for x in film.scenes[:1]), sum(x.duration for x in film.scenes[:4]))])
