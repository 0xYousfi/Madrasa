# Lot « Garder ce qu'on nous confie » (bon-caractere-garder-secret, niveau 3 · jeune arbre)

*Agents Sources, Scénario et Pédagogue, 15 décembre 2026. Faits : `faits.json` (17, tous `verifie`). Questions : `questions.json` (15 nouvelles, b01 à b15) ; `#q`, `#r1`, `#r2` rattachées.*

## Vérifications (rôle Sources)

| Référence | Vérification | Résultat |
| --- | --- | --- |
| Le secret d'Anas | [sunnah.com/muslim:2482](https://sunnah.com/muslim:2482) (2482a, livre 44 hadith 208) | Exact : « أَتَى عَلَىَّ رَسُولُ اللَّهِ ﷺ وَأَنَا أَلْعَبُ مَعَ الْغِلْمَانِ، قَالَ فَسَلَّمَ عَلَيْنَا فَبَعَثَنِي إِلَى حَاجَةٍ فَأَبْطَأْتُ عَلَى أُمِّي … قَالَتْ مَا حَاجَتُهُ قُلْتُ إِنَّهَا سِرٌّ، قَالَتْ لاَ تُحَدِّثَنَّ بِسِرِّ رَسُولِ اللَّهِ ﷺ أَحَدًا … لَوْ حَدَّثْتُ بِهِ أَحَدًا لَحَدَّثْتُكَ يَا ثَابِتُ » |
| Anas ne l'a jamais dit | [bukhari:6289](https://sunnah.com/bukhari:6289) (livre 79 hadith 61) | « أَسَرَّ إِلَىَّ النَّبِيُّ ﷺ سِرًّا » ; il ne l'a dit à personne après lui, même à Umm Sulaym (suite résumée par la page) |
| Anas, enfant au service du Prophète ﷺ à Médine | [bukhari:2768](https://sunnah.com/bukhari:2768) (livre 55 hadith 31) | « قَدِمَ رَسُولُ اللَّهِ ﷺ الْمَدِينَةَ … إِنَّ أَنَسًا غُلاَمٌ كَيِّسٌ، فَلْيَخْدُمْكَ » |

## Références de la leçon à corriger
1. Muslim 2482 → « Muslim 2482a » (sunnah.com, livre 44 hadith 208).
2. Source n°3 (« Anas a servi dix ans… numéros à vérifier ») : la phrase de l'histoire (« un enfant qui aidait le Prophète ﷺ, à Médine ») est appuyée par **al-Bukhari 2768**, vérifié. Les dix ans ne sont pas dans l'histoire : on peut remplacer la source par 2768.

## Protection de l'enfant (règle absolue)
Faits 09 à 11 (`lecon`) : un secret qui fait peur, qui fait mal, qui rend triste, ou qu'on demande de cacher à Papa ou à Maman, **se dit toujours** à Papa ou à Maman (histoire, `#r2`, conseil aux parents). Toutes les situations de secret à garder sont des **surprises joyeuses entre enfants** (b05, b08, b15) ; aucune ne demande de cacher quelque chose à un parent, aucun adulte n'y demande le secret. b09 et b12 enseignent l'inverse, avec la tentation « Je garde le secret, comme Anas » corrigée doucement. Aucun retour ne gronde.

## Questions existantes
- `#q` (situation) : fait 14 + 12. Conforme.
- `#r1` : type deviné « quoi », corrigé en **`parole`**, fait 06. **À réécrire** : les mauvaises réponses prêtent à Anas, un compagnon, des paroles fausses (« Je ne me souviens plus » serait un mensonge ; « Je te le dirai demain » une promesse de trahir le secret) : rien d'indigne dans la bouche d'un compagnon (`pedagogue.md`, partie 3). Proposition (même forme que les réécritures du niveau 2) :
  ```json
  {
    "type": "vrai_faux",
    "difficulte": 2,
    "prompt": "La maman d'Anas lui a demandé quelle course il avait faite. Il a répondu : c'est un secret.",
    "vrai": true,
    "feedback": "C'est vrai ! Et il ne l'a jamais dit, même plus tard."
  }
  ```
  Si elle est acceptée : `rattacher` → faits 06, `vrai-faux` (clé libre). Répétitions vérifiées : aucune (la plus proche, b13, reste sous le seuil).
- `#r2` (vrai-faux) : fait 09. Conforme (« un adulte de confiance » ; l'histoire dit « Papa ou Maman »).

## Refus
Tout secret gardé envers un parent, ou demandé par un adulte, même pour une surprise (Papa qui prépare un cadeau pour Maman) : contredirait le conseil aux parents ; deviner le contenu du secret d'Anas ; « Qui a demandé le secret à Anas ? » (Umm Sulaym, Thabit : pas dans la leçon) ; « Combien d'années Anas a-t-il servi ? » (hors histoire) ; « Dire la vérité » en mauvaise réponse pour « amana » (trop proche, comme au pilote) ; « Je l'oublie » en mauvaise réponse à la phrase à retenir (défendable) ; « tout seul » dans un retour (accord).

## Répartition (15 questions de révision)
vrai-faux 6 (40 % ; 5 vrai, b15 faux sur une conduite), situation 5 (33 %), qui, quoi, sens, complete 1 chacun · difficulté 1 : 5, 2 : 6, 3 : 4. Leçon de conduite : plus de 25 % accepté.

## Vérification par script
`/tmp/lot3p/verifier.py` : **OK** (répétitions comprises ; b09/b12 se répétaient dans un premier jet : b12 réécrite). Plus proche, sous le seuil : b07 ~ `bon-caractere-etre-juste#b04` (0,41, deux « vrai » sans rapport). Versement testé hors dépôt (17 faits, 15 questions, 3 rattachées).

## Points pour le comité
- [ ] Faits 09-11 et b09, b11, b12 : formulation de la protection (déjà ouverte dans la fiche de vérification). b09 parle d'un enfant qui « fait mal » à la récré : assez doux ?
- [ ] Fait 16 : « amana » rendu par « garder ce qu'on nous confie » (sens plus large en arabe).
- [ ] `#r1` : réécriture proposée ci-dessus.
- [ ] Traductions de sens (agent Sources).
