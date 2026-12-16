# Lot « L'humilité » (bon-caractere-humilite, niveau 5)

*Agents Sources, Scénario et Pédagogue, 15 décembre 2026. Faits : `faits.json` (17 : 15 `verifie`, 2 `a_verifier`). Questions : `questions.json` (12 nouvelles, b01 à b12) ; `#q`, `#r1`, `#r2` rattachées.*

## Vérifications (rôle Sources)

| Référence | Vérification | Résultat |
| --- | --- | --- |
| al-Bukhari 676 | Lot `bon-caractere-aider-maison` (livre 10 hadith 70, 'Aïcha) | « كَانَ يَكُونُ فِي مِهْنَةِ أَهْلِهِ … فَإِذَا حَضَرَتِ الصَّلاَةُ خَرَجَ إِلَى الصَّلاَةِ ». Exact |
| Muslim 2588 | [sunnah.com/muslim:2588](https://sunnah.com/muslim:2588) : livre 45 hadith 90, Abu Hurayra | « وَمَا تَوَاضَعَ أَحَدٌ لِلَّهِ إِلاَّ رَفَعَهُ اللَّهُ ». Exact |
| Muslim 91 | [sunnah.com/muslim:91a](https://sunnah.com/muslim:91a) : livre 1 hadith 171, Ibn Mas'ud | « الْكِبْرُ بَطَرُ الْحَقِّ وَغَمْطُ النَّاسِ ». Le même hadith : « إِنَّ الرَّجُلَ يُحِبُّ أَنْ يَكُونَ ثَوْبُهُ حَسَنًا وَنَعْلُهُ حَسَنَةً » ; « إِنَّ اللَّهَ جَمِيلٌ يُحِبُّ الْجَمَالَ » |

## Références de la leçon à corriger
1. Muslim 91 → « Sahih Muslim 91a (livre 1 hadith 171) » ; Muslim 2588 : « livre 45 hadith 90 ».
2. « Le Prophète ﷺ était le meilleur des hommes » : aucune source dans la leçon (proposer Muslim 2278, « je suis le maître des enfants d'Adam », numéro à vérifier). Fait 09 `a_verifier`, aucune question.
3. « il ne regardait jamais les autres de haut » : généralisation sans texte cité. Proposition : « Pourtant, il ne regardait pas les autres de haut. » Fait 10 `a_verifier`.
4. « Être humble… c'est savoir que tout vient d'Allah » : morale du narrateur ; appui possible an-Nahl 16:53 (proposé à part, à relever par `tools/sources_coran.py`).

## Sensibilités
- La première partie de Muslim 91a (le Paradis refusé) n'est jamais citée.
- Félicite l'effort ; aucune situation ne se moque d'un enfant qui perd. Aucun accord de genre (« le meilleur », « le plus fort » retirés des réponses de l'enfant).
- al-Bukhari 676 : déjà questionné dans `bon-caractere-aider-maison` ; aucune nouvelle question (répétitions).

## Questions existantes
- `#q` : type deviné « complète », corrigé en **`quoi`**, fait 02. **À réécrire** : « …que lui arrive-t-il ? » ; « Il devient très riche », « Tout le monde l'oublie » sont des enseignements faux prêtés au Prophète ﷺ. Proposition (situation, celle de la leçon) :
```json
{
  "prompt": "Tu as gagné la course. Tu as envie de crier : c'est moi qui gagne toujours ! Que fais-tu ?",
  "choices": [
    {
      "text": "Je crie que je suis le plus rapide",
      "correct": false,
      "feedback": "Et ceux qui ont perdu ? Que peux-tu leur dire ?"
    },
    {
      "text": "Je dis al-hamdou lillah, et je félicite les autres",
      "correct": true,
      "feedback": "Bravo ! Allah élève les humbles."
    },
    {
      "text": "Je me moque de ceux qui ont perdu",
      "correct": false,
      "feedback": "Ça leur ferait de la peine. Que peux-tu faire ?"
    }
  ]
}
```
  Si elle est acceptée : `rattacher` → faits 11, 12, `situation` (clé libre ; b10 est sur le fait 11 en `vrai-faux`).
- `#r1` (quoi) : fait 03. **À réécrire** : « Qu'est-ce que l'orgueil, d'après le Prophète ﷺ ? » (« d'après le Prophète ﷺ » + mauvaises réponses fausses). De plus, le retour de « Aimer porter de beaux habits » (« Le Prophète ﷺ n'a pas parlé d'habits ») est **faux** : dans Muslim 91a, il en a parlé, pour dire que ce n'est pas de l'orgueil. Proposition :
```json
{
  "type": "vrai_faux",
  "difficulte": 2,
  "prompt": "Le Prophète ﷺ a dit : l'orgueil, c'est refuser la vérité et rabaisser les gens.",
  "vrai": true,
  "feedback": "C'est vrai. L'humble, lui, accepte la vérité et ne regarde personne de haut."
}
```
  Si elle est acceptée : `rattacher` → fait 03, `vrai-faux` (clé libre).
- `#r2` (vrai-faux, VRAI) : fait 06. Conforme (morale du narrateur, point 4 ci-dessus).

Aucune réécriture ne prend la clé d'une question b (rien à retirer).

## Refus
« Que faisait le Prophète ﷺ à la maison ? » (répète `bon-caractere-aider-maison`). « Allah élève celui qui… » à compléter (parole fausse prêtée). Les nouvelles chaussures à l'école (risque de moquer un enfant qui n'en a pas). « Je suis le meilleur » dans les réponses (accord de genre).

## Répartition
12 questions de révision : situation 6 (50 %), vrai-faux 5 (41 %, tous VRAI), sens 1 · difficulté 1 : 4, 2 : 6, 3 : 2. Leçon de conduite : plus de 25 % accepté.

## Vérification par script
`/tmp/lot5c/verifier.py` (même calcul que la base : trigrammes, énoncé ≥ 0,45 **et** réponse ≥ 0,5, contre tous les lots, le pilote, toutes les `#q`/`#r` des leçons, `assets/arabe/questions.json` et les réécritures proposées) : **OK**. Plus proches, sous le seuil : b01 ~ `bon-caractere-patience#b04` (0,42), `pratique-invocation-repas#b08` (0,43). Versement testé hors dépôt (`verser_lot.py` copié dans `/tmp/lot5c/essai`).

## Points pour le comité
- [ ] Faits 09 et 10 (phrases de l'histoire sans source).
- [ ] Fait 04 / b02 : « aimer les beaux habits n'est pas de l'orgueil » (texte complet de Muslim 91a).
- [ ] Réécritures de `#q` et `#r1` ci-dessus.
- [ ] Traductions de sens (agent Sources).
