# Banque, étape 5 : lot « La mosquée de Médine et la fraternité » (`sira-mosquee-medine`)

*Rôles Sources, Scénario et Pédagogue, 16 décembre 2026. Niveau 5. Fichiers : `faits.json` (13 faits : 11 `verifie`, 2 `a_verifier`), `questions.json` (9 questions de révision, b01 à b09 ; `#q`, `#r1`, `#r2` rattachées).*

## Ce qui a été vérifié

| Référence | Vérification | Résultat |
| --- | --- | --- |
| Sahih al-Bukhari 428 (Anas) | [sunnah.com/bukhari:428](https://sunnah.com/bukhari:428) : Kitab as-Salat, livre 8 hadith 78. « يَا بَنِي النَّجَّارِ ثَامِنُونِي بِحَائِطِكُمْ هَذَا » ; « لاَ نَطْلُبُ ثَمَنَهُ إِلاَّ إِلَى اللَّهِ » ; « فَصَفُّوا النَّخْلَ قِبْلَةَ الْمَسْجِدِ » ; « يَنْقُلُونَ الصَّخْرَ، وَهُمْ يَرْتَجِزُونَ، وَالنَّبِيُّ ﷺ مَعَهُمْ » | Exact |
| Sahih al-Bukhari 446 (Ibn 'Umar) | [sunnah.com/bukhari:446](https://sunnah.com/bukhari:446) : livre 8 hadith 95. « وَعُمُدُهُ خَشَبُ النَّخْلِ » | **Les colonnes** : c'est 446 qui le dit, pas 428 |
| Sahih al-Bukhari 2049 (Anas) | [sunnah.com/bukhari:2049](https://sunnah.com/bukhari:2049) : Kitab al-Buyu', livre 34 hadith 3. « فَآخَى النَّبِيُّ ﷺ بَيْنَهُ وَبَيْنَ سَعْدِ بْنِ الرَّبِيعِ الأَنْصَارِيِّ » ; « أُقَاسِمُكَ مَالِي نِصْفَيْنِ » ; « بَارَكَ اللَّهُ لَكَ فِي أَهْلِكَ وَمَالِكَ، دُلُّونِي عَلَى السُّوقِ » ; « فَمَا رَجَعَ حَتَّى اسْتَفْضَلَ أَقِطًا وَسَمْنًا » | Exact |

## Références de la leçon à corriger

1. « Les colonnes étaient des troncs de palmiers » : ajouter **al-Bukhari 446** (« وَعُمُدُهُ خَشَبُ النَّخْلِ ») ; 428 dit seulement que les palmiers ont été rangés du côté de la qibla (la note de la leçon le dit déjà ainsi).
2. Préciser 428 (livre 8 hadith 78) et 2049 (livre 34 hadith 3).
3. « Chaque musulman venu de La Mecque avait un frère à Médine » : généralisation, chapitre d'Ar-Rahiq à relever (fait 06, `a_verifier`, sans question).

## Questions existantes

- `#q` → fait 07 (`quoi`) : « De repartir à La Mecque » prête à Sa'd une proposition qu'il n'a pas faite ; le retour le corrige. Rien d'indigne : gardé, **signalé au comité**.
- `#r1` → fait 08 (`quoi`) : « La moitié de ses biens », comme demande de 'Abd ar-Rahman, lui prête une demande qu'il n'a pas faite (le retour dit que c'est Sa'd qui l'a proposée). Gardé, **signalé au comité** (rien d'indigne dans la bouche d'un compagnon ?).
- `#r2` → fait 02 (`vrai-faux`, **faux**) : la phrase fausse porte sur des compagnons (« ont demandé beaucoup d'argent »). Pas sur Allah ni sur le Prophète ﷺ : accepté par la règle, **signalé au comité**.

Aucune réécriture proposée.

## Questions (9)

| Type | Diff. 1 | Diff. 2 | Diff. 3 | Total |
| --- | --- | --- | --- | --- |
| vrai-faux | b02 | b04 | b05 | 3 (33 %) |
| situation | b07 | b08 | b09 | 3 (33 %) |
| qui | b01 | b03 | | 2 |
| ou-quand | | | b06 | 1 |

Tous les vrai/faux sont « vrai ». Aucune parole ni demande n'est prêtée à un compagnon en mauvaise réponse (b01 : seulement des noms ; b03 : des groupes).

## Ce que j'ai refusé d'écrire

| Question écartée | Raison |
| --- | --- |
| La 2e proposition de Sa'd (une épouse) | Pas pour cet âge ; pas dans la leçon. |
| « Qu'a gagné 'Abd ar-Rahman au marché ? » | Fromage et beurre : pas dans la leçon. |
| « Qui étaient les propriétaires ? » (Banou an-Najjar, deux orphelins) | Pas dans la leçon ; versions différentes. |
| « Chaque musulman avait un frère » | Généralisation non relue (fait 06). |
| « Deux biscuits, un copain sans goûter » | Répète `pratique-sadaqa#b10` (énoncé 0,96) : b08 parle du cousin sans jouets. |
| Muhajirun et Ansar | Mots absents de la leçon. |
| « Qu'a dit 'Abd ar-Rahman ? » (parole) | `#r1` le prend ; mauvaises réponses = paroles prêtées. |

## Questions dont je doute

1. **b04** : même fait que `#q`, sous une autre forme (vrai/faux) : prévu par la répétition espacée ; pas de répétition calculée.
2. **b09** : situation tirée du conseil aux parents (la dignité de 'Abd ar-Rahman) ; la bonne réponse remercie d'abord, comme lui.

## Vérification par script

`/tmp/n5lots/verifier.py` : tout passe (contre tous les lots, dont ceux du niveau 5, le pilote, toutes les `#q`/`#r`, l'arabe et les réécritures proposées).

## Points pour le comité

- [ ] Source des colonnes : 446.
- [ ] `#q`, `#r1`, `#r2` : propositions ou phrases fausses prêtées à des compagnons (mauvaises réponses, vrai/faux faux).
- [ ] Fait 10 : début de 2049 à relire mot pour mot.
- [ ] Traductions de sens (428, 446, 2049) écrites par l'agent.
