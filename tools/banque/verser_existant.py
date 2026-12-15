"""Étape 3 de la banque : écrit supabase/donnees/0001_existant.sql à partir des fichiers de l'appli.

Verse les leçons, les ateliers (comme « leçons » de l'univers atelier), et toutes les questions
existantes (leçon, révision, atelier) au statut « validee » (décision du 10 décembre 2026).
Chaque question reçoit un fait provisoire (cree_par = 'versement') : les vrais faits sourcés
seront extraits leçon par leçon à l'étape 5.

Lancer depuis la racine du dépôt :  python3 tools/banque/verser_existant.py
Mise à jour après des corrections de l'appli :  python3 tools/banque/verser_existant.py --maj <nom>
  écrit supabase/donnees/<nom>.sql : les textes changés sont mis à jour (les questions restent
  validées, la base garde la version et l'historique), les questions disparues passent « refusee ».
"""
import sys
import json
import re
from pathlib import Path

RACINE = Path(__file__).resolve().parents[2]
MAJ = sys.argv[2] if len(sys.argv) > 2 and sys.argv[1] == '--maj' else None
SORTIE = RACINE / 'supabase' / 'donnees' / ((MAJ or '0001_existant') + '.sql')


def q(t):
    if t is None:
        return 'null'
    if isinstance(t, bool):
        return 'true' if t else 'false'
    if isinstance(t, int):
        return str(t)
    return "'" + str(t).replace("'", "''") + "'"


def tableau(xs):
    return 'array[' + ', '.join(q(x) for x in xs) + ']::text[]'


def type_de(prompt, forme):
    """Range une question existante dans l'un des 19 types du Pédagogue."""
    if forme == 'vrai_faux':
        return 'vrai-faux'
    if forme == 'ordre':
        return 'ordre'
    p = prompt.lower()
    regles = [
        (r'intrus', 'intrus'),
        (r'^(écoute|ecoute)|entends', 'ecoute'),
        (r'comment se lit|^lis\b|à toi de lire|quel mot lis', 'lis'),
        (r'veut dire|signifie|que veut', 'sens'),
        (r'^pourquoi', 'pourquoi'),
        (r'^combien', 'combien'),
        (r'^(qui|à qui|avec qui|de qui)\b', 'qui'),
        (r'^(où|d\'où|quand|à quel moment|dans quel(le)? (endroit|ville|grotte|lieu|mois|jour))', 'ou-quand'),
        (r'(qu\'a-t-il dit|qu\'a dit|que dit|que disait|quelle parole|qu\'ont-ils dit|que répond|qu\'a-t-elle dit)', 'parole'),
        (r'(que fais-tu|que peux-tu|que dis-tu|que vas-tu|tu fais quoi|que faire)', 'situation'),
        (r'complète|…|\.\.\.', 'complete'),
    ]
    for motif, t in regles:
        if re.search(motif, p):
            return t
    return 'quoi'


def main():
    chemin = json.loads((RACINE / 'assets/path.json').read_text())
    niveau_de, ordre_de, titres = {}, {}, {}
    rang = 0
    for n, niv in enumerate(chemin['levels'], 1):
        for s in niv['steps']:
            rang += 1
            cle = s.get('lesson') or s.get('atelier')
            if cle:
                niveau_de[cle], ordre_de[cle], titres[cle] = n, rang, s.get('title', cle)

    lignes = ['-- Généré par tools/banque/verser_existant.py : ne pas modifier à la main.',
              "set local banque.versement = 'oui';", '']
    nb = {'lecons': 0, 'lecon': 0, 'revision': 0, 'atelier': 0}
    types = {}
    vus = []

    def lecon(id_, titre, univers, niveau, ordre):
        lignes.append(
            f'insert into public.lecons (id, titre, univers, niveau, ordre) values ({q(id_)}, {q(titre)}, {q(univers)}, {niveau}, {ordre}) '
            'on conflict (id) do update set titre = excluded.titre, univers = excluded.univers, niveau = excluded.niveau, ordre = excluded.ordre, maj_le = now();')
        nb['lecons'] += 1

    def question(id_, lec, reserve, atelier, forme, difficulte, enonce, affiche, vrai, etapes, retour, reponses, refs):
        t = type_de(enonce, forme)
        types[t] = types.get(t, 0) + 1
        fait = 'fait-versement-' + id_
        valeurs = (f"{q(fait)}, {q(lec)}, {q('Fait de la question ' + id_ + ' (à extraire de la leçon).')}, 'lecon', "
                   f"{q(refs or 'Histoire de la leçon')}, 'verifie', 'versement'")
        if MAJ:
            # mise à jour : le fait provisoire n'est créé que pour une question nouvelle (l'étape 5 l'a remplacé ailleurs)
            lignes.append('insert into public.faits (id, lecon, enonce, source_type, reference, statut, cree_par) '
                          f'select {valeurs} where not exists (select 1 from public.questions where id = {q(id_)}) '
                          'on conflict (id) do nothing;')
        else:
            lignes.append('insert into public.faits (id, lecon, enonce, source_type, reference, statut, cree_par) '
                          f'values ({valeurs}) on conflict (id) do nothing;')
        lignes.append(
            'insert into public.questions (id, lecon, reserve, atelier, type, difficulte, enonce, affiche, vrai, etapes, retour, fait_principal, origine) values '
            f'({q(id_)}, {q(lec)}, {q(reserve)}, {q(atelier)}, {q(t)}, {difficulte}, {q(enonce)}, {q(affiche)}, {q(vrai)}, '
            f"{tableau(etapes) if etapes else 'null'}, {q(retour)}, {q(fait)}, 'appli') on conflict (id) do "
            + ("update set difficulte = excluded.difficulte, enonce = excluded.enonce, affiche = excluded.affiche, "
               "vrai = coalesce(excluded.vrai, questions.vrai), etapes = excluded.etapes, retour = excluded.retour "
               "where (questions.difficulte, questions.enonce, questions.affiche, questions.vrai, questions.etapes, questions.retour) "
               "is distinct from (excluded.difficulte, excluded.enonce, excluded.affiche, coalesce(excluded.vrai, questions.vrai), excluded.etapes, excluded.retour);"
               if MAJ else 'nothing;'))
        vus.append(id_)
        if MAJ:
            lignes.append(f'delete from public.reponses where question = {q(id_)} and rang > {len(reponses)};')
        for i, (texte, bonne, ret) in enumerate(reponses, 1):
            lignes.append(f'insert into public.reponses values ({q(id_)}, {i}, {q(texte)}, {q(bonne)}, {q(ret)}) on conflict (question, rang) do '
                          + ('update set texte = excluded.texte, correcte = excluded.correcte, retour = excluded.retour '
                             'where (reponses.texte, reponses.correcte, reponses.retour) is distinct from (excluded.texte, excluded.correcte, excluded.retour);'
                             if MAJ else 'nothing;'))
        # versement : tout l'existant est validé. Mise à jour : seulement les questions pas encore reprises à l'étape 5
        # (fait provisoire) ; une question rattachée à ses vrais faits attend la décision de l'administrateur.
        lignes.append(f"update public.questions set statut = 'validee' where id = {q(id_)} and statut in ('proposee', 'a_valider')"
                      + (" and fait_principal like 'fait-versement-%';" if MAJ else ';'))
        nb[reserve] += 1

    for f in sorted((RACINE / 'assets/lessons').glob('*.json')):
        if f.name == 'index.json':
            continue
        d = json.loads(f.read_text())
        i = d['id']
        if i not in niveau_de:
            continue
        lecon(i, d['title'], d['universe'], niveau_de[i], ordre_de[i])
        refs = ' ; '.join(s['reference'] for s in d.get('sources', []))[:2000]
        qu = d['question']
        question(f'{i}#q', i, 'lecon', None, 'choix', 1, qu['prompt'], None, None, None, None,
                 [(c['text'], c['correct'], c['feedback']) for c in qu['choices']], refs)
        for k, r in enumerate(d.get('revision', []), 1):
            if r['type'] == 'vrai_faux':
                question(f'{i}#r{k}', i, 'revision', None, 'vrai_faux', r.get('difficulte', 2), r['prompt'], None,
                         r['vrai'], None, r['feedback'], [], refs)
            elif r['type'] == 'ordre':
                question(f'{i}#r{k}', i, 'revision', None, 'ordre', r.get('difficulte', 3), r['prompt'], None,
                         None, r['etapes'], r['feedback'], [], refs)
            else:
                question(f'{i}#r{k}', i, 'revision', None, 'choix', r.get('difficulte', 2), r['prompt'], None, None, None,
                         None, [(c['text'], c['correct'], c['feedback']) for c in r['choices']], refs)

    ateliers = json.loads((RACINE / 'assets/arabe/ateliers.json').read_text())['ateliers']
    for a in ateliers:
        lecon(a['id'], 'Atelier ' + a['titre'], 'atelier', niveau_de.get(a['id'], 1), ordre_de.get(a['id'], 0))
    for x in json.loads((RACINE / 'assets/arabe/questions.json').read_text())['questions']:
        if x['choix'][:2] == ['Vrai', 'Faux'] and len(x['choix']) == 2:
            question(x['id'], x['atelier'], 'atelier', x['atelier'], 'vrai_faux', 2, x['prompt'], x.get('affiche'),
                     x['bon'] == 0, None, x['explication'], [], 'Programme d\'arabe (docs/arabe/programme.md)')
        else:
            question(x['id'], x['atelier'], 'atelier', x['atelier'], 'choix', 2, x['prompt'], x.get('affiche'), None, None,
                     None, [(c, k == x['bon'], x['explication']) for k, c in enumerate(x['choix'])],
                     'Programme d\'arabe (docs/arabe/programme.md)')

    if MAJ:
        lignes.append("update public.questions set statut = 'refusee' where origine = 'appli' and statut <> 'refusee' and id not in ("
                      + ', '.join(q(i) for i in vus) + ');')
    SORTIE.parent.mkdir(parents=True, exist_ok=True)
    SORTIE.write_text('\n'.join(lignes) + '\n')
    print(f"{SORTIE.relative_to(RACINE)} : {nb['lecons']} leçons et ateliers, "
          f"{nb['lecon']} questions leçon, {nb['revision']} révision, {nb['atelier']} atelier")
    print('types :', dict(sorted(types.items(), key=lambda kv: -kv[1])))


if __name__ == '__main__':
    main()
