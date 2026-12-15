# Banque, étape 5 : lot « Quraych » (`coran-quraych`)

*Rôles Sources, Scénario et Pédagogue, 15 décembre 2026. Niveau 4 (arbre en fleurs). Fichiers : `faits.json` (13 faits : 12 `verifie`, 1 `a_verifier`), `questions.json` (8 questions de révision, b01 à b08 ; `#q`, `#r1`, `#r2` rattachées).*

## Ce qui a été vérifié

| Référence | Vérification | Résultat |
| --- | --- | --- |
| Quraych (106), versets 1-4 | Arabe (`assets/quran/106.json`) et Hamidullah (`cites/traduction_fr.json`) copiés par script ; notes de Hamidullah lues dans `traduction_fr/106.json` | 3 : « Qu’ils adorent donc le Seigneur de cette Maison (la Kaaba). » ; 4 : « qui les a nourris contre la faim et rassurés de la crainte! » ; note [1098] : « Les Coraïch: habitants de la Mecque » ; note [1099] : « En hiver: vers le Yémen. En été: vers la Syrie. » |
| As-Sa'di sur 106:1 | [quran.com](https://quran.com/en/106:1/tafsirs/ar-tafseer-al-saddi) : « وانتظام رحلتهم في الشتاء لليمن، والصيف للشام » ; « لأجل التجارة والمكاسب » ; « فعلنا ما فعلنا بأصحاب الفيل لأجل قريش وأمنهم » | Hiver / Yémen, été / Cham ; le commerce ; le lien avec al-Fil |
| As-Sa'di sur 106:3 | [quran.com](https://quran.com/en/106:3/tafsirs/ar-tafseer-al-saddi) : « ليوحدوه ويخلصوا له العبادة » ; « ولهذا أمرهم الله بالشكر » | Adorer Allah seul ; remercier |

## Références de la leçon à corriger

1. Note coran : ajouter la note [1099] de Hamidullah (hiver : Yémen ; été : « la Syrie ») à côté d'as-Sa'di.
2. Histoire : « Elles rapportaient **de la nourriture** et des marchandises » : as-Sa'di dit « pour le commerce et les gains ». C'est un résumé proche ; à confirmer par le comité (aucune question n'y porte).
3. **Mission** : « Ce soir, **avant de manger**, dis : al-hamdu lillah, Allah m'a nourri. » La leçon `pratique-invocation-repas` enseigne Bismillah avant le repas (et al-hamdu lillah après). Proposition à l'agent Scénario : « Ce soir, **après le repas**, dis : al-hamdu lillah, Allah m'a nourri. » Fait 13 `a_verifier`, sans question.

## Questions existantes à réécrire

- **`#q`** (« Que demande Allah aux Qouraych dans cette sourate ? ») : les mauvaises réponses « De voyager encore plus » et « De quitter La Mecque » **prêtent à Allah des demandes qu'Il n'a pas faites** (cas `coran-al-kawthar#r1`, réécrit au niveau 3). Réécriture proposée, en vrai/faux à deux choix (modèle : `croire-les-livres#q`), avec le verset 3 mot pour mot :

```json
{
  "prompt": "La sourate Quraych dit : « Qu’ils adorent donc le Seigneur de cette Maison (la Kaaba). » Est-ce vrai ?",
  "choices": [
    {
      "text": "C'est vrai",
      "correct": true,
      "feedback": "Oui ! Celui qui les nourrit et les protège mérite d'être adoré."
    },
    {
      "text": "C'est faux",
      "correct": false,
      "feedback": "Écoute encore la sourate : qui doivent-ils adorer ?"
    }
  ]
}
```
  Fait 07. Type à passer de `quoi` à **`vrai-faux`** dans `rattacher` si la réécriture est acceptée ; la clé (07, vrai-faux) est libre (aucune question b ne la prend). Aucune répétition calculée.
- `#r1` → fait 02 : type corrigé de `quoi` en **`ou-quand`**. Conforme (« Vers le Cham » en mauvaise réponse : c'est l'été, donc faux pour l'hiver).
- `#r2` → faits 05, 06 (`vrai-faux`, « vrai ») : conforme.

## Choix faits pour les faits

- 13 faits : les Qouraych à La Mecque ; hiver / Yémen ; été / Cham ; le commerce ; nourris contre la faim ; rassurés de la crainte ; adorer le Seigneur de cette Maison ; « cette Maison » = la Kaaba ; quatre versets ; après al-Fil ; remercier (as-Sa'di) ; deux faits de conduite (le frigo plein ; la mission, `a_verifier`).
- **Non retenus** : la question discutée « al-Fil et Quraych forment-elles une seule sourate ? » (avis divergents) ; ce que rapportaient les caravanes (« nourriture » : résumé).

## Questions (8)

| Type | Diff. 1 | Diff. 2 | Diff. 3 | Total |
| --- | --- | --- | --- | --- |
| vrai-faux | b07 | b04 | | 2 |
| combien | b03 | | | 1 |
| situation | b06 | | | 1 |
| sens | | b02 | | 1 |
| qui | | b08 | | 1 |
| ou-quand | | | b01 | 1 |
| quoi | | | b05 | 1 |
| **Total** | **3** | **3** | **2** | **8** |

- Aucun type au-dessus de 25 %. Les 2 vrai/faux sont « vrai ».
- b01 (l'été) a été écrit avec « Le voyage vers… » pour ne pas répéter `#r1` (l'hiver).

## Ce que j'ai refusé d'écrire

| Question écartée | Raison |
| --- | --- |
| « La sourate Quraych a quatre versets » (vrai/faux) | Répéterait `coran-al-ikhlas#b01` (« … a quatre versets », vrai). b03 en « combien ». |
| « Contre quoi Allah les a-t-Il nourris ? » (quoi) | Mauvaises réponses = ce qu'Allah n'a pas dit (cas `#q`). |
| « Que rapportaient les caravanes ? » | « Nourriture » est un résumé de la leçon, pas d'as-Sa'di. |
| Situation « avant de manger, que dis-tu ? » | Mission `a_verifier` (Bismillah avant le repas). |
| Vrai/faux qui cite le verset 3 | La clé (07, vrai-faux) est réservée à la réécriture de `#q`. |

## Questions dont je doute

1. **b05** (le commerce) : « La guerre » en mauvaise réponse ; les caravanes ne partaient pas pour la guerre (as-Sa'di : commerce). Difficulté 3.
2. **b03** : même forme que les « combien » d'al-Kawthar et d'al-Falaq, mais autre réponse (« Quatre ») : pas une répétition.
3. **b06** : la bonne réponse « Al-hamdu lillah : merci, Allah ! » ressemble à la situation d'an-Nasr (b06), mais l'énoncé est tout autre.

## Vérification par script

`/tmp/n4lots/verifier.py` : tout passe. Aucune répétition avec la banque, les lots (niveaux 1 à 4), le pilote, les révisions, l'arabe ni les réécritures proposées. `verser_lot.py` passe (essai hors du dépôt).

## Points pour le comité

- [ ] `#q` : demandes prêtées à Allah ; réécriture en vrai/faux ci-dessus.
- [ ] Mission : al-hamdu lillah « avant de manger » ou « après le repas ».
- [ ] « De la nourriture » dans l'histoire (as-Sa'di : le commerce).
- [ ] Traductions de sens d'as-Sa'di écrites par l'agent.
