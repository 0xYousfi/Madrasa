# Lot « Bien traiter ses voisins » (bon-caractere-voisins, niveau 5)

*Agents Sources, Scénario et Pédagogue, 15 décembre 2026. Faits : `faits.json` (15 : 15 `verifie`). Questions : `questions.json` (13 nouvelles, b01 à b13) ; `#q`, `#r1`, `#r2` rattachées.*

## Vérifications (rôle Sources)

| Référence | Vérification | Résultat |
| --- | --- | --- |
| al-Bukhari 6014 | [sunnah.com/bukhari:6014](https://sunnah.com/bukhari:6014) : livre 78 hadith 45, 'Aïcha | « مَا زَالَ يُوصِينِي جِبْرِيلُ بِالْجَارِ حَتَّى ظَنَنْتُ أَنَّهُ سَيُوَرِّثُهُ ». Exact |
| al-Bukhari 6018 | [sunnah.com/bukhari:6018](https://sunnah.com/bukhari:6018) : livre 78 hadith 49, Abu Hurayra | « مَنْ كَانَ يُؤْمِنُ بِاللَّهِ وَالْيَوْمِ الآخِرِ فَلاَ يُؤْذِ جَارَهُ ». Exact |
| Muslim 2625b | [sunnah.com/muslim:2625b](https://sunnah.com/muslim:2625b) : livre 45 hadith 185, Abu Dharr | « يَا أَبَا ذَرٍّ إِذَا طَبَخْتَ مَرَقَةً فَأَكْثِرْ مَاءَهَا وَتَعَاهَدْ جِيرَانَكَ ». Exact |

## Références de la leçon à corriger
1. Ajouter les livres et numéros internes (78/45, 78/49, 45/185) ; écrire « 2625b » sans espace.
2. Rien dans l'histoire ne dépasse les textes (« Il insistait tellement ! » rend « مَا زَالَ يُوصِينِي »).

## Sensibilités
- « Le Jour dernier » (6018) n'est pas questionné. Aucune situation n'envoie l'enfant seul chez un voisin : toujours avec un parent.
- Les voisins ne sont pas supposés musulmans (conseil aux parents) ; un « bonjour » partout, comme la leçon.

## Questions existantes
- `#q` (quoi) : faits 05, 04. **À réécrire** : « Que conseille le Prophète ﷺ quand on fait une soupe ? » ; les mauvaises réponses (« En garder pour le lendemain », « En offrir seulement à ses amis ») deviennent des conseils prêtés au Prophète ﷺ (règle du 14 décembre ; précédent : `pratique-sadaqa#q`). Proposition (situation) :
```json
{
  "prompt": "Maman fait une grande soupe. Que peux-tu lui proposer ?",
  "choices": [
    {
      "text": "D'en garder pour demain",
      "correct": false,
      "feedback": "Garder, c'est bien. Mais à qui peux-tu penser aussi ?"
    },
    {
      "text": "D'en offrir un bol aux voisins",
      "correct": true,
      "feedback": "Oui ! C'est le conseil du Prophète ﷺ à Abou Dharr."
    },
    {
      "text": "D'en offrir seulement aux copains",
      "correct": false,
      "feedback": "Les copains, c'est bien ! Et ceux qui habitent juste à côté ?"
    }
  ]
}
```
  Si elle est acceptée : `rattacher` → faits 05, 04, `situation` (clé libre).
- `#r1` (qui) : fait 01. **À réécrire** : « Qui parlait souvent des voisins au Prophète ﷺ ? » ; « Abou Bakr », « Un voisin du Prophète ﷺ » leur prêtent des paroles au Prophète ﷺ (précédent : `croire-les-livres#r1`). Proposition :
```json
{
  "type": "vrai_faux",
  "difficulte": 2,
  "prompt": "Jibril a souvent recommandé les voisins au Prophète ﷺ.",
  "vrai": true,
  "feedback": "C'est vrai. Il insistait tellement !"
}
```
  Si elle est acceptée : `rattacher` → fait 01, `vrai-faux` (clé libre).
- `#r2` (vrai-faux **faux**) : fait 03. **À réécrire** : « Le croyant peut faire un peu de mal à son voisin » contredit un enseignement du Prophète ﷺ ; ce n'est ni une conduite d'enfant ni un détail neutre, et « un peu de mal » peut se comprendre de travers (précédents : `pratique-sadaqa#r2`, `pratique-aid#r2`). Proposition (même clé) :
```json
{
  "type": "vrai_faux",
  "difficulte": 3,
  "prompt": "Le Prophète ﷺ a dit : le croyant ne fait pas de mal à son voisin.",
  "vrai": true,
  "feedback": "C'est vrai. Avec ses voisins, le croyant fait le bien."
}
```
  Si elle est acceptée : `rattacher` → fait 03, `vrai-faux` (inchangé).

Aucune réécriture ne prend la clé d'une question b : la question « Jibril a souvent recommandé les voisins… » a été retirée du lot avant écriture pour laisser sa clé à `#r1`.

## Refus
« À quel compagnon le Prophète ﷺ a-t-il donné le conseil de la soupe ? » (paroles prêtées au Prophète ﷺ avec d'autres compagnons : remplacé par le vrai/faux b02). Une situation « voisine chargée dans l'escalier » (déjà `pratique-sadaqa#b05` : remplacée par la porte de l'immeuble, b09). « Les voisins héritent » en vrai/faux.

## Répartition
13 questions de révision : situation 8 (61 %), vrai-faux 4 (30 %, tous VRAI), sens 1 · difficulté 1 : 4, 2 : 5, 3 : 4. Leçon de conduite : plus de 25 % de situations accepté.

## Vérification par script
`/tmp/lot5c/verifier.py` (même calcul que la base : trigrammes, énoncé ≥ 0,45 **et** réponse ≥ 0,5, contre tous les lots, le pilote, toutes les `#q`/`#r` des leçons, `assets/arabe/questions.json` et les réécritures proposées) : **OK**. Versement testé hors dépôt (`verser_lot.py` copié dans `/tmp/lot5c/essai`).

## Points pour le comité
- [ ] Réécritures de `#q`, `#r1`, `#r2` ci-dessus.
- [ ] Traductions de sens des trois hadiths (agent Sources).
