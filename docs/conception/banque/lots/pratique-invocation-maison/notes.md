# Lot « L'invocation pour entrer et sortir de la maison » (pratique-invocation-maison, niveau 3 · jeune arbre)

*Agents Sources, Scénario et Pédagogue, 15 décembre 2026. Faits : `faits.json` (10, tous `verifie`). Questions : `questions.json` (7 nouvelles, b01 à b07) ; `#q`, `#r1`, `#r2` rattachées.*

## Vérifications (rôle Sources)

| Référence | Vérification | Résultat |
| --- | --- | --- |
| Entrer en mentionnant Allah | [sunnah.com/muslim:2018a](https://sunnah.com/muslim:2018a) (Jabir, livre 36 hadith 136) | Exact : « إِذَا دَخَلَ الرَّجُلُ بَيْتَهُ فَذَكَرَ اللَّهَ عِنْدَ دُخُولِهِ … قَالَ الشَّيْطَانُ لاَ مَبِيتَ لَكُمْ وَلاَ عَشَاءَ » |
| Sortir | [abudawud:5095](https://sunnah.com/abudawud:5095) (Anas, livre 43 hadith 323), sahih (al-Albani) | Exact : « بِسْمِ اللَّهِ تَوَكَّلْتُ عَلَى اللَّهِ لاَ حَوْلَ وَلاَ قُوَّةَ إِلاَّ بِاللَّهِ … يُقَالُ حِينَئِذٍ هُدِيتَ وَكُفِيتَ وَوُقِيتَ » |
| An-Nur 24:61 | `traduction_fr.json` (Hamidullah) | « Quand donc vous entrez dans des maisons, adressez-vous mutuellement des salutations venant d'Allah, bénies et agréables. » |

**Formules** : exactement celles de la leçon, dans son orthographe : « Bismillah » en entrant, « Bismillah, tawakkaltou 'ala Allah » en sortant, « as-salamou 'alaykoum ». La fin « La hawla wa la quwwata illa billah » (conseil aux parents) n'est jamais une mauvaise réponse.

## Références de la leçon à corriger
1. Muslim 2018 → « Muslim 2018a » (sunnah.com).
2. Abu Dawud 5095 : ajouter « livre 43 hadith 323 ». La leçon omet « suffi » (كُفِيتَ) et les chayatin qui s'écartent : omission permise, à noter.

## Sensibilités
- Le Chaytane : jamais décrit ; aucune question sur ce qui arrive si l'on oublie.
- « Il lui est dit » : le texte ne dit pas qui répond ; aucune question « qui répond ? » ni « que lui répond-on ? » en choix.
- Bismillah en entrant **chez les autres** : pas dans le texte (« بَيْتَهُ », chez lui) ; les situations restent à la maison de l'enfant.

## Questions existantes
- `#q` (parole) : fait 04. Conforme.
- `#r1` (quoi) : fait 02 + 01. Mauvaises réponses « On retrouve vite ses affaires perdues », « Les voisins viennent nous dire bonjour » : des bienfaits inventés, mais aucun n'est mis dans la bouche du Prophète ﷺ et les retours le disent (« Le Prophète ﷺ n'a pas parlé des affaires ») : gardée, à regarder par l'administrateur.
- `#r2` (vrai-faux) : fait 03 + 01. Conforme.

## Refus
« Que veut dire tawakkaltou 'ala Allah ? » : **répétition** de `coran-al-falaq#b07` (« Que veut dire le mot tawakkul ? » → « Compter sur Allah », énoncé 0,45, réponse 0,73) ; le fait 05 reste en appui. « Que veut dire Bismillah ? » (déjà dans `pratique-bismillah`) ; « Qui ne trouve pas de place chez nous ? » (même réponse que `#r1`) ; « Qu'as-tu oublié de dire en lançant ton cartable ? » (même conduite et même réponse que b01, et culpabilisant) ; « As-salamou 'alaykoum » en mauvaise réponse en entrant (à moitié vrai) ; « La hawla wa la quwwata illa billah » en mauvaise réponse en sortant (à moitié vrai) ; « Ce n'est pas grave, dis-le maintenant » dans un retour (pas de texte pour l'entrée).

## Répartition (7 questions de révision)
vrai-faux 3 (2 vrai, b07 faux sur une conduite), situation 2, ou-quand 1, complete 1 · difficulté 1 : 3, 2 : 2, 3 : 2. Lot court : deux formules, une conduite ; on n'a pas forcé.

## Vérification par script
`/tmp/lot3p/verifier.py` : **OK** (répétitions comprises, après retrait de la question de sens). La formule « Allahou akbar » en mauvaise réponse est acceptée par le script (ce n'est pas une affirmation sur Allah). Versement testé hors dépôt (10 faits, 7 questions, 3 rattachées).

## Points pour le comité
- [ ] b05 : « tu es guidé et protégé » est la parole du hadith (« هُدِيتَ … وَوُقِيتَ ») ; au Pédagogue : l'accord au masculin vise « celui qui sort », pas l'enfant.
- [ ] Fait 03 : « as-salamou 'alaykoum » pour « des salutations venant d'Allah » (24:61), selon as-Sa'di.
- [ ] `#r1` : bienfaits inventés en mauvaises réponses (voir plus haut).
- [ ] Traductions de sens (agent Sources).
