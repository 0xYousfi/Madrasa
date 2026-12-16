# Banque, étape 5 : lot « At-Takathur » (`coran-at-takathur`)

*Rôles Sources, Scénario et Pédagogue, 16 décembre 2026. Niveau 5. Fichiers : `faits.json` (10 faits : 9 `verifie`, 1 `a_verifier`), `questions.json` (8 questions de révision, b01 à b08 ; `#q`, `#r1`, `#r2` rattachées).*

## Rien qui fait peur

Les versets 2 (les tombes) et 6-7 (la Fournaise) ne sont jamais cités ni questionnés. Le verset 8 (« interrogés… sur les délices ») reste seulement dans `#r2`, déjà dans la leçon (fait 04, `sensible`) : aucune nouvelle question n'en parle.

## Ce qui a été vérifié

| Référence | Vérification | Résultat |
| --- | --- | --- |
| At-Takathur (102), versets 1 et 8 | Arabe et Hamidullah copiés par script | 1 : « La course aux richesses vous distrait, » ; 8 : « Puis, assurément, vous serez interrogés, ce jour-là, sur les délices. » |
| Sahih Muslim 2958a | [sunnah.com/muslim:2958a](https://sunnah.com/muslim:2958a) : Kitab az-Zuhd wa ar-Raqa'iq, livre 55 hadith 4 (USC-MSA 42/7061), Mutarrif d'après son père. Fragments relus : « أَلْهَاكُمُ التَّكَاثُرُ », « يَقُولُ ابْنُ آدَمَ مَالِي مَالِي », « وَهَلْ لَكَ يَا ابْنَ آدَمَ مِنْ مَالِكَ إِلاَّ مَا », « أَكَلْتَ فَأَفْنَيْتَ », « لَبِسْتَ فَأَبْلَيْتَ », « تَصَدَّقْتَ فَأَمْضَيْتَ » | Exact |
| As-Sa'di sur 102:1 | **Non relu** (quran.com sans réponse pendant la session) | Fait 03 `a_verifier` (seul `#r1` s'y appuie) |

## Références de la leçon à corriger

1. Muslim 2958 → **2958a** (sunnah.com ; livre 55 hadith 4) ; « Numéro vérifié (sunnah.com, recherche) » → « relu sur sunnah.com ».
2. La fiche `docs/verification/coran-at-takathur.md` cite encore l'ancienne phrase « vous serez interrogés sur les bienfaits » : la leçon cite maintenant Hamidullah (« sur les délices ») ; mettre la fiche à jour.

## Questions existantes

- `#q` (« Qu'est-ce qui est vraiment à nous, selon le Prophète ﷺ ? ») → fait 07 (`quoi`). **À réécrire** : les mauvaises réponses « Tout ce qu'on garde dans sa chambre » et « Ce qu'on a de plus que les autres » sont des réponses à « selon le Prophète ﷺ » : elles lui prêtent un enseignement faux (règle du 14 décembre ; cas `croire-prophetes-messagers#r1`, niveau 3). Réécriture proposée, en situation (la clé (07, vrai-faux) est prise par b04) :

```json
{
  "prompt": "Le Prophète ﷺ a dit ce qui est vraiment à nous. Ce soir, que fais-tu pour en avoir plus ?",
  "choices": [
    { "text": "Je donne une part de mon goûter", "correct": true, "feedback": "Oui ! Ce qu'on donne est vraiment à nous." },
    { "text": "Je cache mes jouets sous le lit", "correct": false, "feedback": "Ce qu'on cache reste dans la chambre. Qu'est-ce qui est vraiment à nous ?" },
    { "text": "Je compte mes cartes", "correct": false, "feedback": "Compter, c'est la course de la sourate ! Et donner ?" }
  ]
}
```
  Type à passer de `quoi` à **`situation`** dans `rattacher` si la réécriture est acceptée ; la clé (07, situation) est libre.
- `#r1` → fait 03 (`sens`) : « Attendre la victoire d'Allah » et « Jurer par le temps qui passe » sont les sens d'autres sourates, pas des enseignements faux. Conforme.
- `#r2` → fait 04 (`vrai-faux`, vrai) : verset 8 cité entre guillemets ; conforme. Le comité dit si ce verset reste questionné au niveau 5 (pas de peur, mais le Jour dernier).

## Questions (8)

| Type | Diff. 1 | Diff. 2 | Diff. 3 | Total |
| --- | --- | --- | --- | --- |
| vrai-faux | b01 | b02, b04 | b03 | 4 (50 %) |
| situation | b05 | b06 | b07 | 3 (38 %) |
| combien | b08 | | | 1 |

Tous les vrai/faux sont « vrai ». b01 cite 102:1 mot pour mot (virgule de Hamidullah). b03 et b04 sont des paroles du Prophète ﷺ en vrai/faux VRAI (au discours indirect pour b04).

## Ce que j'ai refusé d'écrire

| Question écartée | Raison |
| --- | --- |
| « Que dit l'homme, d'après le Prophète ﷺ ? » (parole, choix) | Mauvaises réponses = paroles prêtées dans un enseignement du Prophète ﷺ : b03 en vrai/faux. |
| Les tombes, la Fournaise, « Vous saurez bientôt » | Peur. |
| « Sur quoi serez-vous interrogés ? » | Jour dernier ; déjà `#r2`. |
| Le visiteur (père de Mutarrif) | Pas dans la leçon. |

## Vérification par script

`/tmp/n5lots/verifier.py` : tout passe (contre tous les lots, dont ceux du niveau 5, le pilote, toutes les `#q`/`#r` et l'arabe).

## Points pour le comité

- [ ] `#q` : réécriture proposée ci-dessus.
- [ ] Fait 03 : sens d'as-Sa'di à relire.
- [ ] `#r2` : verset 8 questionné au niveau 5 ?
- [ ] Traductions de sens de Muslim 2958a (agent Sources).
