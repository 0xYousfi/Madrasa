-- Décision de l'administrateur du 14 décembre 2026 (pilote « Dire la vérité ») :
-- b10 retirée (ses mauvaises réponses prêtaient au Prophète ﷺ un enseignement qu'il n'a pas donné) ;
-- toutes les autres questions de la leçon sont validées.
update public.questions set statut = 'refusee' where id = 'bon-caractere-03-verite#b10';
update public.questions set statut = 'validee'
 where lecon = 'bon-caractere-03-verite' and statut = 'a_valider';
