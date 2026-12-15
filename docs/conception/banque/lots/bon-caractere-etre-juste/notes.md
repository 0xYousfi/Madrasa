# Lot « Être juste » (bon-caractere-etre-juste, niveau 3 · jeune arbre)

*Agents Sources, Scénario et Pédagogue, 15 décembre 2026. Faits : `faits.json` (16, tous `verifie`). Questions : `questions.json` (12 nouvelles, b01 à b12) ; `#q`, `#r1`, `#r2` rattachées.*

## Vérifications (rôle Sources)

| Référence | Vérification | Résultat |
| --- | --- | --- |
| An-Nu'man ibn Bachir | [sunnah.com/bukhari:2587](https://sunnah.com/bukhari:2587) (livre 51 hadith 21) | Exact : « أَعْطَانِي أَبِي عَطِيَّةً، فَقَالَتْ عَمْرَةُ بِنْتُ رَوَاحَةَ لاَ أَرْضَى حَتَّى تُشْهِدَ رَسُولَ اللَّهِ ﷺ … أَعْطَيْتَ سَائِرَ وَلَدِكَ مِثْلَ هَذَا … قَالَ لاَ … فَاتَّقُوا اللَّهَ، وَاعْدِلُوا بَيْنَ أَوْلاَدِكُمْ … فَرَجَعَ فَرَدَّ عَطِيَّتَهُ » |
| Même récit chez Muslim | [muslim:1623e](https://sunnah.com/muslim:1623e) (livre 24 hadith 19) | Mère, témoin, « اتَّقُوا اللَّهَ وَاعْدِلُوا فِي أَوْلاَدِكُمْ », « فَرَجَعَ أَبِي فَرَدَّ تِلْكَ الصَّدَقَةَ ». 1623a et 1623d : le don est un esclave (« فَارْجِعْهُ ») |
| « Un petit garçon » | [muslim:1623f](https://sunnah.com/muslim:1623f) (livre 24 hadith 20) | « فَأَخَذَ أَبِي بِيَدِي وَأَنَا يَوْمَئِذٍ غُلاَمٌ » |
| Al-Hujurat 49:9 | `traduction_fr.json` (Hamidullah) | « soyez équitables car Allah aime les équitables » |

## Références de la leçon à corriger
1. « Muslim 1623 : à vérifier » → « Muslim 1623e » (récit de la leçon) ; « petit garçon » : Muslim 1623f (« j'étais alors un garçon »).
2. Al-Hujurat 49:9 : la note n'a pas de traduction ; mettre Hamidullah (« Allah aime les équitables ») et signaler que le verset parle de deux groupes qui se combattent (jamais raconté).

## Fiqh
L'égalité des dons entre enfants (obligatoire ou recommandée ; part du garçon et de la fille) est discutée entre écoles : **aucune question sur la règle des parents**. Les situations ne parlent que d'un enfant qui partage ou arbitre entre d'autres enfants (bonbons, console, autocollants, équipes, dispute).

## Questions existantes
- `#q` (situation) : fait 09 + 16. Conforme.
- `#r1` : type deviné « quoi », corrigé en **`parole`**, fait 04. **À réécrire** : les deux mauvaises réponses sont des **questions inventées mises dans la bouche du Prophète ﷺ** (« Ton fils a-t-il bien dit merci… ? », « As-tu acheté ce cadeau au grand marché ? ») : règle du 14 décembre. Proposition :
  ```json
  {
    "type": "vrai_faux",
    "difficulte": 2,
    "prompt": "Le papa d'an-Nou'mane est venu avec son cadeau. Le Prophète ﷺ lui a demandé : as-tu donné la même chose à tous tes enfants ?",
    "vrai": true,
    "feedback": "C'est vrai ! Puis il a dit : soyez justes entre vos enfants."
  }
  ```
  Si elle est acceptée : `rattacher` → fait 04, `vrai-faux` (clé libre). Répétitions vérifiées : aucune.
- `#r2` (vrai-faux, faux) : fait 07. Gardée : la phrase fausse porte sur un geste d'un compagnon (garder le cadeau), pas sur Allah ni sur le Prophète ﷺ ; le retour rétablit les faits.

## Refus
« Qu'a fait le papa après la réponse ? » en choix (mauvaises réponses : désobéir, partir fâché = indigne d'un compagnon ; « chercher un autre témoin » = à moitié vrai, Muslim 1623) ; « Qu'a dit le Prophète ﷺ ? » en choix ; « Le don était un esclave » (pas dans la leçon) ; **b12 d'un premier jet « Allah aime ceux qui sont équitables » : répétition de `coran-al-kafirun#b06`** (énoncé 0,57, même réponse) : le fait 08 reste sans question ; « Le gâteau, quelle part ? » (trop proche de `bon-caractere-partager#b06`) ; « Je donne raison à celui que je préfère » sans retour qui guide.

## Répartition (12 questions de révision)
vrai-faux 5 (41 % ; 3 vrai, 2 faux : b11 conduite, b12 détail du récit), situation 4 (33 %), qui, sens, complete 1 chacun · difficulté 1 : 5, 2 : 4, 3 : 3. Leçon de conduite : plus de 25 % accepté.

## Vérification par script
`/tmp/lot3p/verifier.py` : **OK** (répétitions comprises). Plus proche, sous le seuil : b04 ~ `bon-caractere-garder-secret#b07` (0,41). Versement testé hors dépôt (16 faits, 12 questions, 3 rattachées).

## Points pour le comité
- [ ] b12 (vrai/faux faux) : « Le papa d'an-Nou'mane avait donné la même chose à tous ses enfants » : phrase fausse sur un compagnon, comme `#r2`. Acceptable ?
- [ ] Fait 08 (49:9) : gardé en appui, non questionné ici (déjà questionné par al-Kafirun).
- [ ] `#r1` : réécriture proposée ci-dessus.
- [ ] « Cousine », « cousins » dans les situations (famille du niveau 2) ; traductions de sens (agent Sources).
