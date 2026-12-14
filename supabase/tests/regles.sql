-- Vérifie, sur la vraie base, que chaque règle se déclenche. Tout se passe dans une transaction
-- annulée à la fin : rien n'est gardé.
begin;

insert into public.lecons (id, titre, univers, niveau) values ('test-hijra', 'Test : la Hijra', 'sira', 5);
insert into public.faits (id, lecon, enonce, source_type, reference)
  values ('fait-test-1', 'test-hijra', 'Le Prophète ﷺ et Abou Bakr se sont cachés dans la grotte de Thawr.', 'sira', 'Ar-Rahiq al-Makhtoum'),
         ('fait-test-2', 'test-hijra', 'Le voyage a mené à Médine.', 'sira', 'Ar-Rahiq al-Makhtoum');

create function pg_temp.attendre_erreur(sql text, regle text) returns void language plpgsql as $$
begin
  begin
    execute sql;
  exception when others then
    raise notice '✓ %  →  %', regle, sqlerrm;
    return;
  end;
  raise exception '✗ % : la base a accepté ce qu''elle devait refuser', regle;
end $$;

-- Une question correcte : proposée, puis ses réponses, puis « à valider ».
insert into public.questions (id, lecon, reserve, type, difficulte, enonce, fait_principal)
  values ('q-test-1', 'test-hijra', 'revision', 'ou-quand', 1, 'Dans quelle grotte se sont-ils cachés ?', 'fait-test-1');
insert into public.reponses values ('q-test-1', 1, 'Thawr', true, 'Oui, la grotte de Thawr.'),
                                   ('q-test-1', 2, 'Hira', false, 'Hira, c''est la grotte de la première révélation.'),
                                   ('q-test-1', 3, 'Ouhoud', false, 'Ouhoud est une montagne de Médine.');
update public.questions set statut = 'a_valider' where id = 'q-test-1';
do $$ begin raise notice '✓ Une question complète passe « à valider »'; end $$;

do $t$ begin perform pg_temp.attendre_erreur($q$
  insert into public.questions (id, lecon, reserve, type, difficulte, enonce, statut)
  values ('q-test-2', 'test-hijra', 'revision', 'qui', 1, 'Qui était avec lui ?', 'a_valider')$q$, 'Règle 1 : pas de question sans fait sourcé'); end $t$;

do $t$ begin perform pg_temp.attendre_erreur($q$
  insert into public.questions (id, lecon, reserve, atelier, type, difficulte, enonce, fait_principal)
  values ('q-test-3', 'test-hijra', 'atelier', 'a99-test', 'ou-quand', 2, 'Où le Prophète ﷺ s''est-il abrité pendant le voyage ?', 'fait-test-1')$q$, 'Règle 3 : même fait et même forme, même dans une autre réserve'); end $t$;

insert into public.questions (id, lecon, reserve, type, difficulte, enonce, fait_principal)
  values ('q-test-4', 'test-hijra', 'lecon', 'quoi', 1, 'Où allaient-ils ?', 'fait-test-2');
do $t$ begin perform pg_temp.attendre_erreur($q$
  insert into public.questions (id, lecon, reserve, type, difficulte, enonce, fait_principal)
  values ('q-test-5', 'test-hijra', 'lecon', 'qui', 1, 'Qui voyageait ?', 'fait-test-1')$q$, 'Règle 2 : une seule question « leçon » par leçon'); end $t$;

insert into public.questions (id, lecon, reserve, atelier, type, difficulte, enonce, fait_principal)
  values ('q-test-6', 'test-hijra', 'atelier', 'a99-test', 'qui', 2, 'Dans quelle grotte se sont-ils donc cachés ?', 'fait-test-1');
insert into public.reponses values ('q-test-6', 1, 'Thawr', true, 'Oui.'), ('q-test-6', 2, 'Hira', false, 'Non, Hira est la grotte de la révélation.');
do $$ declare p text; begin
  select id into p from public.plus_proche((select q from public.questions q where id = 'q-test-6'));
  if p = 'q-test-1' then raise notice '✓ Règle 4 : même question et même réponse repérées (q-test-6 ≈ q-test-1), même dans une autre réserve';
  else raise exception '✗ Règle 4 : répétition non repérée (%)', p; end if;
end $$;
do $$ begin
  begin
    update public.questions set statut = 'a_valider' where id = 'q-test-6';
  exception when others then
    if sqlerrm like 'Règle 4%' then
      raise notice '✓ Règle 4 : une répétition ne passe pas sans décision de l''administrateur  →  %', sqlerrm;
      return;
    end if;
    raise exception '✗ Règle 4 : refusée pour une autre raison : %', sqlerrm;
  end;
  raise exception '✗ Règle 4 : la répétition est passée';
end $$;
update public.questions set doublon_accepte = true where id = 'q-test-6';
do $$ begin
  update public.questions set statut = 'a_valider' where id = 'q-test-6';
  raise notice '✓ Règle 4 : passée une fois que l''administrateur a tranché';
end $$;
do $$ declare p text; begin
  select id into p from public.plus_proche((select q from public.questions q where id = 'q-test-4'));
  if p is null then raise notice '✓ Règle 4 : une question sur le même modèle mais une autre réponse n''est pas un doublon';
  else raise exception '✗ Règle 4 : faux doublon %', p; end if;
end $$;

update public.faits set reference = 'Ar-Rahiq al-Makhtoum (corrigé)' where id = 'fait-test-1';
do $$ declare s text; begin
  select statut into s from public.questions where id = 'q-test-1';
  if s = 'a_revoir' then raise notice '✓ Règle 5 : fait corrigé, sa question repasse « à revoir »';
  else raise exception '✗ Règle 5 : statut %', s; end if;
end $$;

do $$ declare n int; begin
  select count(*) into n from public.historique where objet_id in ('q-test-1', 'fait-test-1');
  if n >= 4 then raise notice '✓ Historique écrit automatiquement (% lignes)', n;
  else raise exception '✗ Historique : % lignes', n; end if;
end $$;

-- Sécurité : sans compte, rien ; avec un compte qui n'est pas dans « personnes », rien non plus.
set local role anon;
do $t$ begin perform pg_temp.attendre_erreur('select count(*) from public.questions', 'Sécurité : sans compte, aucune lecture'); end $t$;
reset role;
set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000000001';
do $$ declare n int; begin
  select count(*) into n from public.questions;
  if n = 0 then raise notice '✓ Sécurité : un compte inconnu ne voit aucune question';
  else raise exception '✗ Sécurité : un compte inconnu voit % questions', n; end if;
end $$;
do $t$ begin perform pg_temp.attendre_erreur($q$ insert into public.faits (id, lecon, enonce, source_type, reference) values ('f-x', 'test-hijra', 'x', 'sira', 'x') $q$, 'Sécurité : un compte inconnu ne peut rien écrire'); end $t$;
reset role;

rollback;
