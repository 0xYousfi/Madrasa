# Banque, étape 5 : lot « Les compagnons : Abu Bakr, 'Umar, 'Uthman, 'Ali » (`sira-quatre-compagnons`)

*Rôles Sources, Scénario et Pédagogue, 16 décembre 2026. Niveau 5. Fichiers : `faits.json` (11 faits : 8 `verifie`, 3 `a_verifier`), `questions.json` (6 questions de révision, b01 à b06 ; `#q`, `#r1`, `#r2` rattachées).*

## Règles appliquées

- **Aucune description physique**, aucune lumière ni silhouette, dans les faits comme dans les questions. « Fort » ('Umar) est une qualité, et n'est pas questionné (Ibn Hicham non relevé).
- Pas de violence : Khaybar, l'étendard et le combat (al-Bukhari 3009) ne sont ni racontés ni questionnés ; aucun conflit entre compagnons.
- Le récit autour de Muslim 2401 (le Prophète ﷺ allongé, la jambe découverte) n'est pas repris.
- Seuls des hadiths d'al-Bukhari et de Muslim sont questionnés. Ce qui vient d'Ibn Hicham sans passage relevé (« ami fidèle depuis le début », « fort et juste », « très généreux ») est `a_verifier`, sans question.

## Ce qui a été vérifié

| Référence | Vérification | Résultat |
| --- | --- | --- |
| Sahih al-Bukhari 3656 (Ibn 'Abbas) | [sunnah.com/bukhari:3656](https://sunnah.com/bukhari:3656) : livre 62 hadith 8. « وَلَوْ كُنْتُ مُتَّخِذًا مِنْ أُمَّتِي خَلِيلاً » ; « وَلَكِنْ أَخِي وَصَاحِبِي » | Exact |
| Sahih al-Bukhari 82 (Ibn 'Umar) | [sunnah.com/bukhari:82](https://sunnah.com/bukhari:82) : Kitab al-'Ilm, livre 3 hadith 24. « بينا أنا نائم أتيت بقدح لبن فشربت » ; « ثم أعطيت فضلي عمر بن الخطاب » ; « فما أولته يا رسول الله » / « العلم » | Exact |
| Sahih Muslim 2401 ('Aïcha) | [sunnah.com/muslim:2401](https://sunnah.com/muslim:2401) : livre 44 hadith 39. « أَلاَ أَسْتَحِي مِنْ رَجُلٍ تَسْتَحِي مِنْهُ الْمَلاَئِكَةُ » ; « ثُمَّ اسْتَأْذَنَ عُثْمَانُ » | Exact |
| Sahih al-Bukhari 3009 (Sahl ibn Sa'd) | [sunnah.com/bukhari:3009](https://sunnah.com/bukhari:3009) : Kitab al-Jihad, livre 56 hadith 218. « يُحِبُّ اللَّهَ وَرَسُولَهُ، وَيُحِبُّهُ اللَّهُ وَرَسُولُهُ » ; « أَيْنَ عَلِيٌّ » | Exact |

## Références de la leçon à corriger

1. Préciser les livres et hadiths : 3656 (livre 62 hadith 8), 82 (livre 3 hadith 24), Muslim 2401 (livre 44 hadith 39 ; « vérifié par recherche » → « relu sur sunnah.com »), 3009 (livre 56 hadith 218).
2. Ibn Hicham : relever les passages (« fort et juste », « généreux », « ami depuis le début ») ou les appuyer sur des hadiths authentiques (pistes pour le comité, pas utilisées ici : la générosité de 'Uthman dans al-Bukhari, chapitre des mérites de 'Uthman).
3. **Illustration** `quatre_lampes` (« Quatre lampes allumées, chacune avec un nom écrit dessous ») : une lumière par compagnon peut se lire comme une représentation des personnes. À soumettre au Réalisateur et au comité (décision du 10 décembre : jamais montrés, même par une silhouette) ; piste : quatre noms calligraphiés, sans lampe.

## Questions existantes

- **`#q`** (« Que représentait le lait dans le rêve du Prophète ﷺ sur 'Umar ? ») → faits 05, 04 (`quoi`). **À réécrire** : « La force » et « La richesse » prêtent au Prophète ﷺ une interprétation qu'il n'a pas donnée (règle du 14 décembre, comme `croire-prophetes-messagers#r1`). Réécriture proposée, en vrai/faux à deux choix :

```json
{
  "prompt": "En rêve, le Prophète ﷺ a donné le reste de son lait à 'Umar. Il a dit : c'était le savoir. Est-ce vrai ?",
  "choices": [
    { "text": "C'est vrai", "correct": true, "feedback": "Oui ! 'Umar avait reçu beaucoup de savoir." },
    { "text": "C'est faux", "correct": false, "feedback": "Souviens-toi du rêve : que voulait dire le lait donné à 'Umar ?" }
  ]
}
```
  Type `quoi` → **`vrai-faux`** dans `rattacher` si elle est acceptée ; la clé (05, vrai-faux) est libre (je n'ai pas écrit de question b sur ce fait pour la laisser libre).
- `#r1` → fait 08 (`qui`) : 'Umar et 'Uthman ne sont pas cousins du Prophète ﷺ : mauvaises réponses sûres. Conforme.
- `#r2` → fait 07 (`vrai-faux`, vrai) : conforme.

## Questions (6)

| Type | Diff. 1 | Diff. 2 | Diff. 3 | Total |
| --- | --- | --- | --- | --- |
| vrai-faux | b01 | b06 | b03 | 3 (50 %) |
| situation | b04 | | b05 | 2 |
| qui | | b02 | | 1 |

Tous les vrai/faux sont « vrai ». Les paroles du Prophète ﷺ sont au discours indirect, en vrai/faux VRAI.

## Ce que j'ai refusé d'écrire

| Question écartée | Raison |
| --- | --- |
| « De qui a-t-il dit : il aime Allah et Son messager ? » (qui) | Les autres compagnons aiment aussi Allah et Son messager : mauvaises réponses à moitié vraies. b01 en vrai/faux. |
| « De qui a-t-il dit : mon frère et mon compagnon ? » (qui) | Risque de réponses défendables ; b03 en vrai/faux. |
| « Qui était fort et juste ? », « très généreux ? », « ami depuis le début ? » | Ibn Hicham non relevé (faits 01, 03, 06). |
| « Distribuer les cartes à parts égales » | Répète `bon-caractere-etre-juste#b06` (énoncé 0,51) : b05 parle d'être juste même quand son ami a tort. |
| L'ordre des califes | Seulement dans le conseil aux parents. |
| Khaybar, l'étendard ; la jambe découverte (2401) | Combat ; détail non raconté. |
| Le lait qui sort des ongles (82) | Pas dans la leçon. |
| Toute description, lumière ou silhouette | Règle (décision du 10 décembre). |

## Questions dont je doute

1. **b02** : les mauvaises réponses sont de grands compagnons ; aucun acte ne leur est prêté (c'est le Prophète ﷺ qui donne, dans un rêve).
2. **b05** : on répond quand on est interrogé ; ne pas pousser au rapportage (même point que le pilote, fait 15).
3. Lot court (6) : les faits sûrs sont peu nombreux ; on ne force pas (décision du 14 décembre).

## Vérification par script

`/tmp/n5lots/verifier.py` : tout passe (contre tous les lots, dont ceux du niveau 5, le pilote, toutes les `#q`/`#r`, l'arabe et les réécritures proposées).

## Points pour le comité

- [ ] `#q` : réécriture proposée ci-dessus.
- [ ] Illustration `quatre_lampes` (lumière par compagnon).
- [ ] Passages d'Ibn Hicham (faits 01, 03, 06).
- [ ] Traductions de sens (3656, 82, 2401, 3009) écrites par l'agent.
