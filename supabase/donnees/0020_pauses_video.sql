-- Les deux premières pauses de vidéo (28 décembre 2026), validées par le propriétaire dans la conversation.
-- Hijra : nouvelle question de la banque, sira-hijra#b09 (révision), « à valider » sur la page de relecture.
-- Al-Fatiha : la question coran-al-fatiha#b06, déjà dans la banque ; sa réponse 4 est raccourcie pour tenir
-- sur un bouton de la vidéo (même sens).

update public.reponses set texte = 'Seulement le vendredi' where question = 'coran-al-fatiha#b06' and rang = 4;

insert into public.questions (id, lecon, reserve, type, difficulte, enonce, affiche, vrai, etapes, retour, fait_principal, statut, origine) values
  ('sira-hijra#b09', 'sira-hijra', 'revision', 'qui', 1, 'Les Qouraych sont juste au-dessus de la grotte. Qui est avec eux ?', null, null, null, null, 'fait-sira-hijra-08', 'proposee', 'agent')
  on conflict (id) do nothing;
insert into public.reponses values ('sira-hijra#b09', 1, 'الله', true, 'Oui ! Allah est avec eux.') on conflict do nothing;
insert into public.reponses values ('sira-hijra#b09', 2, 'قُرَيْش', false, 'Les Qouraych sont au-dessus, pas avec eux.') on conflict do nothing;
insert into public.reponses values ('sira-hijra#b09', 3, 'Des voyageurs de passage', false, 'Il n''y a pas de voyageurs dans la grotte. Qui est avec eux ?') on conflict do nothing;
insert into public.question_faits values ('sira-hijra#b09', 'fait-sira-hijra-08') on conflict do nothing;
insert into public.question_faits values ('sira-hijra#b09', 'fait-sira-hijra-09') on conflict do nothing;
update public.questions q set statut = 'a_valider' where id = 'sira-hijra#b09' and statut = 'proposee'
  and (doublon_accepte or (select p.id from public.plus_proche(q) p limit 1) is null);

insert into public.pauses_video (lecon, question, reponses, enonce_court, contexte, dit, retours) values
  ('sira-hijra', 'sira-hijra#b09', array[1, 2], 'Qui est avec eux dans la grotte ?', 'Les Qouraych sont juste au-dessus…',
   'Les Qouraych sont juste au-dessus de la grotte. Ils sont deux, cachés dedans. Qui est avec eux ?',
   array['Oui ! Écoute ce que le Prophète ﷺ a répondu…',
         'Les Qouraych sont au-dessus, pas avec eux. Écoute ce que le Prophète ﷺ a répondu…']),
  ('coran-al-fatiha', 'coran-al-fatiha#b06', array[1, 4], 'Al-Fatiha, on la récite quand ?',
   'Al-Fatiha, la première sourate du Coran…', 'Al-Fatiha, la première sourate du Coran : on la récite quand ?',
   array['Oui ! Regarde : du matin au soir, à chaque prière.',
         'Pas seulement le vendredi ! Regarde le soleil passer sur le tapis…']),
  ('sira-naissance', 'sira-naissance#b08', array[1, 2], 'La Kaaba, c''est la maison de qui ?',
   'Au milieu de la ville, il y avait la Kaaba…', 'La Kaaba, c''est la maison de qui ?',
   array['Oui ! La Kaaba est la maison d''Allah.', 'Non, pas du roi. Écoute bien la suite…']),
  ('coran-al-ikhlas', 'coran-al-ikhlas#b03', array[1, 2], 'De qui parle cette sourate ?',
   'Al-Ikhlas, une sourate de quatre versets…', 'De qui parle cette sourate ?',
   array['Oui ! Elle parle d''Allah.', 'Non, pas d''un prophète. Écoute bien la suite…'])
  on conflict (lecon) do update set question = excluded.question, reponses = excluded.reponses,
    enonce_court = excluded.enonce_court, contexte = excluded.contexte, dit = excluded.dit, retours = excluded.retours;

-- Adam (préparé le 30 décembre 2026 pour la vidéo de janvier) : nouvelle question de la banque, coran-adam#b14
-- (révision), « à valider » sur la page de relecture. La pause elle-même sera ajoutée avec la vidéo.
insert into public.questions (id, lecon, reserve, type, difficulte, enonce, affiche, vrai, etapes, retour, fait_principal, statut, origine) values
  ('coran-adam#b14', 'coran-adam', 'revision', 'qui', 1, 'Allah a appris à Adam le nom de toutes les choses. Les anges, eux, connaissaient-ils ces noms ?', null, null, null, null, 'fait-coran-adam-03', 'proposee', 'agent')
  on conflict (id) do nothing;
insert into public.reponses values ('coran-adam#b14', 1, 'Non', true, 'Oui, c''est ça : même les anges ne les connaissaient pas !') on conflict do nothing;
insert into public.reponses values ('coran-adam#b14', 2, 'Oui', false, 'Non, même les anges ne les connaissaient pas.') on conflict do nothing;
insert into public.question_faits values ('coran-adam#b14', 'fait-coran-adam-02') on conflict do nothing;
insert into public.question_faits values ('coran-adam#b14', 'fait-coran-adam-03') on conflict do nothing;
update public.questions q set statut = 'a_valider' where id = 'coran-adam#b14' and statut = 'proposee'
  and (doublon_accepte or (select p.id from public.plus_proche(q) p limit 1) is null);
