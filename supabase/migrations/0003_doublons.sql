-- Étape 4 de la banque (14 décembre 2026) : la règle « jamais deux fois la même chose ».
-- Constat sur l'existant : comparer seulement l'énoncé repère surtout des questions sur le même
-- modèle (« Comment dit-on « un » / « dix » en arabe ? »), qui ne se répètent pas. Une vraie
-- répétition, c'est une question proche ET la même réponse. Deux niveaux :
--   1. le fait sourcé (règle 3, clé fait + forme) : bloquant, dès que les vrais faits existent ;
--   2. la ressemblance : énoncé proche (≥ 0,45) ET bonne réponse proche (≥ 0,5), toutes réserves
--      confondues : la question est repérée (proche_de) et ne peut pas être validée tant que
--      l'administrateur n'a pas tranché (doublon_accepte).
-- La ressemblance se calcule quand la question passe « à valider » ou « validée » (ses réponses
-- existent alors), et la vue doublons_possibles la montre à tout moment.

create or replace function public.texte_reponse(q public.questions) returns text
language sql stable as $$
  select public.normaliser(coalesce(
    (select string_agg(r.texte, ' ' order by r.rang) from public.reponses r where r.question = q.id and r.correcte),
    case when q.vrai is true then 'vrai' when q.vrai is false then 'faux' end,
    array_to_string(q.etapes, ' '),
    ''))
$$;

create or replace function public.plus_proche(q public.questions)
returns table (id text, sim_enonce real, sim_reponse real)
language sql stable set search_path = public, extensions as $$
  select o.id,
         extensions.similarity(public.normaliser(o.enonce || ' ' || coalesce(o.affiche, '')),
                               public.normaliser(q.enonce || ' ' || coalesce(q.affiche, ''))),
         extensions.similarity(public.texte_reponse(o), public.texte_reponse(q))
    from public.questions o
   where o.id <> q.id and o.statut <> 'refusee'
     and extensions.similarity(public.normaliser(o.enonce || ' ' || coalesce(o.affiche, '')),
                               public.normaliser(q.enonce || ' ' || coalesce(q.affiche, ''))) >= 0.45
     and extensions.similarity(public.texte_reponse(o), public.texte_reponse(q)) >= 0.5
   order by 2 + 3 desc
   limit 1
$$;

-- La règle 4 du déclencheur : la ressemblance ne se calcule plus à la saisie sur l'énoncé seul,
-- mais au passage « à valider » / « validée », énoncé ET réponse.
do $$
declare src text;
begin
  select pg_get_functiondef('public.question_avant()'::regprocedure) into src;
  -- 1. retirer l'ancien calcul sur l'énoncé seul
  src := regexp_replace(src,
    '-- Règle 4 : quasi-doublon.*?end if;\s*end if;',
    '-- Règle 4 : voir plus_proche() (énoncé ET réponse), calculée au passage à valider.',
    '');
  -- 2. le calculer au passage « à valider » / « validée »
  src := replace(src,
    'if new.statut in (''a_valider'', ''validee'') and (tg_op = ''INSERT'' or new.statut is distinct from old.statut) then',
    'if new.statut in (''a_valider'', ''validee'') and (tg_op = ''INSERT'' or new.statut is distinct from old.statut) then
    select p.id, p.sim_enonce into voisin from public.plus_proche(new) p;
    if found and voisin.id is not null then
      -- Une décision de l''administrateur vaut pour ce voisin-là : un autre voisin la remet en question.
      if new.proche_de is not null and new.proche_de is distinct from voisin.id then new.doublon_accepte := false; end if;
      new.proche_de := voisin.id; new.similarite := voisin.sim_enonce;
    else
      new.proche_de := null; new.similarite := null;
    end if;');
  execute src;
end $$;

-- Ce que l'administrateur doit trancher.
create or replace view public.doublons_possibles with (security_invoker = true) as
  select q.id, q.lecon, q.reserve, q.enonce, p.id as proche_de, p.sim_enonce, p.sim_reponse
    from public.questions q
    cross join lateral public.plus_proche(q) p
   where q.statut <> 'refusee' and not q.doublon_accepte;

grant select on public.doublons_possibles to authenticated;
revoke all on public.doublons_possibles from anon;
