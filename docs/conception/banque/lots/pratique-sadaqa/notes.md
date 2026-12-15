# Lot « La sadaqa » (pratique-sadaqa, niveau 4 · arbre en fleurs)

*Agents Sources, Scénario et Pédagogue, 15 décembre 2026. Faits : `faits.json` (14, tous `verifie` : 8 de fond, 6 tirés de la leçon). Questions : `questions.json` (11 nouvelles, b01 à b11) ; `#q`, `#r1`, `#r2` rattachées.*

## Vérifications (rôle Sources)

| Référence | Vérification | Résultat |
| --- | --- | --- |
| 2:261 | `versets.json` et `traduction_fr.json` (Hamidullah), copiés par script | « ressemblent à un grain d’où naissent sept épis, à cent grains l’épi » |
| Muslim 2588 | [sunnah.com/muslim:2588](https://sunnah.com/muslim:2588) : livre 45 hadith 90, Abu Hurayra | « مَا نَقَصَتْ صَدَقَةٌ مِنْ مَالٍ ». Exact |
| al-Bukhari 2989 | [sunnah.com/bukhari:2989](https://sunnah.com/bukhari:2989) : livre 56 hadith 198, Abu Hurayra | « وَيُعِينُ الرَّجُلَ عَلَى دَابَّتِهِ … أَوْ يَرْفَعُ عَلَيْهَا مَتَاعَهُ صَدَقَةٌ، وَالْكَلِمَةُ الطَّيِّبَةُ صَدَقَةٌ … وَيُمِيطُ الأَذَى عَنِ الطَّرِيقِ صَدَقَةٌ ». Exact |
| at-Tirmidhi 1956 | [sunnah.com/tirmidhi:1956](https://sunnah.com/tirmidhi:1956) : livre 27 hadith 62, Abu Dharr | « تَبَسُّمُكَ فِي وَجْهِ أَخِيكَ لَكَ صَدَقَةٌ ». At-Tirmidhi : « حَسَنٌ غَرِيبٌ » ; la page affiche « Hasan (Darussalam) », **pas** le jugement d'al-Albani |

## Références de la leçon à corriger
1. at-Tirmidhi 1956 : la note dit « hasan par at-Tirmidhi, sahih par al-Albani ». Écrire « hasan gharib selon at-Tirmidhi ; hasan (Dar as-Salam) » ; « sahih selon al-Albani » à confirmer par le comité (non affiché sur sunnah.com).
2. al-Bukhari 2989 : le hadith dit « ce qui gêne » (الأذى) ; l'histoire dit « **une pierre** ». Proposition pour l'histoire : « Enlever du chemin ce qui gêne, c'est une sadaqa. » (Le fait 08 suit le hadith.)
3. Préciser les livres et numéros internes (Muslim : livre 45 hadith 90 ; al-Bukhari : livre 56 hadith 198 ; at-Tirmidhi : livre 27 hadith 62).

## Sensibilités
- La zakat (obligation des adultes, niveau 5) n'est jamais mélangée à la sadaqa : pas en mauvaise réponse (à moitié vraie).
- « Ton frère » (1956) devient « quelqu'un » : aucun frère de famille.
- Muslim 2588 : rien sur « comment » la sadaqa ne diminue pas (bénédiction) ; pas de « on devient riche ».
- Rien de dangereux à enlever du chemin (b06 : un caillou).

## Questions existantes
- `#q` (quoi) : faits 09, 10. **À réécrire** : l'énoncé commence par « D'après le Prophète ﷺ, lequel… » et les mauvaises réponses (« Gagner une course », « Avoir un nouveau jouet ») deviennent des enseignements faux prêtés au Prophète ﷺ (règle du 14 décembre ; précédent : `coran-reve-youssouf#q`). Proposition (situation) :
  ```json
  {
    "prompt": "Un copain est triste, et tu n'as rien à lui donner. Quelle sadaqa peux-tu lui faire ?",
    "choices": [
      { "text": "Lui sourire", "correct": true, "feedback": "Bravo ! Même un sourire est une sadaqa." },
      { "text": "Attendre d'avoir des sous", "correct": false, "feedback": "Pas besoin de sous ! Quelle sadaqa ne coûte rien ?" },
      { "text": "Partir sans le regarder", "correct": false, "feedback": "Il resterait triste. Quelle sadaqa ne coûte rien ?" }
    ]
  }
  ```
  Si elle est acceptée : `rattacher` → faits 09, 10, `situation` (clé libre).
- `#r1` (quoi) : faits 02, 03, 04. **À réécrire** : « À quoi ressemble celui qui donne pour Allah ? » demande l'image du Coran ; les mauvaises réponses (« un arbre qui perd ses feuilles », « une rivière ») prêtent au Coran une autre image (précédent : `creation-fourmi-abeille#r1`). Proposition :
  ```json
  {
    "type": "vrai_faux",
    "difficulte": 2,
    "prompt": "Dans le Coran, celui qui donne pour Allah ressemble à une graine aux sept épis.",
    "vrai": true,
    "feedback": "C'est vrai ! Et chaque épi porte cent grains : ce qu'on donne grandit."
  }
  ```
  Si elle est acceptée : `rattacher` → faits 02, 03, 04, `vrai-faux` (clé libre ; b02 est sur le fait 04).
- `#r2` (vrai-faux) : fait 05. **À réécrire** : « La sadaqa diminue ce qu'on a » (faux) est à moitié vrai pour un enfant (deux biscuits, puis un) et ce n'est ni une conduite ni un détail neutre. Proposition (même clé) :
  ```json
  {
    "type": "vrai_faux",
    "difficulte": 3,
    "prompt": "Le Prophète ﷺ a dit que la sadaqa ne diminue pas ce qu'on a.",
    "vrai": true,
    "feedback": "C'est vrai : donner pour Allah ne diminue pas ce qu'on a."
  }
  ```
Aucune réécriture ne prend la clé d'une question b (rien à retirer).

## Refus
« Combien d'épis ? », « Combien de grains ? » (mauvaises réponses = autre nombre prêté au Coran). Une situation et un vrai/faux pour chaque exemple du hadith : trop proches entre eux (« … c'est une sadaqa », répétitions à 0,51) ; l'aide à porter n'a qu'une situation (b05). « Mamie revient des courses » : répétait `bon-caractere-aider-maison#b08` (0,52) : remplacé par une voisine. « La zakat » en mauvaise réponse (à moitié vrai). Une parole gentille qui ment (« ton dessin est beau »).

## Répartition (11 questions de révision)
vrai-faux 4 (36 %, tous VRAI), situation 4 (36 %), quoi, intrus, sens 1 chacun · difficulté 1 : 5, 2 : 3, 3 : 3.

## Vérification par script
`/tmp/lot4pb/verifier.py` : **OK** (répétitions comprises, avec les trois réécritures proposées). Plus proche : b03 ~ `bon-caractere-ne-pas-se-moquer#b07` (0,41). Versement testé hors dépôt (14 faits, 11 questions, 3 rattachées).

## Points pour le comité
- [ ] at-Tirmidhi 1956 : jugement d'al-Albani.
- [ ] « Une pierre » de l'histoire contre « ce qui gêne » du hadith.
- [ ] Réécritures de `#q`, `#r1`, `#r2` ci-dessus.
- [ ] Traductions de sens (agent Sources).
