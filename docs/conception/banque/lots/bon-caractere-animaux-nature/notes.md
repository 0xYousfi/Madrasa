# Lot « Prendre soin des animaux et de la nature » (bon-caractere-animaux-nature, niveau 5)

*Agents Sources, Scénario et Pédagogue, 15 décembre 2026. Faits : `faits.json` (18 : 18 `verifie`). Questions : `questions.json` (13 nouvelles, b01 à b13) ; `#q`, `#r1`, `#r2` rattachées.*

## Vérifications (rôle Sources)

| Référence | Vérification | Résultat |
| --- | --- | --- |
| al-Bukhari 2363 | [sunnah.com/bukhari:2363](https://sunnah.com/bukhari:2363) : livre 42 hadith 11, Abu Hurayra | « فَنَزَلَ بِئْرًا فَشَرِبَ مِنْهَا » ; « يَأْكُلُ الثَّرَى مِنَ الْعَطَشِ » ; « فَمَلأَ خُفَّهُ » ; « فَشَكَرَ اللَّهُ لَهُ، فَغَفَرَ لَهُ » ; « وَإِنَّ لَنَا فِي الْبَهَائِمِ أَجْرًا » ; « فِي كُلِّ كَبِدٍ رَطْبَةٍ أَجْرٌ ». Exact |
| al-Bukhari 2320 | [sunnah.com/bukhari:2320](https://sunnah.com/bukhari:2320) : livre 41 hadith 1, Anas | « فَيَأْكُلُ مِنْهُ طَيْرٌ أَوْ إِنْسَانٌ أَوْ بَهِيمَةٌ، إِلاَّ كَانَ لَهُ بِهِ صَدَقَةٌ ». Exact |
| 6:38 | `traduction_fr.json` (Hamidullah) | Seulement dans le conseil aux parents : pas de fait |

## Références de la leçon à corriger
1. Ajouter livres et numéros internes (42/11, 41/1).
2. Note de 2363 : sunnah.com écrit « فِي كُلِّ كَبِدٍ رَطْبَةٍ أَجْرٌ » (sans ذات) : la traduction « pour tout être vivant » reste juste.
3. « chaque fois qu'un oiseau en mange » : 2320 dit « un oiseau, un homme ou une bête » ; l'histoire peut garder l'oiseau (omission permise).

## Sensibilités
- L'homme du puits n'a ni nom, ni lieu, ni date : aucune question qui, où, quand. Rien sur la pureté du chien (fiqh).
- On ne touche pas un animal inconnu : chaque situation passe par un parent (coupelle, eau). Aucune situation dangereuse.
- La femme et la chatte (autre hadith, peur) : non utilisée.

## Questions existantes
- `#q` : type deviné « pourquoi », corrigé en **`quoi`** (« Qu'avait-il fait ? »), faits 06, 05. **À réécrire** : les mauvaises réponses (« Il avait bu, puis il était reparti », « Il avait planté un arbre ») changent le récit du Prophète ﷺ (précédents du niveau 4 : `coran-youssouf-pardonne#q`, `pratique-ramadan#q`). Proposition (situation, celle de la leçon) :
```json
{
  "prompt": "Il fait très chaud. Le chat du voisin tire la langue. Que fais-tu, comme l'homme du puits ?",
  "choices": [
    {
      "text": "Je le laisse, il trouvera bien à boire",
      "correct": false,
      "feedback": "Il a très soif. Qu'a fait l'homme du puits pour le chien ?"
    },
    {
      "text": "Je demande à Maman de l'eau pour lui",
      "correct": true,
      "feedback": "Bravo ! Comme l'homme du puits, qui a fait boire le chien."
    },
    {
      "text": "Je cours vers lui pour jouer",
      "correct": false,
      "feedback": "Il a chaud et soif. Qu'a fait l'homme du puits ?"
    }
  ]
}
```
  Si elle est acceptée : `rattacher` → faits 14, 05, `situation` (clé libre).
  La situation du chat a été retirée du lot avant écriture pour laisser sa clé à `#q`.
- `#r1` (quoi) : fait 05. **À réécrire** : « Avec quoi… ? » ; « un seau », « ses mains » changent le récit (précédent : `coran-ayyoub#r1`). Proposition :
```json
{
  "type": "vrai_faux",
  "difficulte": 2,
  "prompt": "Avec sa chaussure remplie d'eau, l'homme du puits a fait boire le chien.",
  "vrai": true,
  "feedback": "C'est vrai. Il est redescendu dans le puits pour la remplir."
}
```
  Si elle est acceptée : `rattacher` → fait 05, `vrai-faux` (clé libre).
  La question « L'homme du puits a donné à boire à un chien » (vrai/faux) a été retirée du lot avant écriture.
- `#r2` (vrai-faux, VRAI) : fait 09. Conforme.

Aucune réécriture ne prend la clé d'une question b (rien à retirer).

## Refus
« Où l'homme a-t-il trouvé de l'eau ? » à choix (rivière, lac : détails changés du récit ; devenu le vrai/faux b02). « Qu'a fait Allah pour l'homme ? » (mauvaises réponses sur ce qu'Allah a fait). Les communautés d'animaux (6:38, seulement pour les parents). Gaspiller l'eau (conseil aux parents).

## Répartition
13 questions de révision : situation 7 (53 %), vrai-faux 5 (38 %, tous VRAI), sens 1 · difficulté 1 : 4, 2 : 6, 3 : 3. Leçon de conduite : plus de 25 % accepté.

## Vérification par script
`/tmp/lot5c/verifier.py` (même calcul que la base : trigrammes, énoncé ≥ 0,45 **et** réponse ≥ 0,5, contre tous les lots, le pilote, toutes les `#q`/`#r` des leçons, `assets/arabe/questions.json` et les réécritures proposées) : **OK**. Versement testé hors dépôt (`verser_lot.py` copié dans `/tmp/lot5c/essai`).

## Points pour le comité
- [ ] Réécritures de `#q` et `#r1` ci-dessus.
- [ ] Traductions de sens (« foie humide » rendu par « tout être vivant »).
