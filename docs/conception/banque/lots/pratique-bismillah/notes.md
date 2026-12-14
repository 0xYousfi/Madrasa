# Lot « Dire Bismillah » (pratique-bismillah, niveau 1 · graine)

*Agents Sources, Scénario et Pédagogue, 14 décembre 2026. Méthode : `docs/conception/banque/methode-lot.md`. Faits : `faits.json` (13, tous `verifie`). Questions : `questions.json` (10 nouvelles, réserve révision, b01 à b10) ; `#q`, `#r1`, `#r2` rattachées sans changement de texte.*

## Vérifications (rôle Sources)

| Référence | Vérification | Résultat |
| --- | --- | --- |
| Al-Fatiha 1:1 et 1:2 | `assets/quran/cites/` (Hamidullah, texte uthmani) | « Au nom d'Allah, le Tout Miséricordieux, le Très Miséricordieux. » ; 1:2 « Louange à Allah, Seigneur de l'Univers. » |
| An-Naml 27:29-30 | idem | « La reine dit : … Elle vient de Salomon ; et c'est : "Au nom d'Allah…" » |
| Lettre à Héraclius | [sunnah.com/bukhari:7](https://sunnah.com/bukhari:7) (livre 1 hadith 7, Ibn 'Abbas / Abu Sufyan) ; [muslim:1773a](https://sunnah.com/muslim:1773a) (livre 32 hadith 89) | Exact : « بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ. مِنْ مُحَمَّدٍ عَبْدِ اللَّهِ وَرَسُولِهِ إِلَى هِرَقْلَ عَظِيمِ الرُّومِ » |
| 'Umar ibn Abi Salama | [bukhari:5376](https://sunnah.com/bukhari:5376) (livre 70 hadith 4) ; [muslim:2022a](https://sunnah.com/muslim:2022a) (livre 36 hadith 143) | Exact : « يَا غُلاَمُ سَمِّ اللَّهَ » |

Formules arabes : uniquement celles de la leçon (Bismillah ; Bismillah ar-Rahman ar-Rahim). Aucune autre formule n'est enseignée comme bonne réponse.

## Références de la leçon à corriger (`sources` du JSON)
1. Lettre à Héraclius : remplacer « Numéro à vérifier par le comité » par « Sahih al-Bukhari 7 ; Sahih Muslim 1773a (sunnah.com) ».
2. Hadith de 'Umar ibn Abi Salama : ajouter « al-Bukhari 5376 ; Muslim 2022a ».
3. An-Naml : la note dit 27:29-30 ; la fiche de vérification dit 28-30. Garder 29-30 (la basmala est en 30).

## Choix et refus
- **4 faits de conduite** (dessin, devoirs, « au début », lettre). Les situations « avant de manger » sont laissées au lot `pratique-invocation-repas` (pas de doublon).
- Refusé : « Quand dit-on Bismillah ? → avant de dormir » (l'invocation du coucher est « bismika Allahumma… » : à moitié vraie) ; « Par quoi commençait la lettre au roi ? → as-salamu 'alaykum » en mauvaise réponse (la phrase « سلام على من اتبع الهدى » suit la basmala) ; « al-hamdu lillah » en mauvaise réponse à « par quels mots commence le Coran ? » (pour les écoles qui ne comptent pas la basmala dans al-Fatiha, la sourate commence par al-hamdu) ; « Qu'a dit la lettre de Souleymane ? » (une 2e question « commençait par Bismillah » répéterait b09) ; « Qui a écrit au grand roi ? » (Souleymane serait à moitié vrai : lui aussi a écrit une lettre avec Bismillah) ; toute question sur le rang de la basmala comme verset (divergence d'écoles) ; at-Tawba (non enseignée).
- Le fait 07 (la lettre au grand roi) n'a pas de question propre : il appuie b09.

## Répartition (12 questions de révision, dont #r1 et #r2)
vrai-faux 3, quoi 3, qui 2, situation 2, sens 2 (25 % au plus par type) · difficulté 1 : 4, 2 : 4, 3 : 4. Vrai-faux : tous « vrai ».

Script (`JSON, ≤ 15 mots par phrase, clés (fait, type) uniques dans toute la banque et les autres lots, 5-6 mauvaises réponses, faits cités existants et vérifiés, répétitions, types du niveau 1`) : **OK**. Versement testé hors dépôt : 13 faits, 10 questions, 3 rattachées.

## Doutes
1. b02 (qui) : les mauvaises réponses (Adam, Nouh, Ibrahim, Moussa, Issa) prêtent à des prophètes une lettre qu'ils n'ont pas écrite. Ce n'est ni une parole ni un enseignement, comme `bon-caractere-salam#r1` ; à confirmer.
2. b03 et `#q` : même bonne réponse (Bismillah), autre situation (devoirs / dessin) ; pas une répétition au sens de la base, mais proches.
3. b08 (sens) et `#r1` : bonnes réponses différentes (formule complète / « au nom d'Allah ») ; aucune mauvaise réponse ne dit « au nom d'Allah » seul.

## Points pour le comité
- [ ] Valeur « se souvenir d'Allah au début de **chaque** chose » : généralisation (le hadith « toute affaire… » est faible). Les faits disent seulement « au début ».
- [ ] Fait 13 (lettre commencée par Bismillah) et conseil aux parents (Bismillah écrit sur une feuille) : rappeler le respect d'un papier portant le nom d'Allah ?
- [ ] « سَمِّ اللَّهَ » rendu par « dis Bismillah » (fait 09).
- [ ] Traductions de sens des hadiths (agent Sources).
