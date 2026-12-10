-- Étape 3 (10 décembre 2026) : verser l'existant comme « validé » (décision du porteur du projet).
-- Pendant un versement (réglage banque.versement = 'oui', posé seulement par l'outil de versement),
-- un quasi-doublon est noté (proche_de) mais ne bloque pas : c'est l'étape 4 qui les montre.
create or replace function public.versement_en_cours() returns boolean
language sql stable as $$ select coalesce(current_setting('banque.versement', true), '') = 'oui' $$;

do $$
declare src text;
begin
  select pg_get_functiondef('public.question_avant()'::regprocedure) into src;
  src := replace(src,
    'if new.proche_de is not null and not new.doublon_accepte then',
    'if new.proche_de is not null and not new.doublon_accepte and not public.versement_en_cours() then');
  execute src;
end $$;

-- Les faits d'origine : un par question versée, en attendant que les agents extraient les vrais faits
-- de chaque leçon (étape 5). Ils sont repérables : cree_par = 'versement'.
comment on column public.faits.cree_par is 'agent, humain, ou versement (fait provisoire créé au versement de l''existant, à remplacer)';

-- Une question à deux choix (dessus / dessous, bien / pas bien) est permise : au moins 1 mauvaise réponse.
do $$
declare src text;
begin
  select pg_get_functiondef('public.question_avant()'::regprocedure) into src;
  src := replace(src, 'if nb_bonnes <> 1 or nb_mauvaises < 2 then', 'if nb_bonnes <> 1 or nb_mauvaises < 1 then');
  src := replace(src, 'doit avoir 1 bonne réponse et au moins 2 mauvaises', 'doit avoir 1 bonne réponse et au moins 1 mauvaise');
  execute src;
end $$;
