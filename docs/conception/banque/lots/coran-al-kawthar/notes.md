# Banque, étape 5 : lot « Al-Kawthar » (`coran-al-kawthar`)

*Rôles Sources, Scénario et Pédagogue, 15 décembre 2026. Niveau 3 (jeune arbre). Fichiers : `faits.json` (14 faits : 13 `verifie`, 1 `a_verifier`), `questions.json` (10 questions de révision, b01 à b10 ; `#q`, `#r1`, `#r2` rattachées).*

## Ce qui a été vérifié

| Référence | Vérification | Résultat |
| --- | --- | --- |
| Al-Kawthar (108), versets 1-3 | Arabe (`assets/quran/108.json`) et Hamidullah (`cites/traduction_fr.json`) copiés par script | 1 : « Nous t’avons certes, accordé l’Abondance. » ; 2 : « Accomplis la Ṣalāt pour ton Seigneur et sacrifie. » ; 3 : « Celui qui te hait sera certes, sans postérité. » |
| Hadith d'Anas | [sunnah.com/muslim:400a](https://sunnah.com/muslim:400a) (Kitab as-Salat, livre 4 hadith 56) : « ثُمَّ رَفَعَ رَأْسَهُ مُتَبَسِّمًا » ; « أُنْزِلَتْ عَلَىَّ آنِفًا سُورَةٌ » ; « أَتَدْرُونَ مَا الْكَوْثَرُ » ; « فَإِنَّهُ نَهْرٌ وَعَدَنِيهِ رَبِّي عَلَيْهِ خَيْرٌ كَثِيرٌ » | Exact. **Numéro : 400a** (sunnah.com). Le texte ne dit **pas** « au Paradis » ; la suite parle du bassin, du Jour de la Résurrection et de gens écartés (non questionnée) |
| « Au Paradis » | [sunnah.com/bukhari:6581](https://sunnah.com/bukhari:6581) (ar-Riqaq, livre 81 hadith 169, Anas) : « بَيْنَمَا أَنَا أَسِيرُ فِي الْجَنَّةِ إِذَا أَنَا بِنَهَرٍ » … « هَذَا الْكَوْثَرُ » | Appuie « un fleuve au Paradis » (histoire, `#q`). Source **à ajouter** à la leçon |
| As-Sa'di sur 108:1 et 108:2 | [108:1](https://quran.com/en/108:1/tafsirs/ar-tafseer-al-saddi) : « أي: الخير الكثير » ; [108:2](https://quran.com/en/108:2/tafsirs/ar-tafseer-al-saddi) : « ولما ذكر منته عليه، أمره بشكرها » | Appuie « beaucoup de bien » et « on remercie Allah en priant ». Sur 108:1, as-Sa'di place le fleuve « le Jour de la Résurrection » (ce qu'Allah lui donnera) |

## Références de la leçon à corriger

1. « Sahih Muslim 400 » → **Sahih Muslim 400a** (sunnah.com).
2. Ajouter **Sahih al-Bukhari 6581** (Anas) pour « C'est un fleuve au Paradis » : Muslim 400a seul ne le dit pas.
3. Note de la source hadith : les paroles du Prophète ﷺ entre guillemets (« Une sourate vient de m'être révélée », « C'est un fleuve que mon Seigneur m'a promis… ») sont des traductions de l'agent, pas fixées par le comité ; l'histoire, elle, est bien au discours indirect.

## Questions existantes à réécrire

- **`#r1`** (« Dans la sourate al-Kawthar, que demande Allah au Prophète ﷺ pour Le remercier ? ») : les mauvaises réponses « De jeûner toute une journée » et « De donner tous ses biens » **prêtent à Allah une demande qu'Il n'a pas faite** dans cette sourate (règle du 14 décembre, cas al-Amin et al-Falaq) ; et « donner ses biens » est à moitié vrai (le sacrifice du verset 2 est, selon as-Sa'di, « إخراج للمال »). Réécriture proposée :

```json
{
  "type": "vrai_faux",
  "difficulte": 2,
  "prompt": "Dans la sourate al-Kawthar, Allah demande au Prophète ﷺ de prier pour son Seigneur.",
  "vrai": true,
  "feedback": "C'est vrai ! Allah lui a donné beaucoup : il Le remercie en priant."
}
```
  Faits 03, 04. Type à passer de `quoi` à `vrai-faux` dans `rattacher` si la réécriture est acceptée (clé (03, vrai-faux) libre : aucune question b ne la prend). Aucune répétition calculée.
- `#q` → faits 08, 10, 09 (`quoi`) : conforme, une fois al-Bukhari 6581 ajouté. `#r2` → faits 05, 06 (`vrai-faux`) : conforme.

## Choix faits pour les faits

- 14 faits : trois versets ; l'Abondance (v. 1) ; prier pour son Seigneur (v. 2) ; prier = remercier (as-Sa'di) ; cinq faits de Muslim 400a (le sourire, la sourate descendue, la question, le fleuve promis, beaucoup de bien) ; « au Paradis » (6581) ; trois faits de conduite (le cadeau, prier pour remercier, un merci chaque jour).
- **Fait 13 `a_verifier`** : « la plus petite sourate du Coran » (vraie en mots, à égalité en versets avec al-'Asr et an-Nasr) : aucune question.
- **Non retenus** : le sacrifice et le verset 3 (non expliqués par la leçon) ; la suite de Muslim 400a (bassin, Jour de la Résurrection, gens écartés : peur) ; la réponse des compagnons « Allah et Son Messager savent mieux » (absente de la leçon) ; toute description du fleuve (6581 : dômes de perles, musc : ghayb).

## Questions (10)

| Type | Diff. 1 | Diff. 2 | Diff. 3 | Total |
| --- | --- | --- | --- | --- |
| vrai-faux | b02 | b03, b08 | b09 | 4 (40 %) |
| situation | b06 | b07 | b10 | 3 (30 %) |
| combien | b01 | | | 1 |
| qui | | b04 | | 1 |
| ou-quand | | | b05 | 1 |
| **Total** | **3** | **4** | **3** | **10** |

- Les 4 vrai/faux sont « vrai ». b08 cite le verset 1 mot pour mot (Hamidullah), entre guillemets.
- Plus de 25 % de vrai/faux et de situations : exception déjà acceptée pour le Coran (niveaux 1 et 2).

## Ce que j'ai refusé d'écrire

| Question écartée | Raison |
| --- | --- |
| « Qu'a dit le Prophète ﷺ en levant la tête ? » (parole) | Mauvaises réponses = paroles inventées dans sa bouche. Remplacée par le vrai/faux b03. |
| « Que veut dire al-Kawthar ? » (sens) | Même idée et presque même réponse que `#q` ; « un fleuve » en mauvaise réponse serait à moitié vrai. |
| « Que demande Allah dans al-Kawthar ? » (choix) | Demandes fausses prêtées à Allah (voir `#r1`). |
| « Al-Kawthar a trois versets » (vrai/faux) | Répéterait `coran-al-ikhlas#b01` (« … a quatre versets », vrai) ; b01 (combien) suffit. |
| « Quand on reçoit beaucoup, on n'a pas à remercier Allah » (faux) | Vrai/faux « faux » qui parle d'Allah. |
| Tout sur le sacrifice, le verset 3, le bassin | Non enseigné ; peur (Jour dernier). |

## Questions dont je doute

1. **b04** (qui a demandé ?) : les mauvaises réponses (Khadija, Halima, grand-père, oncle, un marchand) sont des personnes du chemin ; aucune n'a posé cette question. Facile ; difficulté 2.
2. **b05** (où ?) : « au Paradis » dépend d'al-Bukhari 6581, à ajouter à la leçon. Si le comité préfère s'en tenir à Muslim 400a, b05 sort et le fait 10 aussi.
3. **b06** : la bonne réponse ne dit pas « merci à Papi » ; c'est voulu (la leçon parle du merci à Allah ; le merci aux gens est dans `bon-caractere-merci`). Aucune mauvaise réponse ne parle de remercier Papi.
4. Ressemblance sous le seuil : b03 / `#r2` (énoncé 0,44, « vrai »).

## Vérification par script

`/tmp/l3work/verifier.py` (même calcul que `/tmp/lot2/verifier.py`, types du niveau 3, contrôles en plus : faits des questions rattachées `verifie`, `niveau_min` 3, aucun détail faible ni âge, ﷺ après « Muhammad ») : tout passe. Comparé avec toutes les questions b des lots (y compris les lots du niveau 3 déjà écrits), le pilote, toutes les `#q`/`#r` des leçons, `assets/arabe/questions.json` et les réécritures proposées : aucune répétition. `verser_lot.py` passe (essai hors du dépôt).

## Points pour le comité

- [ ] `#r1` : demandes fausses prêtées à Allah ; réécriture en vrai/faux ci-dessus.
- [ ] Ajouter al-Bukhari 6581 pour « au Paradis » (histoire, `#q`, b05) ; numéro Muslim 400a.
- [ ] Fait 13 : « la plus petite sourate du Coran » (formule de l'histoire).
- [ ] Traductions de sens (Muslim 400a, 6581, as-Sa'di) écrites par l'agent ; exception aux 25 %.
