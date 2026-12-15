# Lot « Les 5 prières de la journée » (pratique-cinq-prieres, niveau 3 · jeune arbre)

*Agents Sources, Scénario et Pédagogue, 15 décembre 2026. Faits : `faits.json` (13, tous `verifie`). Questions : `questions.json` (12 nouvelles, b01 à b12) ; `#q`, `#r1`, `#r2` rattachées.*

## Vérifications (rôle Sources)

| Référence | Vérification | Résultat |
| --- | --- | --- |
| La rivière | [sunnah.com/bukhari:528](https://sunnah.com/bukhari:528) (livre 9 hadith 7) ; [muslim:667](https://sunnah.com/muslim:667) (livre 5 hadith 355), Abu Hurayra | Exact : « أَرَأَيْتُمْ لَوْ أَنَّ نَهَرًا بِبَابِ أَحَدِكُمْ يَغْتَسِلُ فِيهِ كُلَّ يَوْمٍ خَمْسًا … قَالُوا لاَ يُبْقِي مِنْ دَرَنِهِ شَيْئًا … فَذَلِكَ مِثْلُ الصَّلَوَاتِ الْخَمْسِ، يَمْحُو اللَّهُ بِهَا الْخَطَايَا » |
| Les temps des prières | [muslim:612a](https://sunnah.com/muslim:612a) et [612b](https://sunnah.com/muslim:612b) ('Abd Allah ibn 'Amr, livre 5 hadith 219-220) | Les cinq noms y sont (الفجر، الظهر، العصر، المغرب، العشاء) ; 612b : « وَقْتُ الظُّهْرِ مَا لَمْ يَحْضُرِ الْعَصْرُ … الْعَصْرِ مَا لَمْ تَصْفَرَّ الشَّمْسُ … الْمَغْرِبِ مَا لَمْ يَسْقُطْ ثَوْرُ الشَّفَقِ … الْعِشَاءِ إِلَى نِصْفِ اللَّيْلِ … الْفَجْرِ مَا لَمْ تَطْلُعِ الشَّمْسُ » |
| An-Nisa 4:103 | `traduction_fr.json` (Hamidullah) | « la prière demeure, pour les croyants, une prescription, à des temps déterminés » |

**Noms et moments** : ceux de la leçon, mot pour mot (Fajr à l'aube, Dhouhr vers midi, 'Asr l'après-midi, Maghrib quand le soleil se couche, 'Icha quand la nuit est tombée). Rien sur le début et la fin exacts (ombre, crépuscule, minuit) ni sur les rak'at (conseil aux parents).

## Références de la leçon à corriger
1. Muslim 612 : « Numéro à vérifier » → vérifié (612a et 612b, sunnah.com). La version relue dit la **fin** du temps du Dhouhr (« tant que le 'Asr n'est pas venu ») ; la phrase de la note « quand le soleil passe le milieu du ciel » vient d'une autre version (non relue ici).
2. Bukhari 528 / Muslim 667 : la note dit « Numéros vérifié » → « Numéros vérifiés ».
3. Abu Dawud 495 (conseil aux parents) : non relu ici ; rien n'en est questionné.

## Sensibilités
- « Allah efface les fautes » : ne jamais ajouter « les petites » ni « toutes » (commentaire, pas le texte).
- Aucune question « À quoi le Prophète ﷺ a-t-il comparé… ? » ni « combien de fois se lave-t-on, dans son exemple ? » en choix : les mauvaises réponses lui prêteraient une parole fausse (précédent : `bon-caractere-respecter-parents#r1`). Vrai/faux VRAI seulement.
- Le Fajr s'appelle aussi « Soubh » : jamais une mauvaise réponse.

## Questions existantes
- `#q` (quoi) : fait 05. Conforme.
- `#r1` (ou-quand) : fait 03. Conforme.
- `#r2` (vrai-faux) : fait 07 + 10. Conforme.
- Aucune réécriture à proposer.

## Refus
« Quelle prière fait-on à l'aube / la nuit ? » en choix : il n'y a que 4 mauvaises réponses possibles (les quatre autres prières), il en faut 5 ; remplacé par les vrais/faux (b08, b11) et les « à quel moment ? » (b02, b05, b09) ; une situation « Le soleil se couche, quelle prière ? » (répète `#q`) ; « Combien de rak'at ? » (conseil aux parents) ; « Que veut dire Fajr ? » (pas dans la leçon) ; un vrai/faux « il y a cinq prières par jour » (déjà `arabe-nombres-1-5#b11`) ; « Cinquante fois » en mauvaise réponse (le Mi'raj, autre leçon).

## Répartition (12 questions de révision)
vrai-faux 6 (50 % ; 4 vrai, 2 faux sur un horaire : b08, b11), ou-quand 3, combien, intrus, complete 1 chacun · difficulté 1 : 3, 2 : 5, 3 : 4.

## Vérification par script
`/tmp/lot3p/verifier.py` : **OK** (répétitions comprises). Plus proches, sous le seuil : rien au-dessus de 0,40 avec la même réponse. Versement testé hors dépôt (13 faits, 12 questions, 3 rattachées).

## Points pour le comité
- [ ] Fait 11 et b12 : an-Nisa 4:103 est dans les sources de la leçon, pas dans l'histoire. Questionnable en révision ?
- [ ] Moments simplifiés (« vers midi », « quand la nuit est tombée ») : d'accord comme faits de révision ?
- [ ] Traductions de sens (agent Sources).
