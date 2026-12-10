"""Refaire une vidéo existante « en famille » (docs/histoire/famille.md) : mêmes plans,
mêmes décors, mais plus aucun personnage dessiné. L'enfant (« tu ») et sa famille restent
hors champ : on voit ce que l'enfant voit, et on entend la nouvelle voix.

Usage : python3 v_famille_auto.py <module> <id> frames|render
  <module> : le script d'origine (v_pratique_bismillah, v_lettres, v_graine_fin…)
Les vidéos qui demandent des plans nouveaux (le pilote) sont dans v_famille.py."""
import importlib
import os
import sys

import kit
import decors


def _personne(*a, **k):
    return None


# Les questions dont le texte a changé avec la famille (le reste de la carte ne bouge pas).
NEW_Q = {
    'pratique-bismillah': ['Tu vas manger ton goûter.', "Que dis-tu d'abord ?"],
    'bon-caractere-salam': ["Papa te dit : « As-salamu 'alaykum ! »", 'Que peux-tu répondre ?'],
    'pratique-proprete': ['Tes mains sont pleines de terre,', 'et le goûter est prêt.', 'Que fais-tu ?'],
    'bon-caractere-merci': ['Mamie a fait un gâteau pour toi.', 'Que peux-tu dire ?'],
    'bon-caractere-partager': ['Tu as quatre biscuits,', "et ton copain n'a rien.", 'Que peux-tu faire ?'],
    'croire-allah-entend-voit': ['Tu parles à Allah tout bas.', "Est-ce qu'Allah t'entend ?"],
    'coran-al-falaq': ['Tu as peur du noir.', 'Que peux-tu faire ?'],
    'bon-caractere-respecter-parents': ['Tu as envie de dire « Pfff ! » à Maman.', 'Que faut-il faire ?'],
    'bon-caractere-garder-secret': ['Les copains veulent connaître', 'la surprise de ta copine.', 'Que fais-tu ?'],
    'bon-caractere-etre-juste': ['Tu as six bonbons et deux cousines.', 'Que fais-tu pour être juste ?'],
    'sira-05-pierre-noire': ['Comment peux-tu', 'régler la dispute ?'],
    'bon-caractere-ne-pas-se-moquer': ["Des enfants rient des lunettes", "d'un camarade. Que fais-tu ?"],
}
VIDEO = None
_question_card = decors.question_card


def question_card(c, t, lines, figure=None):
    return _question_card(c, t, NEW_Q.get(VIDEO, lines), figure)


def sans_personnages():
    """Plus d'enfant ni d'adulte dessiné, dans tous les scripts déjà chargés."""
    for name, mod in list(sys.modules.items()):
        if mod is None:
            continue
        if name in ('kit', 'decors', 'orphelin') or name.startswith('v_'):
            for f in ('kid', 'adult'):
                if hasattr(mod, f):
                    setattr(mod, f, _personne)
            if name != 'decors' and getattr(mod, 'question_card', None) is _question_card:
                mod.question_card = question_card


def plan_of(module, video):
    mod = importlib.import_module(module)
    sans_personnages()
    if hasattr(mod, 'plan'):
        return mod.plan(video)
    if hasattr(mod, 'PLANS'):
        from film import Film
        film = Film(video)
        return film, mod.PLANS[video](film)
    return mod.film, mod.PLAN


if __name__ == '__main__' and len(sys.argv) > 3:
    module, video, what = sys.argv[1:4]
    VIDEO = video
    film, PLAN = plan_of(module, video)
    sans_personnages()
    scenes = film.build(PLAN)
    if what == 'frames':
        out = '/tmp/vid/auto'
        os.makedirs(out, exist_ok=True)
        for s in scenes:
            for f in (0.3, 0.85):
                kit.render_frame(s, s.duration * f).save(f'{out}/{video}_{s.name}_{int(f * 100)}.png',
                                                         kit.skia.kPNG)
    else:
        film.render(f'/tmp/vid/out_auto_{video}', f'/tmp/vid/{video}.mp4')
