# Banque, étape 5 : lot « Le grand pardon de La Mecque » (`sira-grand-pardon`)

*Rôles Sources, Scénario et Pédagogue, 16 décembre 2026. Niveau 5. Fichiers : `faits.json` (13 faits : 10 `verifie`, 3 `a_verifier`), `questions.json` (7 questions de révision, b01 à b07 ; `#q`, `#r1`, `#r2` rattachées).*

## La décision du 14 décembre appliquée

« Que pensez-vous que je vais faire ? » et « Allez, vous êtes libres ! » (faibles avec ces mots) sont **absents** de tous les faits et de toutes les questions ; rappel dans les `ne_dit_pas`. « Il leur a pardonné » reste, comme résumé du narrateur (fait 10, décision du 14 décembre). Aucun combat n'est raconté ni questionné ; les idoles frappées au bâton ne sont pas de la violence contre des personnes.

## Découverte importante : la référence de « celui qui ferme sa porte »

La leçon (histoire, source, conseil aux parents) attribue « Il a fait annoncer : celui qui ferme sa porte est à l'abri » à **Sahih Muslim 1780**. Relu sur sunnah.com :
- **Muslim 1780a** (Abu Hurayra, livre 32 hadith 104) dit « مَنْ دَخَلَ دَارَ أَبِي سُفْيَانَ فَهُوَ آمِنٌ » (celui qui entre dans la maison d'Abou Soufyan est en sécurité) puis, en récit, « وَأَغْلَقَ النَّاسُ أَبْوَابَهُمْ » (les gens fermèrent leurs portes). La phrase « celui qui ferme sa porte » n'y est **pas**. **Muslim 1780b** (livre 32 hadith 105) non plus.
- La phrase est dans **Sunan Abi Dawud 3021** (Ibn 'Abbas, livre 20 hadith 94) : « وَمَنْ أَغْلَقَ عَلَيْهِ بَابَهُ فَهُوَ آمِنٌ », jugé **hasan par al-Albani** (« حسن م الجملة الأخيرة أبي هريرة »), et dans Abu Dawud 3022 (« أَغْلَقَ عَلَيْهِ دَارَهُ »), hasan (al-Albani).

Le fond reste authentique (hasan), mais la référence de la leçon est fausse. Fait 08 `a_verifier` : **aucune question** tant que le comité n'a pas corrigé la référence (leçon, `papi-portes`, conseil aux parents).

## Ce qui a été vérifié

| Référence | Vérification | Résultat |
| --- | --- | --- |
| Sahih al-Bukhari 4287 (Ibn Mas'ud) | [sunnah.com/bukhari:4287](https://sunnah.com/bukhari:4287) : al-Maghazi, livre 64 hadith 320. « دَخَلَ النَّبِيُّ ﷺ مَكَّةَ يَوْمَ الْفَتْحِ » ; « سِتُّونَ وَثَلاَثُمِائَةِ نُصُبٍ » ; « فَجَعَلَ يَطْعُنُهَا بِعُودٍ فِي يَدِهِ » ; « جَاءَ الْحَقُّ وَزَهَقَ الْبَاطِلُ » | Exact |
| Sahih al-Bukhari 4276 (Ibn 'Abbas) | [sunnah.com/bukhari:4276](https://sunnah.com/bukhari:4276) : livre 64 hadith 310. « وَمَعَهُ عَشَرَةُ آلاَفٍ » | Appui de « une grande armée » (`#r2`) et de « des années après la Hijra » |
| Sahih al-Bukhari 3560 ('Aïcha) | [sunnah.com/bukhari:3560](https://sunnah.com/bukhari:3560) : livre 61 hadith 69. « وَمَا انْتَقَمَ رَسُولُ اللَّهِ ﷺ لِنَفْسِهِ » ; « إِلاَّ أَنْ تُنْتَهَكَ حُرْمَةُ اللَّهِ » | Exact |
| Muslim 1780a / 1780b ; Abu Dawud 3021, 3022 | Voir plus haut | Référence à corriger |
| Al-Isra (17), verset 81 | Hamidullah copié par script | « La Vérité (l’Islam) est venue et l’Erreur a disparu. » |

## Références de la leçon à corriger

1. **« celui qui ferme sa porte est à l'abri »** : « Sahih Muslim 1780 » → « Sunan Abi Dawud 3021 (Ibn 'Abbas), hasan selon al-Albani » ; garder Muslim 1780a seulement pour le récit (« les gens fermèrent leurs portes »). Même correction dans le conseil aux parents et dans `papi-portes`.
2. Ajouter **al-Bukhari 4276** pour « Il était venu avec une grande armée ».
3. « il est entré sans combattre » : Muslim 1780a rapporte des combats d'un autre groupe ce jour-là ; la phrase est juste pour lui seul, à confirmer (fait 03, sans question).
4. Préciser 4287 (livre 64 hadith 320) et 3560 (livre 61 hadith 69).

## Questions existantes

- **`#q`** (« Qu'a fait le Prophète ﷺ ? ») → faits 10, 09 (`quoi`). **À réécrire** : « Il leur a raconté la Hijra » et « Il est reparti sans leur parler » prêtent au Prophète ﷺ des actes qu'il n'a pas faits ce jour-là (même cas que `sira-taif#q`, niveau 4). Réécriture proposée, en vrai/faux à deux choix (sans la phrase de la porte, dont la référence est à corriger) :

```json
{
  "prompt": "Les gens de La Mecque avaient peur. Le Prophète ﷺ ne s'est pas vengé : il leur a pardonné. Est-ce vrai ?",
  "choices": [
    { "text": "C'est vrai", "correct": true, "feedback": "Oui ! Il leur a pardonné, même après des années de mal." },
    { "text": "C'est faux", "correct": false, "feedback": "Souviens-toi : il ne se vengeait jamais pour lui-même. Qu'a-t-il choisi ?" }
  ]
}
```
  Type `quoi` → **`vrai-faux`** dans `rattacher` si elle est acceptée ; la clé (10, vrai-faux) est libre.
- `#r1` → fait 06 (`parole`) : les mauvaises réponses sont des paroles vraies d'autres moments (9:40, 94:6), pas des paroles fausses ; les retours le disent. Gardé, **signalé au comité** (même famille que `sira-hijra#q`, dont la réécriture est proposée surtout à cause de « Lis ! », mot de Jibril).
- `#r2` → fait 02 (`vrai-faux`, vrai) : conforme, appui 4276.

## Questions (7)

| Type | Diff. 1 | Diff. 2 | Diff. 3 | Total |
| --- | --- | --- | --- | --- |
| vrai-faux | | b04 | b03 | 2 (29 %) |
| situation | b05 | b06 | b07 | 3 (43 %) |
| quoi | b01 | | | 1 |
| ou-quand | b02 | | | 1 |

Tous les vrai/faux sont « vrai ». b04 : 17:81 entre guillemets, tel quel chez Hamidullah, sans « Et dis: ». Les situations portent sur des jeux et des taquineries, jamais sur des coups rendus en détail.

## Ce que j'ai refusé d'écrire

| Question écartée | Raison |
| --- | --- |
| « Allez, vous êtes libres », « Que pensez-vous… » | Retirés le 14 décembre (faibles). |
| Tout sur « celui qui ferme sa porte » | Référence à corriger (fait 08). |
| « Des années après la Hijra, il est revenu à La Mecque » (vrai/faux) | Répète `sira-naissance#b01` (énoncé 0,48, « vrai ») ; fait 01 gardé en appui. |
| Combien d'idoles (360), combien d'hommes (10 000) | Nombres absents de l'histoire. |
| « Qui a frappé les idoles ? » (qui) | Des récits faibles mêlent d'autres compagnons : mauvaises réponses à moitié vraies. |
| Les exceptions au pardon, les combats de ce jour | Violence ; récits durs. |
| « Il est entré sans combattre » | À confirmer (fait 03). |

## Vérification par script

`/tmp/n5lots/verifier.py` : tout passe (contre tous les lots, dont ceux du niveau 5, le pilote, toutes les `#q`/`#r`, l'arabe et les réécritures proposées). Aucun mot « libres » dans les questions.

## Points pour le comité

- [ ] **Référence de « celui qui ferme sa porte »** : Muslim 1780 → Abu Dawud 3021 (hasan, al-Albani).
- [ ] `#q` : réécriture proposée ci-dessus.
- [ ] « Sans combattre » ; chapitre d'Ar-Rahiq pour le pardon général.
- [ ] Traductions de sens (4287, 4276, 3560, 3021) écrites par l'agent ; fragment arabe de 4276 sur les années à relire.
