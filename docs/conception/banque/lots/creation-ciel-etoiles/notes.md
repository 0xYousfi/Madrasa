# Banque, étape 5 : lot « Le ciel et les étoiles » (`creation-ciel-etoiles`)

*Rôles Sources, Scénario et Pédagogue, 16 décembre 2026. Niveau 5. Fichiers : `faits.json` (10 faits, tous `verifie`), `questions.json` (6 questions de révision, b01 à b06 ; `#q`, `#r1`, `#r2` rattachées).*

**Règles suivies :** rien d'astrologie (aucune mauvaise réponse ne fait dire aux étoiles l'avenir, le caractère ou la pluie) ; la fin de 67:5 (projectiles contre les diables, la Fournaise) n'est jamais citée ni questionnée. Peu de faits : la leçon en enseigne peu, on n'en ajoute pas.

## Ce qui a été vérifié

| Référence de la leçon | Vérification | Résultat |
| --- | --- | --- |
| al-Mulk 67:5 | Hamidullah : « Nous avons effectivement embelli le ciel le plus proche avec des lampes [des étoiles] dont Nous avons fait des projectiles pour lapider des diables et Nous leur avons préparé le châtiment de la Fournaise. » | Début cité mot pour mot dans l'histoire : conforme. La suite n'est jamais reprise |
| an-Nahl 16:16 | Hamidullah : « ainsi que des points de repère. Et au moyen des étoiles [les gens] se guident. » | Conforme |
| Sahih al-Bukhari 4569 | [sunnah.com/bukhari:4569](https://sunnah.com/bukhari:4569) : Kitab at-Tafsir, livre 65 hadith 91, Ibn 'Abbas (chez Maymuna). « فَلَمَّا كَانَ ثُلُثُ اللَّيْلِ الآخِرُ قَعَدَ فَنَظَرَ إِلَى السَّمَاءِ » puis il récite 3:190 | Exact. **« قَعَدَ » = il s'est assis (redressé, après avoir dormi)** ; l'histoire et la note disent « il se leva / s'est levé » (comme la traduction anglaise de sunnah.com, « got up ») : au comité |
| Al 'Imran 3:190 | Hamidullah : « … il y a certes des signes pour les doués d’intelligence, » | Conforme ; l'histoire dit « pour ceux qui réfléchissent » (sans guillemets : acceptable) |
| as-Sa'di sur 67:5, 16:16, 3:190 | Non relus dans ce lot | Les faits s'appuient sur Hamidullah |

## Références de la leçon à corriger

1. Al-Bukhari 4569 : ajouter « livre 65 hadith 91 » ; « il se leva » → « il s'assit » (قَعَدَ) dans la note, et dans l'histoire « le Prophète ﷺ s'est réveillé » ou « s'est assis » : au comité.
2. Histoire : « Autrefois, les voyageurs les regardaient pour savoir où aller » : appui 16:16 (« les gens se guident ») ; « voyageurs » = sens, à appuyer par as-Sa'di (non relu).

## Choix faits pour les faits

- 7 faits de fond : le ciel embelli d'étoiles, les « lampes », se guider par les étoiles, le Prophète ﷺ regarde le ciel la nuit, il récite un verset, 3:190 (création des cieux et de la terre ; la nuit et le jour) ; 1 fait de vocabulaire (tafakkur) ; 2 faits de conduite (dire soubhana Llah, penser à Allah en voyant le ciel).
- **Non retenus** : la fin de 67:5 (peur) ; « au dernier tiers de la nuit », la maison de Maymuna, les ablutions, le siwak, les onze rak'a (pas dans l'histoire) ; tout ce qui touche à l'astrologie (le conseil aux parents en parle ; rien n'est questionné).

## Questions (6)

| Type | Diff. 1 | Diff. 2 | Diff. 3 | Total |
| --- | --- | --- | --- | --- |
| vrai-faux | b01, b05 | b02 | b04 | 4 |
| quoi | b03 |  |  | 1 |
| situation |  |  | b06 | 1 |
| **Total** | **3** | **1** | **2** | **6** |

- Les 4 vrai/faux sont « vrai ». b03 : les mauvaises réponses (nuages, vent, vagues, oiseaux, sable) sont des choses de la nature, sans rien prêter au Coran ; l'énoncé ne commence pas par « D'après le Coran ».
- **« Que veut dire tafakkur ? » n'est pas écrite** : elle existe déjà dans `creation-soleil-lune#b06` (énoncé 0,77, réponse proche). Le fait 08 reste sans question.
- Rattachées : `#q` → faits 01, 03 (`quoi` → **`vrai-faux`**) ; `#r1` → faits 04, 05 (`quoi` → **`vrai-faux`**) ; `#r2` → fait 06 (`vrai-faux`).

## Questions existantes à réécrire (propositions)

**`#q`** : « À quoi servent les étoiles ? » ; « À chauffer la terre » est à moitié vrai (le Soleil est une étoile), et « À annoncer la pluie et le vent » frôle l'astrologie (la pluie attribuée aux étoiles). Proposition, deux choix :

```json
{
  "prompt": "Dans le Coran, les étoiles décorent le ciel et aident à trouver son chemin. Est-ce vrai ?",
  "choices": [
    { "text": "C'est vrai", "correct": true, "feedback": "Oui ! Des lampes dans la nuit, et des repères pour les voyageurs." },
    { "text": "C'est faux", "correct": false, "feedback": "Écoute encore : pense aux lampes, et aux voyageurs." }
  ]
}
```

Faits 01, 03, type `vrai-faux`. Aucune question b n'a la clé (01, `vrai-faux`) : **rien à retirer**.

**`#r1`** : « Une nuit, qu'a fait le Prophète ﷺ en se levant ? » ; « Il a compté les étoiles une par une », « Il a réveillé ses compagnons pour voyager » prêtent au Prophète ﷺ des gestes qu'il n'a pas faits. Proposition, vraie :

```json
{
  "type": "vrai_faux",
  "difficulte": 2,
  "prompt": "Une nuit, le Prophète ﷺ a regardé le ciel, puis il a récité un verset.",
  "vrai": true,
  "feedback": "C'est vrai. Un verset sur la création des cieux et de la terre."
}
```

Faits 04, 05, type `vrai-faux`. Aucune question b n'a la clé (04, `vrai-faux`) : **rien à retirer**. Elle évite « en se levant » (قَعَدَ).

**`#r2`** (« Le verset récité dit que la création des cieux et de la terre est un signe. », vrai) : gardée.

## Ce que j'ai refusé d'écrire

| Question écartée | Raison |
| --- | --- |
| « Avec quoi Allah a-t-Il embelli le ciel ? » (quoi) | Mauvaises réponses = choses fausses sur ce qu'Allah a fait. |
| « Qu'a fait le Prophète ﷺ cette nuit-là ? » | Gestes prêtés au Prophète ﷺ. |
| « Qui a regardé le ciel et récité un verset ? » (qui) | Compagnons à qui on prêterait le geste ; peut-être à moitié vrai. |
| Tout ce qui parle d'horoscope ou de « signes » du zodiaque | Astrologie, même en mauvaise réponse. |
| « Que veut dire tafakkur ? » | Existe déjà (`creation-soleil-lune#b06`). |
| Questions sur la fin de 67:5 | Peur. |

## Questions dont je doute

1. **b02** : citation avec les crochets de Hamidullah (« [les gens] ») : lisible pour un enfant ?
2. **b06** : « Je dis que c'est rien de spécial » (oral, sans « ne ») ; à corriger en « ce n'est rien » si l'administrateur préfère.

## Vérification par script

`/home/claude/build5/verif.py` : tout passe (fait 05 et b04 raccourcis au premier jet). Répétitions contre tous les lots (niveau 5 compris), les leçons, réécritures comprises, et l'arabe : **aucune**.

## Points pour le comité

- [ ] Réécritures de `#q` et `#r1`.
- [ ] « S'est levé » / « s'est assis » (قَعَدَ, al-Bukhari 4569).
- [ ] Sens d'as-Sa'di sur 16:16 (« les voyageurs ») à relire.
