# Revue pédagogique : ال : les lettres lunaires (Mon Arabe, niveau 6)

**Note : 19 / 20** · prête pour le Réalisateur et le comité

**Objectif de la leçon :** 'Ilm : lire ال devant une lettre lunaire (le ل porte un soukoun, on l'entend).

## Vérifications
- Critères éliminatoires : aucun (agent Sources : 0 phrase sans source, `docs/verification/sources-arabe-al-lunaire.md` ; « tu » partout, aucun accord pour l'enfant ; `{enfant}` gardé, suivi d'une virgule ; famille hors champ, un seul parent à la fois ; rien qui fait peur)
- Niveau 6 : phrases ≤ 17 mots, histoire ≤ 160 mots (`assets/niveaux.json`) : phrase la plus longue 16 mots · Histoire : 109 mots · Noms de personnes : aucune personne nommée (Papi)
- Phrase à retenir en gras à la fin : « J'entends le ل : al-qamar ! »
- Lecture à voix haute : environ 50 secondes
- Test de l'enfant : « Avant de lire ال, je regarde la lettre d'après : avec ق, on dit al-qamar. »
- Plus exigeant que le niveau 5 : lecture seule sans aide de la voix, 4 questions de difficulté 3, une question « ordre ».

## Grille
| # | Critère | Note | Pourquoi |
| --- | --- | --- | --- |
| 1 | Objectif unique | 2 | Une notion : ال lunaire. |
| 2 | Actif | 2 | « À toi de lire, sans aide » ; une question au milieu (« Comment le lire ? »). |
| 3 | Sans distraction | 2 | Une lune, un mot. |
| 4 | Porteur de sens | 2 | Les mots du Coran de Papi et la Fatiha de chaque jour. |
| 5 | Geste concret | 2 | Aujourd'hui, lire trois mots du Coran à un parent en montrant la lettre après ال. |
| 6 | Social | 2 | Le parent écoute sans souffler. |
| 7 | Adapté au niveau | 2 | Lecture seule de mots nouveaux, repère préparé pour les solaires ; 109 mots suffisent (beaucoup d'arabe). |
| 8 | Douceur | 2 | Chaque retour montre où regarder. |
| 9 | Pas à pas | 2 | S'appuie sur le soukoun (N4) et les voyelles longues (N5) ; prépare les solaires (série 2). |
| 10 | Cohérence islamique | 1 | Prononciation par une voix arabophone. |

## Améliorations faites (9 décembre 2026, dans le JSON, sans toucher au fond sourcé)
1. Révision : ajout d'une question « Remets dans l'ordre » (difficulté 3), construite avec des faits déjà dans l'histoire. Le format des leçons n'a pas encore de type `ordre` (`docs/format-lecon.md`, `test/lessons_test.dart` : `choix` ou `vrai_faux`) : elle est écrite en `choix`, chaque choix étant une suite de trois moments. Ici : les étapes de lecture (je trouve ال, je regarde la lettre juste après, puis je lis le mot).

## Améliorations proposées
1. **Cohérence islamique** : voix arabophone pour al-qamar, al-hamdou, al-fil.

## Points forts
- « Regarde toujours la lettre juste après » : le bon repère, donné tôt.
- Aucun mot solaire, aucun اللَّه : rien qui contredise la règle avant la série 2.

## L'atelier a16-qamar (relu le 9 décembre 2026)

**Avis : prêt** (pas de note sur 20 : c'est un atelier, pas une leçon).

- **Bonne place :** juste après la leçon, sans lettre nouvelle ; 15 mots tous lunaires et déjà connus sans ال ; ni mot solaire, ni اللَّه. Les 2 rappels sur 7 gardent l'année vivante.
- **Plus exigeant que le niveau 5 :** dictée d'un mot avec ال de mémoire (deux fois), lecture seule de mots du Coran (al-'asr, al-falaq, al-kawthar), pièges proches (الْقَلَم / الْقَمَر, al-falaq / al-fil). Conforme au tableau des niveaux.
- **Changé :** `a16-06` « Dans ce mot, où est ال ? » (réponse visible sans lire : toujours « au début ») → « Regarde bien : lequel de ces mots n'a pas ال ? » (قَلَم / الْقَلَم / الْقَمَر) : il faut comparer trois mots proches. Voix de la question à refaire (`tools/voix/arabe.py`).
- **Encore faciles, gardées comme rappel :** `a16-19` (ال a deux lettres) et `a16-18` (deux choix seulement).
- **Douceur :** chaque explication dit où regarder ; aucune ne juge.
- **À faire :** voix arabophone pour les 15 mots ; le Concepteur de jeux confirme la réussite (5 sur 7) au niveau 6.
