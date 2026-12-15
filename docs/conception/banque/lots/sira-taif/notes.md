# Banque, étape 5 : lot « Le voyage à Taïf et le pardon » (`sira-taif`)

*Rôles Sources, Scénario et Pédagogue, 15 décembre 2026. Niveau 4 (arbre en fleurs). Fichiers : `faits.json` (14 faits, tous `verifie`), `questions.json` (9 questions de révision, b01 à b09 ; `#q`, `#r1`, `#r2` rattachées).*

## Les décisions du 14 décembre appliquées

- **Retirés, et absents du lot** : 'Addas et les raisins (mursal, parole du Prophète ﷺ comprise), « ils l'ont chassé » (mursal), les pierres et les blessures. Les termites et « Allez, vous êtes libres ! » ne concernent pas cette leçon et n'apparaissent nulle part.
- **Tout ce qui est questionné vient d'al-Bukhari 3231** (le refus du chef, le nuage, Jibril, l'ange des montagnes, la réponse du Prophète ﷺ) **et d'Abu Dawud 3025** (les gens de Taïf devenus musulmans). Le voyage lui-même (Ibn Ishaq) n'est questionné que par `#r1`, déjà dans la leçon, et par le décor (Taïf près de La Mecque).
- **Pas de violence** : la punition proposée par l'ange (refermer les deux montagnes) n'est jamais détaillée ; aucune nouvelle question n'y porte (fait 09, `sensible`).

## Ce qui a été vérifié

| Référence | Vérification | Résultat |
| --- | --- | --- |
| Sahih al-Bukhari 3231 ('Aïcha) | [sunnah.com/bukhari:3231](https://sunnah.com/bukhari:3231) : Bad' al-Khalq, livre 59 hadith 42. « هَلْ أَتَى عَلَيْكَ يَوْمٌ كَانَ أَشَدَّ مِنْ يَوْمِ أُحُدٍ » ; « وَكَانَ أَشَدُّ مَا لَقِيتُ مِنْهُمْ يَوْمَ الْعَقَبَةِ » ; « إِذْ عَرَضْتُ نَفْسِي عَلَى ابْنِ عَبْدِ يَالِيلَ بْنِ عَبْدِ كُلاَلٍ، فَلَمْ يُجِبْنِي » ; « فَانْطَلَقْتُ وَأَنَا مَهْمُومٌ عَلَى وَجْهِي » ; « سَحَابَةٍ قَدْ أَظَلَّتْنِي، فَنَظَرْتُ فَإِذَا فِيهَا جِبْرِيلُ » ; « إِنَّ اللَّهَ قَدْ سَمِعَ قَوْلَ قَوْمِكَ » ; « فَنَادَانِي مَلَكُ الْجِبَالِ فَسَلَّمَ عَلَيَّ » ; « أَنْ أُطْبِقَ عَلَيْهِمِ الأَخْشَبَيْنِ » ; « بَلْ أَرْجُو أَنْ يُخْرِجَ اللَّهُ مِنْ أَصْلاَبِهِمْ مَنْ يَعْبُدُ اللَّهَ وَحْدَهُ لاَ يُشْرِكُ بِهِ شَيْئًا » | Exact. Le hadith ne nomme pas Taïf : le lien (Ibn 'Abd Yalil, chef de Thaqif) vient d'Ibn Ishaq |
| Sunan Abi Dawud 3025 (Jabir) | [sunnah.com/abudawud:3025](https://sunnah.com/abudawud:3025) : Kitab al-Kharaj, livre 20 hadith 98, chapitre « خبر الطائف » ; **sahih selon al-Albani**. « سَيَتَصَدَّقُونَ وَيُجَاهِدُونَ إِذَا أَسْلَمُوا » (l'allégeance de Thaqif) | Exact |

## Références de la leçon à corriger

1. Al-Bukhari 3231 : préciser « Bad' al-Khalq, livre 59 hadith 42 » ; Abu Dawud 3025 : « Kitab al-Kharaj, livre 20 hadith 98 ».
2. **Conseil aux parents** : « ce fut le jour le plus dur **de sa vie** » va plus loin que le hadith, qui dit « le plus dur de ce que j'ai subi **de ton peuple** » (« أَشَدُّ مَا لَقِيتُ مِنْهُمْ »). Proposition : « Le Prophète ﷺ a dit que ce fut le plus dur de ce qu'il avait subi de son peuple (al-Bukhari 3231). »
3. Histoire : « Le Prophète ﷺ est reparti, **très triste** » : le hadith dit « مَهْمُومٌ » (soucieux, le cœur lourd), dit par le Prophète ﷺ lui-même. Traduction au comité (`recits-sira.md` proposait « très inquiet »). Aucune question ne porte sur son émotion.
4. Histoire : « Il a dit : j'espère que leurs enfants adoreront Allah seul » : « leurs enfants » résume « leur descendance » (أَصْلاَبِهِمْ) ; conforme, discours indirect.

## Questions existantes à réécrire

- **`#q`** (« Qu'a répondu le Prophète ﷺ ? ») : les mauvaises réponses « Il n'a rien répondu à l'ange » et « Il a demandé à revenir plus tard » **prêtent au Prophète ﷺ une réponse qu'il n'a pas faite** (même cas que `sira-grotte-hira#q`, réécrit au niveau 3 ; le Pédagogue avait déjà signalé ce choix de réponses dans `pedagogue.md`). Réécriture proposée, en vrai/faux à deux choix :

```json
{
  "prompt": "L'ange des montagnes a proposé de punir les gens de Taïf. Le Prophète ﷺ a dit non : il a espéré que leurs enfants adorent Allah seul. Est-ce vrai ?",
  "choices": [
    {
      "text": "C'est vrai",
      "correct": true,
      "feedback": "Oui ! Il a pardonné, et il a pensé aux enfants de Taïf."
    },
    {
      "text": "C'est faux",
      "correct": false,
      "feedback": "Souviens-toi : il a dit non à l'ange. Pour qui a-t-il espéré le bien ?"
    }
  ]
}
```
  Fait 10. Type à passer de `quoi` à **`vrai-faux`** dans `rattacher` si la réécriture est acceptée ; la clé (10, vrai-faux) est libre. Aucune répétition calculée.
- **`#r2`**, retour : « Plus tard, les gens de Taïf **sont venus à Médine** et sont devenus musulmans » : Abu Dawud 3025 ne dit pas Médine (la délégation à Médine vient de la Sira). Retour proposé (une omission) :

```json
{
  "type": "vrai_faux",
  "difficulte": 3,
  "prompt": "Plus tard, les gens de Taïf sont devenus musulmans.",
  "vrai": true,
  "feedback": "C'est vrai. Le Prophète ﷺ avait espéré le bien pour eux !"
}
```
  Fait 11 (`vrai-faux`) inchangé.
- `#r1` → fait 02 (`pourquoi`) : la raison est dite mot pour mot dans l'histoire (« Il voulait appeler ses habitants à croire en Allah ») ; les mauvaises réponses (vendre, acheter des fruits) sont neutres. Conforme.

## Questions (9)

| Type | Diff. 1 | Diff. 2 | Diff. 3 | Total |
| --- | --- | --- | --- | --- |
| vrai-faux | | b02 | b05, b06 | 3 (33 %) |
| situation | | b07 | b08 | 2 |
| ou-quand | b01 | | | 1 |
| quoi | b03 | | | 1 |
| qui | | b04 | | 1 |
| complete | b09 | | | 1 |
| **Total** | **3** | **3** | **3** | **9** |

- Les 3 vrai/faux sont « vrai ». Aucune parole n'est mise entre guillemets ; aucune n'est prêtée au Prophète ﷺ ni à un ange en mauvaise réponse.
- b04 (qui était dans le nuage ?) : les mauvaises réponses sont des personnes du chemin, jamais « l'ange des montagnes » (à moitié vrai : il est venu aussi).

## Ce que j'ai refusé d'écrire

| Question écartée | Raison |
| --- | --- |
| 'Addas, les raisins, « chassé », les pierres | Décision du 14 décembre ; violence. |
| « Qu'a dit le Prophète ﷺ à l'ange ? » (parole) | Mauvaises réponses = paroles prêtées (cas `#q`). |
| « Quel ange a proposé de punir ? » (qui) | Mauvaises réponses = actes prêtés à d'autres anges (ghayb). b05 en vrai/faux. |
| « Comment l'ange voulait-il punir ? » | Violence ; jamais détaillé. |
| « Comment se sentait le Prophète ﷺ ? » | Traduction de مهموم au comité. |
| « Qu'ont fait plus tard les gens de Taïf ? » (quoi) | « Ils ont combattu » serait à moitié vrai (le siège de Taïf). |
| « Que veut dire rahma ? » | Le mot n'est pas dans l'histoire. |

## Questions dont je doute

1. **b06** (Jibril : « Allah a entendu… ») : texte complet de 3231, pas dans l'histoire ; il précise pourquoi l'ange est venu. Difficulté 3. À retirer si le comité s'en tient à l'histoire.
2. **b05** : « est venu saluer » (« فَسَلَّمَ عَلَيَّ ») : détail du hadith, absent de l'histoire (« L'ange des montagnes était là aussi »).
3. **b08** : les mauvaises réponses sont des souhaits contre un copain, jamais des invocations au nom d'Allah.

## Vérification par script

`/tmp/n4lots/verifier.py` : tout passe (aucun mot « 'Addas », « chassé », « pierres lancées », « blessure », « libres » dans les questions). Comparé avec toute la banque, dont `bon-caractere-pardonner` (niveau 4, écrit en même temps) : aucune répétition. `verser_lot.py` passe (essai hors du dépôt).

## Points pour le comité

- [ ] `#q` : réponses prêtées au Prophète ﷺ ; réécriture en vrai/faux ci-dessus.
- [ ] `#r2` : retour « venus à Médine ».
- [ ] Conseil aux parents : « le jour le plus dur de sa vie » → « le plus dur de ce qu'il a subi de son peuple ».
- [ ] « Très triste » pour مهموم.
- [ ] Le lien entre 3231 et Taïf (Ibn Ishaq) : passage d'Ibn Hicham à relever.
- [ ] b05, b06 : détails de 3231 absents de l'histoire.
- [ ] Traductions de sens (3231, 3025) écrites par l'agent.
