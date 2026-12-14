-- Décisions de l'administrateur du 14 décembre 2026 sur la relecture du niveau 1 (page « Banque, niveau 1 : relecture »).
-- 1. sira-naissance b07 retirée : elle répétait sira-moqueries #r1 (« Que veut dire le nom Muhammad ? »).
update public.questions set statut = 'refusee' where id = 'sira-naissance#b07';
-- 2. Trois ressemblances gardées : elles parlent d'autre chose.
-- (marquées des deux côtés de chaque paire)
update public.questions set doublon_accepte = true where id in ('pratique-bismillah#b05', 'pratique-proprete#b01', 'sira-naissance#b01',
  'pratique-bismillah#b01', 'bon-caractere-patience#r2', 'sira-grand-pardon#r2');
update public.questions set statut = 'a_valider' where id in ('pratique-bismillah#b05', 'pratique-proprete#b01', 'sira-naissance#b01') and statut = 'proposee';
-- 3. Tout le niveau 1 est validé, sauf les trois révisions réécrites (#r1 de croire-allah-createur, coran-adam,
--    coran-al-ikhlas) que l'administrateur relira.
update public.questions set statut = 'validee'
 where lecon in ('croire-allah-createur', 'pratique-bismillah', 'arabe-01-lettre-alif', 'bon-caractere-salam', 'coran-al-fatiha', 'sira-naissance', 'arabe-02-lettre-ba', 'pratique-proprete', 'arabe-nombres-1-5', 'bon-caractere-merci', 'croire-allah-unique', 'coran-al-ikhlas', 'coran-adam', 'pratique-invocation-repas', 'bon-caractere-partager', 'arabe-lettre-ta', 'creation-soleil-lune', 'sira-chez-halima', 'arabe-lettre-tha', 'arabe-voyelles')
   and statut = 'a_valider'
   and id not in ('croire-allah-createur#r1', 'coran-adam#r1', 'coran-al-ikhlas#r1');
