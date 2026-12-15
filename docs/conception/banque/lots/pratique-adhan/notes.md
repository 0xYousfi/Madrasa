# Lot « L'appel à la prière (adhan) » (pratique-adhan, niveau 3 · jeune arbre)

*Agents Sources, Scénario et Pédagogue, 15 décembre 2026. Faits : `faits.json` (11, tous `verifie`). Questions : `questions.json` (13 nouvelles, b01 à b13) ; `#q`, `#r1`, `#r2` rattachées.*

## Vérifications (rôle Sources)

| Référence | Vérification | Résultat |
| --- | --- | --- |
| Ibn 'Umar : cloche, corne, 'Umar, Bilal | [sunnah.com/bukhari:604](https://sunnah.com/bukhari:604) (livre 10 hadith 2) ; [muslim:377](https://sunnah.com/muslim:377) (livre 4 hadith 1) | Exact : « كَانَ الْمُسْلِمُونَ حِينَ قَدِمُوا الْمَدِينَةَ يَجْتَمِعُونَ فَيَتَحَيَّنُونَ الصَّلاَةَ، لَيْسَ يُنَادَى لَهَا … اتَّخِذُوا نَاقُوسًا … بَلْ بُوقًا مِثْلَ قَرْنِ الْيَهُودِ … أَوَلاَ تَبْعَثُونَ رَجُلاً يُنَادِي بِالصَّلاَةِ … يَا بِلاَلُ قُمْ فَنَادِ بِالصَّلاَةِ » |
| Abu Sa'id : répéter | [bukhari:611](https://sunnah.com/bukhari:611) (livre 10 hadith 9) | Exact : « إِذَا سَمِعْتُمُ النِّدَاءَ فَقُولُوا مِثْلَ مَا يَقُولُ الْمُؤَذِّنُ ». **Muslim 383 : page illisible ici** (erreur du site), numéro non relu |
| 'Abdallah ibn Zayd (mots de l'adhan) | [abudawud:499](https://sunnah.com/abudawud:499) (livre 2 hadith 109) | Hasan sahih (al-Albani) ; l'adhan commence par « اللَّهُ أَكْبَرُ » |

## Références de la leçon à corriger
1. Ibn 'Umar : « Muslim 377 : à vérifier » → vérifié (livre 4 hadith 1, sunnah.com).
2. Abu Sa'id : Muslim 383 reste « à vérifier par le comité » (page injoignable).
3. Abdallah ibn Zayd : « Numéro (499) à vérifier » → vérifié (livre 2 hadith 109, hasan sahih selon al-Albani).

## Sensibilités
- « Comme la cloche des chrétiens, la corne des juifs » : la leçon ne le dit pas ; jamais questionné (fait 02, 03 `ne_dit_pas`).
- Pour « Hayya 'ala s-salah », on répond « La hawla… » (Muslim 385, conseil aux parents) : aucune question « on répète tous les mots, sans exception ».
- Nombre de « Allahou akbar » (quatre ou deux) et répétitions : divergence entre récits et écoles, aucune question « combien ».
- Abdallah ibn Zayd jamais en mauvaise réponse au « qui a proposé ? » (son rêve pourrait se défendre).

## Questions existantes
- `#q` (quoi) : fait 09 + 10. Conforme.
- `#r1` : type deviné « quoi », corrigé en **`qui`** (bonne réponse : Bilal), fait 05. Conforme.
- `#r2` (vrai-faux) : fait 08 + 07. Conforme.
- Aucune réécriture à proposer.

## Refus
« Qu'a dit le Prophète ﷺ à Bilal ? » et toute « complète » sur ses paroles (mauvaises réponses = paroles fausses) ; « Qui a dit : répétez ce que dit celui qui appelle ? » ('Umar a rapporté la réponse au muezzin, Muslim 385 : à moitié vrai) ; « Qu'ont proposé certains ? » en choix (le feu est cité dans al-Bukhari 603, le drapeau chez Abu Dawud 498 : mauvaises réponses à moitié vraies) ; « Qui avait la plus belle voix ? » (hors leçon) ; le mot « muezzin » (absent de l'histoire) ; une 2e question « quoi » sur la conduite (même réponse que les situations).

## Répartition (13 questions de révision)
vrai-faux 6 (46 % : 5 vrai ; b13 faux, sur une conduite d'enfant), situation 2, qui, sens, quoi, ou-quand, complete 1 chacun · difficulté 1 : 4, 2 : 5, 3 : 4. Plus de 25 % de vrai-faux : la plupart des faits sont des paroles ou des gestes du Prophète ﷺ et des compagnons, qu'on ne met pas en choix sans prêter de fausses paroles (règle du 14 décembre).

## Vérification par script
`/tmp/lot3p/verifier.py` (hors dépôt, celui du niveau 2 avec les types du niveau 3) : **OK**. JSON, 15 mots par phrase (élisions comptées deux fois), clés (fait, type) uniques avec `#q`/`#r`, 5-6 mauvaises réponses, faits cités `verifie`, ﷺ, aucune mauvaise réponse « D'après… / Allah… » (sauf la formule « Allahou akbar », qui n'est pas une affirmation), répétitions contre les 56 dossiers de lots, le pilote, toutes les `#q`/`#r` des leçons et `assets/arabe/questions.json` : aucune. Versement testé hors dépôt (11 faits, 13 questions, 3 rattachées).

## Points pour le comité
- [ ] Fait 07 : « Allahou akbar » dans l'adhan, appuyé sur Abu Dawud 499 (non raconté) et la situation de la leçon.
- [ ] « Une corne dans laquelle on souffle » pour بُوق / قَرْن (b10) ; « appel » sans préciser le premier adhan (la leçon fait le pont « aujourd'hui encore »).
- [ ] Traductions de sens des passages (agent Sources).
