# Lot « Aider les pauvres » (bon-caractere-aider-pauvres, niveau 5)

*Agents Sources, Scénario et Pédagogue, 15 décembre 2026. Faits : `faits.json` (14 : 14 `verifie`). Questions : `questions.json` (11 nouvelles, b01 à b11) ; `#q`, `#r1`, `#r2` rattachées.*

## Vérifications (rôle Sources)

| Référence | Vérification | Résultat |
| --- | --- | --- |
| 76:8-9 | `versets.json`, `traduction_fr.json` (Hamidullah), copiés par script | « et offrent la nourriture, malgré son amour, au pauvre, à l'orphelin et au prisonnier » ; « C'est pour le visage d'Allah que nous vous nourrissons : nous ne voulons de vous ni récompense ni gratitude. » |
| al-Bukhari 12 | [sunnah.com/bukhari:12](https://sunnah.com/bukhari:12) : livre 2 hadith 5, 'Abdallah ibn 'Amr | « أَىُّ الإِسْلاَمِ خَيْرٌ » ; « تُطْعِمُ الطَّعَامَ، وَتَقْرَأُ السَّلاَمَ عَلَى مَنْ عَرَفْتَ وَمَنْ لَمْ تَعْرِفْ ». Exact |
| Muslim 2699 | [sunnah.com/muslim:2699a](https://sunnah.com/muslim:2699a) : livre 48 hadith 48, Abu Hurayra | « وَاللَّهُ فِي عَوْنِ الْعَبْدِ مَا كَانَ الْعَبْدُ فِي عَوْنِ أَخِيهِ ». Exact ; écrire **2699a** |

## Références de la leçon à corriger
1. Muslim 2699 → « Sahih Muslim 2699a (livre 48 hadith 48) » ; al-Bukhari 12 : « livre 2 hadith 5 ».
2. 76:8 « malgré son amour » : la leçon (as-Sa'di) comprend l'amour de la nourriture ; d'autres commentateurs, l'amour d'Allah. Le comité confirme la lecture d'as-Sa'di (faits 02, `#r2`).
3. 76:9 : la leçon dit « ils disent » ; certains commentateurs disent que c'est dans leur cœur. Aucune question « à voix haute ».

## Sensibilités
- Sans culpabiliser : aucune situation ne compare ce que l'enfant a à ce que d'autres n'ont pas. Sans moquer : aucune personne pauvre n'est décrite ; les gestes moqueurs ne sont que des mauvaises réponses, avec un retour doux (b09).
- « Son frère » (2699) devient « les autres » : aucun frère de famille.
- Le prisonnier (76:8) n'est pas cité aux 6-7 ans.

## Questions existantes
- `#q` (pourquoi) : faits 03, 04. **À réécrire** : les mauvaises réponses (« Pour qu'on les remercie », « Parce qu'ils n'aiment pas cette nourriture ») prêtent aux gens du Coran des raisons que le Coran dément (précédents : `creation-fourmi-abeille#r1`, `pratique-sadaqa#r1`). Proposition (situation, celle de la leçon) :
```json
{
  "prompt": "Avec Maman, tu as rempli un sac pour une famille qui en a besoin. Pour qui le fais-tu ?",
  "choices": [
    {
      "text": "Pour qu'on me dise merci",
      "correct": false,
      "feedback": "Les gens bons du Coran ne veulent ni récompense ni merci. Pour qui ?"
    },
    {
      "text": "Pour Allah",
      "correct": true,
      "feedback": "Oui ! Comme les gens bons du Coran, sans rien attendre en retour."
    },
    {
      "text": "Pour qu'on me fasse un cadeau",
      "correct": false,
      "feedback": "On aide sans rien attendre en retour. Pour qui le fais-tu ?"
    }
  ]
}
```
  Si elle est acceptée : `rattacher` → faits 03, 04, `situation` (clé libre).
- `#r1` : type deviné « complète », corrigé en **`quoi`**, fait 07. **À réécrire** : « Le Prophète ﷺ a dit : tant que tu aides ton frère… que se passe-t-il ? » ; « Ton frère te fait un cadeau », « Tout le monde te dit merci » sont des paroles prêtées au Prophète ﷺ, et « ton frère » suppose un frère dans la famille. Proposition :
```json
{
  "type": "vrai_faux",
  "difficulte": 2,
  "prompt": "Tant qu'on aide les autres, Allah nous aide : le Prophète ﷺ l'a enseigné.",
  "vrai": true,
  "feedback": "C'est vrai. Alors, aidons les autres !"
}
```
  Si elle est acceptée : `rattacher` → fait 07, `vrai-faux` (clé libre).
- `#r2` (vrai-faux, VRAI) : fait 02. Conforme.

Aucune réécriture ne prend la clé d'une question b (rien à retirer).

## Refus
« Quel est le meilleur islam ? » à choix (enseignements faux prêtés au Prophète ﷺ). « Allah aide celui qui aide… » en vrai/faux dans le lot (clé laissée à `#r1`). Une situation « un enfant de ta classe n'a pas de goûter » ou « un vieux cartable » (pourrait viser un enfant qui joue). Partager son goûter (déjà `bon-caractere-partager`).

## Répartition
11 questions de révision : vrai-faux 6 (54 %, tous VRAI), situation 4 (36 %), sens 1 · difficulté 1 : 3, 2 : 6, 3 : 2. Leçon de conduite : plus de 25 % accepté.

## Vérification par script
`/tmp/lot5c/verifier.py` (même calcul que la base : trigrammes, énoncé ≥ 0,45 **et** réponse ≥ 0,5, contre tous les lots, le pilote, toutes les `#q`/`#r` des leçons, `assets/arabe/questions.json` et les réécritures proposées) : **OK**. Plus proche, sous le seuil : b04 ~ `pratique-vendredi#b01` (0,41). Versement testé hors dépôt (`verser_lot.py` copié dans `/tmp/lot5c/essai`).

## Points pour le comité
- [ ] Réécritures de `#q` et `#r1` ci-dessus.
- [ ] 76:8 « malgré son amour » : amour de la nourriture (as-Sa'di) ou d'Allah.
- [ ] Traductions de sens (agent Sources).
