"""Verse un lot de l'étape 5 (faits sourcés + questions écrites par les agents) dans la banque.

    python3 tools/banque/verser_lot.py docs/conception/banque/pilote 0007_pilote_verite

Lit dans le dossier du lot :
- faits.json      : les faits (colonnes de la table faits ; « note » est ignorée) ;
- questions.json  : {"questions": [...], "rattacher": {"<id existant>": {"faits": ["<fait principal>", …], "type": "<type corrigé>"}}}
  Une question : id, lecon, reserve, type, difficulte, enonce, affiche, vrai, etapes, retour,
  fait_principal, faits (liste), reponses ([{texte, correcte, retour}]).
Écrit supabase/donnees/<nom>.sql. Les nouvelles questions arrivent « à valider » : rien ne part
chez l'enfant avant la décision de l'administrateur. Les questions existantes « rattachées » à leurs
vrais faits repassent aussi « à valider » (leur fait change) ; leur fait provisoire est retiré.
"""
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]


def q(v):
    if v is None:
        return 'null'
    if isinstance(v, bool):
        return 'true' if v else 'false'
    if isinstance(v, int):
        return str(v)
    if isinstance(v, list):
        return 'array[' + ', '.join(q(x) for x in v) + ']::text[]'
    return "'" + str(v).replace("'", "''") + "'"


def main():
    dossier, nom = Path(sys.argv[1]), sys.argv[2]
    faits = json.loads((dossier / 'faits.json').read_text(encoding='utf-8'))
    lot = json.loads((dossier / 'questions.json').read_text(encoding='utf-8'))
    ids_faits = {f['id'] for f in faits}
    out = [f'-- Généré par tools/banque/verser_lot.py depuis {dossier} : ne pas modifier à la main.', '']

    cols = ['id', 'lecon', 'enonce', 'source_type', 'reference', 'passage', 'ne_dit_pas', 'niveau_min', 'sensible', 'statut']
    for f in faits:
        maj = ', '.join(f'{c} = excluded.{c}' for c in cols[1:])
        out.append(f"insert into public.faits ({', '.join(cols)}, cree_par) values ({', '.join(q(f.get(c)) for c in cols)}, 'agent-sources') "
                   f"on conflict (id) do update set {maj};")
    out.append('')

    qcols = ['id', 'lecon', 'reserve', 'type', 'difficulte', 'enonce', 'affiche', 'vrai', 'etapes', 'retour', 'fait_principal']
    for x in lot.get('questions', []):
        assert x['fait_principal'] in ids_faits, x['id']
        for fid in x.get('faits', []):
            assert fid in ids_faits, (x['id'], fid)
        out.append(f"insert into public.questions ({', '.join(qcols)}, statut, origine) values "
                   f"({', '.join(q(x.get(c)) for c in qcols)}, 'proposee', 'agent') on conflict (id) do nothing;")
        for i, r in enumerate(x.get('reponses', []), 1):
            out.append(f"insert into public.reponses values ({q(x['id'])}, {i}, {q(r['texte'])}, {q(bool(r['correcte']))}, {q(r['retour'])}) on conflict do nothing;")
        for fid in x.get('faits', []):
            out.append(f"insert into public.question_faits values ({q(x['id'])}, {q(fid)}) on conflict do nothing;")
        out.append(f"update public.questions q set statut = 'a_valider' where id = {q(x['id'])} and statut = 'proposee' "
                   f"and (doublon_accepte or (select p.id from public.plus_proche(q) p limit 1) is null);")
    out.append('')

    for qid, r in lot.get('rattacher', {}).items():
        fids = r['faits'] if isinstance(r, dict) else r
        for fid in fids:
            assert fid in ids_faits, (qid, fid)
        # une forme « vrai-faux » ne s'applique qu'une fois la question réécrite en vrai/faux dans la leçon
        typ = (f", type = case when {q(r['type'])} = 'vrai-faux' and vrai is null then type else {q(r['type'])} end"
               if isinstance(r, dict) and r.get('type') else '')
        out.append(f"update public.questions set fait_principal = {q(fids[0])}{typ} where id = {q(qid)};")
        for fid in fids[1:]:
            out.append(f"insert into public.question_faits values ({q(qid)}, {q(fid)}) on conflict do nothing;")
        out.append(f"delete from public.question_faits where question = {q(qid)} and fait like 'fait-versement-%';")
        out.append(f"delete from public.faits f where f.id = {q('fait-versement-' + qid)} "
                   f"and not exists (select 1 from public.question_faits qf where qf.fait = f.id) "
                   f"and not exists (select 1 from public.questions x where x.fait_principal = f.id);")

    sortie = ROOT / 'supabase' / 'donnees' / f'{nom}.sql'
    sortie.write_text('\n'.join(out) + '\n', encoding='utf-8')
    print(f"{sortie.relative_to(ROOT)} : {len(faits)} faits, {len(lot.get('questions', []))} questions, "
          f"{len(lot.get('rattacher', {}))} questions existantes rattachées")


if __name__ == '__main__':
    main()
