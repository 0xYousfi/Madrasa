# Banque, étape 5 : lot « Le destin » (`croire-destin`)

*Rôles Sources, Scénario et Pédagogue, 16 décembre 2026. Niveau 5. Fichiers : `faits.json` (14 faits, tous `verifie`), `questions.json` (11 questions de révision, b01 à b11 ; `#q`, `#r1`, `#r2` rattachées).*

**Règle suivie :** le destin sans rien de discuté entre écoles (libre arbitre, comment le destin est écrit, « son mal »), et sans rien qui culpabilise ou fait peur. Les questions portent sur ce que la leçon enseigne : le sixième pilier, Allah sait tout, 54:49, et le hadith de l'effort (Muslim 2664) : chercher l'utile, demander l'aide d'Allah, ne pas baisser les bras, ne pas dire « si seulement », dire la formule.

## Ce qui a été vérifié

| Référence de la leçon | Vérification | Résultat |
| --- | --- | --- |
| Sahih Muslim 8 | [sunnah.com/muslim:8a](https://sunnah.com/muslim:8a) (livre 1 hadith 1) : « وَتُؤْمِنَ بِالْقَدَرِ خَيْرِهِ وَشَرِّهِ » | Exact ; écrire **8a** |
| Sahih Muslim 2664 | [sunnah.com/muslim:2664](https://sunnah.com/muslim:2664) : Kitab al-Qadar, livre 46 hadith 52, Abu Hurayra. Relu : « احْرِصْ عَلَى مَا يَنْفَعُكَ وَاسْتَعِنْ بِاللَّهِ وَلاَ تَعْجِزْ » ; « لَوْ » ; « قَدَرُ اللَّهِ وَمَا شَاءَ فَعَلَ » ; « فَإِنَّ لَوْ تَفْتَحُ عَمَلَ الشَّيْطَانِ » | Exact. Le texte de sunnah.com porte **قَدَرُ اللَّهِ** (qadarou Llah) ; la leçon écrit « qaddara Llahou » (قَدَّرَ, autre lecture connue) : au comité |
| al-Qamar 54:49 | Hamidullah : « Nous avons créé toute chose avec mesure, » | Conforme |
| al-Hadid 57:22 | Hamidullah : « Nul malheur n’atteint la terre ni vos personnes, qui ne soit enregistré dans un Livre avant que Nous ne l’ayons créé… » | Conforme. La note de la leçon (« inscrit », « avant que Nous ne le créions ») n'est pas mot pour mot Hamidullah : sans guillemets, c'est acceptable ; sens d'as-Sa'di (« la science d'Allah qui précède ») non relu ici |

## Références de la leçon à corriger

1. Muslim 8 → « 8a (sunnah.com ; livre 1 hadith 1) » ; Muslim 2664 → « livre 46 hadith 52 » ; retirer « (sunnah.com, recherche) ».
2. Note de 57:22 : la citer en Hamidullah (« Nul malheur n’atteint la terre ni vos personnes, qui ne soit enregistré dans un Livre avant que Nous ne l’ayons créé ») ou la laisser en résumé, sans guillemets.
3. Formule : qaddara Llahou / qadarou Llahi : au comité (et à l'Enseignant d'arabe).

## Choix faits pour les faits

- 10 faits de fond : sixième pilier, Allah sait tout (sens de 57:22), 54:49 mot pour mot, les quatre consignes de Muslim 2664, la formule et son sens, la valeur.
- 4 faits de conduite : pique-nique sous la pluie, dessin raté, dictée, match perdu.
- **Non retenus** : « le croyant fort est meilleur… que le croyant faible » (début de 2664 : pas dans la leçon, et peut faire honte) ; « لو ouvre la porte au Chaytane » (pas questionné) ; le mot « malheur » de 57:22 ; « le bien comme le mal » du destin.

## Questions (11)

| Type | Diff. 1 | Diff. 2 | Diff. 3 | Total |
| --- | --- | --- | --- | --- |
| vrai-faux | b01, b11 | b08 | b03, b07, b10 | 6 |
| situation | b04 | b05, b06 |  | 3 |
| quoi |  | b02 |  | 1 |
| sens |  | b09 |  | 1 |
| **Total** | **3** | **5** | **3** | **11** |

- Les 6 vrai/faux sont « vrai ».
- b02 : les mauvaises réponses sont les piliers de l'islam (vrais, mais pas de la foi).
- b06 : la mauvaise réponse « Je ne révise pas : c'est le destin » est la confusion que le conseil aux parents veut éviter ; son retour corrige sans gronder. « Je demande l'aide d'Allah, sans réviser » : le retour dit que demander est bien, mais qu'il faut aussi l'effort (les deux sont dans le même hadith).
- b09 : les mauvaises réponses sont d'autres formules vraies (bismillah, soubhana Llah…), chacune nommée dans le retour : aucune phrase fausse sur Allah.
- Rattachées : `#q` → faits 08, 07 (`parole`, inchangé) ; `#r1` → faits 05, 04 (`complete` → **`vrai-faux`**, voir la réécriture) ; `#r2` → fait 02 (`vrai-faux`).

## Questions existantes à réécrire (propositions)

**`#q`** (« Que dit-on quand quelque chose ne marche pas ? ») : gardée. Les mauvaises réponses sont des paroles d'enfant ; le retour de « Si seulement… » rappelle le hadith.

**`#r1`** : « Le Prophète ﷺ a dit : cherche ce qui t'est utile, et demande… quoi ? » ; « L'aide d'un ami », « L'aide d'un grand » complètent une parole du Prophète ﷺ par des mots qu'il n'a pas dits. Proposition, vraie :

```json
{
  "type": "vrai_faux",
  "difficulte": 2,
  "prompt": "Le Prophète ﷺ a dit : cherche ce qui t'est utile, et demande l'aide d'Allah.",
  "vrai": true,
  "feedback": "C'est vrai. Et ne baisse pas les bras !"
}
```

Faits 05, 04, type `vrai-faux`. Aucune question b n'a cette clé : **rien à retirer**. Même nombre de mots que l'énoncé actuel (15, 17 si on compte les élisions).

**`#r2`** (« Allah sait tout, avant même que ça arrive. », vrai) : gardée.

## Ce que j'ai refusé d'écrire

| Question écartée | Raison |
| --- | --- |
| « Qui a tout écrit ? », « Où est écrit le destin ? » | Ghayb, et débat possible (le Livre, la Table gardée) : hors leçon. |
| « Le destin, c'est le bien et le mal : vrai ? » | « Son mal » : sujet discuté et inquiétant à 7 ans. |
| « Le destin veut dire qu'on ne fait rien : vrai/faux faux » | Phrase fausse sur la foi à faire lire ; l'idée est prise en situation (b06). |
| « Complète : cherche ce qui t'est … » | Parole du Prophète ﷺ complétée par un mot faux. |
| « Le croyant fort est meilleur… » | Hors leçon ; un enfant qui se sent « faible » culpabiliserait. |

## Questions dont je doute

1. **b04** : la mauvaise réponse « Je me fâche contre la pluie » : retour « La pluie vient d'Allah », sans parler du hadith sur le vent.
2. **b05** proche de `pratique-sadaqa#b03` par l'énoncé (0,53), réponses différentes.
3. **b09** : la formule écrite comme dans la leçon (qaddara Llahou) ; si le comité choisit « qadarou Llah », b04, b08, b09, b10 et `#q` changent ensemble.

## Vérification par script

`/home/claude/build5/verif.py` (hors dépôt) : tout passe ; fait 09 raccourci (16 mots au premier jet). Répétitions contre tous les lots (niveau 5 compris), les leçons et l'arabe : **aucune** ; b01/b02 proches entre eux (0,61), réponses différentes.

## Points pour le comité

- [ ] Formule : « qaddara Llahou » (leçon) ou « qadarou Llah » (texte de Muslim 2664 sur sunnah.com).
- [ ] Réécriture de `#r1`.
- [ ] Fait 02 : sens d'as-Sa'di sur 57:22 à relire.
- [ ] Traductions de sens du hadith écrites par l'agent ; traduction de la formule (« Il fait ce qu'Il veut » / « ce qu'Il a voulu, Il l'a fait »).
