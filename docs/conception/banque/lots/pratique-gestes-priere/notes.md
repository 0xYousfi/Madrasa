# Lot « Les gestes de la prière » (pratique-gestes-priere, niveau 3 · jeune arbre)

*Agents Sources, Scénario et Pédagogue, 15 décembre 2026. Faits : `faits.json` (13, tous `verifie`). Questions : `questions.json` (11 nouvelles, b01 à b11) ; `#q`, `#r1`, `#r2` rattachées.*

## Vérifications (rôle Sources)

| Référence | Vérification | Résultat |
| --- | --- | --- |
| Malik ibn al-Huwayrith | [sunnah.com/bukhari:631](https://sunnah.com/bukhari:631) (livre 10 hadith 28) | Exact : « شَبَبَةٌ مُتَقَارِبُونَ … عِشْرِينَ يَوْمًا وَلَيْلَةً … وَصَلُّوا كَمَا رَأَيْتُمُونِي أُصَلِّي » |
| Ordre des gestes | [bukhari:757](https://sunnah.com/bukhari:757) (Abu Hurayra, livre 10 hadith 151) | « فَكَبِّرْ … ثُمَّ ارْكَعْ حَتَّى تَطْمَئِنَّ رَاكِعًا، ثُمَّ ارْفَعْ حَتَّى تَعْتَدِلَ قَائِمًا، ثُمَّ اسْجُدْ حَتَّى تَطْمَئِنَّ سَاجِدًا، ثُمَّ ارْفَعْ حَتَّى تَطْمَئِنَّ جَالِسًا » |
| Lever les mains au début | [bukhari:735](https://sunnah.com/bukhari:735) (Ibn 'Umar, livre 10 hadith 129) | « إِذَا افْتَتَحَ الصَّلاَةَ ». Muslim 390 : non relu |
| Roukou', mains sur les genoux | [bukhari:828](https://sunnah.com/bukhari:828) (Abu Humayd, livre 10 hadith 222) | « أَمْكَنَ يَدَيْهِ مِنْ رُكْبَتَيْهِ » |
| Soujoud sur le front | [bukhari:812](https://sunnah.com/bukhari:812) (Ibn 'Abbas, livre 10 hadith 207) | « أُمِرْتُ أَنْ أَسْجُدَ عَلَى سَبْعَةِ أَعْظُمٍ عَلَى الْجَبْهَةِ » |
| Le plus proche | [muslim:482](https://sunnah.com/muslim:482) (livre 4 hadith 245) | Exact : « أَقْرَبُ مَا يَكُونُ الْعَبْدُ مِنْ رَبِّهِ وَهُوَ سَاجِدٌ فَأَكْثِرُوا الدُّعَاءَ » |
| Salam | [muslim:582](https://sunnah.com/muslim:582) (livre 5 hadith 153) | « يُسَلِّمُ عَنْ يَمِينِهِ وَعَنْ يَسَارِهِ » : droite et gauche ; « puis » vient de l'ordre du texte |
| Al-Baqara 2:144 | `assets/quran/cites/traduction_fr.json` (Hamidullah) | « Tourne donc ton visage vers la Mosquée Sacrée. » |

## Références de la leçon à corriger
1. Bukhari 631 : la note dit « vingt nuits » ; le texte dit « vingt jours et nuits » (عِشْرِينَ يَوْمًا وَلَيْلَةً).
2. Ajouter aux sources les hadiths que la fiche de vérification cite sans numéro : al-Bukhari 757 (ordre : roukou', se relever, soujoud, s'asseoir), 828 (mains sur les genoux), 812 (le front).
3. Muslim 390 : reste « à vérifier par le comité ».

## Fiqh : ce qui n'est jamais questionné
Position des mains debout, en roukou' et assis ; hauteur des mains au takbir ; lever les mains à d'autres moments (discuté) ; façon de s'asseoir ; ce qu'on récite ; nombre de rak'at (autre leçon) ; un ou deux salam (un seul salam est l'avis malikite dans certains cas : aucun vrai/faux « faux » là-dessus). La leçon simplifie « après le soujoud, on s'assoit » : aucune question « que fait-on après le soujoud ? ». Seuls sont questionnés les gestes de la leçon admis par tous : la Kaaba, Allahou akbar au début, roukou', se relever, soujoud, salam.

**Images** (décision du 10 décembre) : si une question est illustrée plus tard, seulement les mains de l'enfant ou des pictogrammes neutres ; aujourd'hui aucune question n'a d'image (`affiche` vide).

## Questions existantes
- `#q` (quoi) : fait 08. Conforme.
- `#r1` (quoi) : fait 07 + 06. Conforme (l'ordre roukou' → se relever est dans al-Bukhari 757).
- `#r2` (vrai-faux) : fait 11. Conforme ; « puis » : voir plus haut.
- Aucune réécriture à proposer.

## Refus
« Dans quel geste est-on le plus proche d'Allah, d'après le Prophète ﷺ ? » en choix (mauvaises réponses = enseignement faux) ; « Où pose-t-on les mains ? » (consigne : position des mains) ; « Que fait-on après le soujoud ? » (simplification de la leçon) ; « Combien de jours les jeunes sont-ils restés ? » (pas dans la leçon) ; « Qui a dit : priez comme vous m'avez vu prier ? » (vrai/faux préféré) ; « Vers Jérusalem » en mauvaise réponse (ancienne qibla : à moitié vrai) ; un 2e « Comment s'appelle… ? » pour le soujoud (c'est `#q`).

## Répartition (11 questions de révision)
vrai-faux 5 (45 % ; 4 vrai, b10 faux sur un détail de geste), quoi 2, situation 2, ou-quand 1, complete 1 · difficulté 1 : 4, 2 : 4, 3 : 3.

## Vérification par script
`/tmp/lot3p/verifier.py` : **OK** (mêmes contrôles que pour l'adhan, répétitions comprises). Versement testé hors dépôt (13 faits, 11 questions, 3 rattachées).

## Points pour le comité
- [ ] b11 et fait 05 : « on lève les mains » au début (admis par tous ; la hauteur n'est pas dite). Garder la question malgré la consigne « position des mains » ?
- [ ] « La Kaaba » pour « la Mosquée Sacrée » (2:144), selon as-Sa'di.
- [ ] b09 « Par le salam, à droite puis à gauche » : d'accord, vu l'avis malikite ?
- [ ] Traductions de sens (agent Sources).
