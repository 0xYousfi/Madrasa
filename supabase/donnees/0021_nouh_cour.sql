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

-- La question du puzzle suit la nouvelle mission (fait 14). Elle garde son fait principal : deux questions du même
-- type sur le même fait seraient un doublon (règle 3, index cle_unique).
update public.questions set enonce = 'Avec Papa, tu ramasses des papiers dehors. Il en manque encore deux. Tu as envie d''arrêter. Que fais-tu ?'
  where id = 'coran-nouh-arche#b12';
update public.reponses set texte = 'Je continue jusqu''à cinq papiers.', retour = 'Bravo ! Tu continues, même quand c''est long.'
  where question = 'coran-nouh-arche#b12' and rang = 1;
update public.reponses set texte = 'Je laisse les papiers par terre.', retour = 'Ils resteraient par terre. Que fais-tu quand c''est long ?'
  where question = 'coran-nouh-arche#b12' and rang = 2;
update public.reponses set texte = 'Je demande à Papa de finir pour moi.', retour = 'Papa t''aide un peu, mais qui finit la mission ?'
  where question = 'coran-nouh-arche#b12' and rang = 3;
update public.reponses set texte = 'Je dis que c''est trop nul.', retour = 'C''est juste un peu long. Que fais-tu quand c''est long ?'
  where question = 'coran-nouh-arche#b12' and rang = 4;
update public.reponses set texte = 'Je rentre jouer à la place.', retour = 'La mission attend encore. Que fais-tu quand c''est long ?'
  where question = 'coran-nouh-arche#b12' and rang = 5;
update public.reponses set texte = 'Je cache les papiers derrière un arbre.', retour = 'Les cacher ne nettoie rien. Que fais-tu quand c''est long ?'
  where question = 'coran-nouh-arche#b12' and rang = 6;
