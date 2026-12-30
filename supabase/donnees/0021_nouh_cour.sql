-- Nouh et l'arche : nouvelle situation (30 décembre 2026, décision du propriétaire, relue par Scénario, Pédagogue et
-- Sources). Le vélo est remplacé par la cour de récréation : l'enfant propose de ramasser les papiers, on se moque,
-- il continue. Les faits de la leçon et les deux questions de situation suivent.

update public.faits set
  enonce = 'Si on rit quand je propose une bonne action, je continue.',
  passage = 'Situation : « À la récré, tu vois des papiers par terre dans la cour. Tu proposes à tes copains : « On les ramasse ensemble ? » Ils rigolent et repartent jouer. » Phrase à retenir : « Même si on se moque, je continue. »'
  where id = 'fait-coran-nouh-arche-13';
update public.faits set
  enonce = 'Je ramasse des papiers qui traînent avec Papa ou Maman.',
  passage = 'Mission : « Aujourd''hui, avec Papa ou Maman, ramasse cinq papiers qui traînent dehors. Jette-les à la poubelle, puis lave-toi les mains. »'
  where id = 'fait-coran-nouh-arche-14';

update public.questions set enonce = 'À la récré, tu proposes de ramasser les papiers. Tes copains rigolent. Que fais-tu ?'
  where id = 'coran-nouh-arche#b11';
update public.reponses set texte = 'Je continue à ramasser les papiers.', retour = 'Bravo ! Même si on se moque, tu continues.'
  where question = 'coran-nouh-arche#b11' and rang = 1;
update public.reponses set texte = 'Je jette les papiers que j''avais ramassés.', retour = 'Ce serait dommage ! Qu''a fait Nouh malgré les moqueries ?'
  where question = 'coran-nouh-arche#b11' and rang = 2;
update public.reponses set texte = 'Je rentre bouder en classe.', retour = 'Bouder ne nettoie pas la cour. Qu''a fait Nouh malgré les moqueries ?'
  where question = 'coran-nouh-arche#b11' and rang = 3;
update public.reponses set texte = 'Je dis que ce n''était pas mon idée.', retour = 'Ce ne serait pas vrai. Qu''a fait Nouh malgré les moqueries ?'
  where question = 'coran-nouh-arche#b11' and rang = 4;
update public.reponses set texte = 'Je rigole avec eux et j''arrête.', retour = 'Ta bonne idée mérite de continuer. Qu''a fait Nouh malgré les moqueries ?'
  where question = 'coran-nouh-arche#b11' and rang = 5;
update public.reponses set texte = 'Je ne propose plus jamais rien.', retour = 'Ta bonne idée compte. Que dit la phrase à retenir ?'
  where question = 'coran-nouh-arche#b11' and rang = 6;

-- La question du puzzle reste (continuer quand c'est difficile), rattachée au fait de la situation.
update public.questions set fait_principal = 'fait-coran-nouh-arche-13' where id = 'coran-nouh-arche#b12';
delete from public.question_faits where question = 'coran-nouh-arche#b12' and fait = 'fait-coran-nouh-arche-14';
insert into public.question_faits values ('coran-nouh-arche#b12', 'fait-coran-nouh-arche-13') on conflict do nothing;
