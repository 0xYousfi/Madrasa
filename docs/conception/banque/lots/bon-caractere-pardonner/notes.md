# Lot « Pardonner » (bon-caractere-pardonner, niveau 4 · arbre en fleurs)

*Agents Sources, Scénario et Pédagogue, 15 décembre 2026. Faits : `faits.json` (17, tous `verifie` : 9 de fond, 1 de valeur, 7 de conduite). Questions : `questions.json` (15 nouvelles, b01 à b15) ; `#q`, `#r1`, `#r2` rattachées.*

## Vérifications (rôle Sources)

| Référence | Vérification | Résultat |
| --- | --- | --- |
| Hadith de 'Aïcha (« 4750 ? ») | [sunnah.com/bukhari:4750](https://sunnah.com/bukhari:4750) : **Sahih al-Bukhari 4750**, Kitab at-Tafsir, livre 65 hadith 272 | « وَكَانَ يُنْفِقُ عَلَى مِسْطَحِ بْنِ أُثَاثَةَ لِقَرَابَتِهِ مِنْهُ، وَفَقْرِهِ » ; « وَاللَّهِ لاَ أُنْفِقُ عَلَى مِسْطَحٍ شَيْئًا أَبَدًا » ; 24:22 ; « بَلَى، وَاللَّهِ إِنِّي أُحِبُّ أَنْ يَغْفِرَ اللَّهُ لِي » ; « فَرَجَعَ إِلَى مِسْطَحٍ النَّفَقَةَ ». Numéro confirmé |
| 24:22 | `versets.json`, `traduction_fr.json` (Hamidullah) | « Qu’ils pardonnent et absolvent. N’aimez-vous pas qu’Allah vous pardonne ? » ; la leçon cite la question mot pour mot |
| Muslim 2588 | [sunnah.com/muslim:2588](https://sunnah.com/muslim:2588) : livre 45 hadith 90 | « وَمَا زَادَ اللَّهُ عَبْدًا بِعَفْوٍ إِلاَّ عِزًّا ». Exact |

## Références de la leçon à corriger
1. « Sahih al-Bukhari, hadith de 'Aïcha … Numéro exact (4750 ?) à vérifier par le comité » → « **Sahih al-Bukhari 4750** ('Aïcha), Kitab at-Tafsir, livre 65 hadith 272. Numéro vérifié sur sunnah.com. »
2. Muslim 2588 : préciser « livre 45 hadith 90 ».

## Sensibilités
- **L'affaire de la calomnie (al-ifk)** n'est jamais racontée : le fait 03 (« des choses très blessantes ») est marqué `sensible` et ne sert qu'en appui (b03), jamais comme sujet. Aucun mot dur sur Mistah.
- **Pardonner n'est pas cacher** (conseil aux parents) : chaque fait de conduite le rappelle dans `ne_dit_pas`. Toutes les situations de pardon sont des fautes **uniques, avec excuses** (bousculade, goûter, mot qui blesse, promesse oubliée). La seule situation de mal répété (b12 : « Un copain te tape souvent… ») a pour bonne réponse « Je le dis à Papa ou Maman » ; « Je pardonne et je ne dis rien » y est une mauvaise réponse (« Pardonner, ce n'est pas cacher »). Le fait 15 vient du conseil aux parents, pas de l'histoire : au comité.
- Papa qui oublie une promesse et s'excuse (b13) : parent tendre et imparfait, comme le veut `docs/histoire/famille.md`.

## Questions existantes
- `#q` (quoi) : faits 08, 07. Conforme. Remarque du Pédagogue : « parti en voyage », « construit une maison » sont peu tentantes (gestes neutres prêtés à Abou Bakr) ; pas de réécriture demandée.
- `#r1` : type deviné « quoi », corrigé en **`qui`** (bonne réponse : Mistah), faits 01, 02. Conforme.
- `#r2` (vrai-faux) : fait 09. Conforme.

## Refus
« Qu'a répondu Abou Bakr ? » à choix et « Complète : N'aimez-vous pas qu'Allah vous… » (paroles fausses prêtées à Abou Bakr ou à Allah) : remplacées par des vrai/faux VRAI (b04, b05). Toute question sur ce que Mistah a dit. « Complète : je pardonne, comme j'aime qu'Allah me… » (mauvaises réponses qui changent une phrase sur Allah). La première version de b12 (« Un enfant te fait mal… ne le dis à personne ») répétait `bon-caractere-garder-secret#b09` (0,47) : réécrite sur le mal répété malgré les excuses. Un vrai/faux « si on te fait mal souvent, tu le dis » : déjà `bon-caractere-colere#b18`.

## Répartition (15 questions de révision)
situation 7 (46 %), vrai-faux 6 (40 % ; 5 VRAI, b15 FAUX sur une conduite), qui 1, sens 1 · difficulté 1 : 4, 2 : 7, 3 : 4. Leçon de conduite : plus de 25 % accepté.

## Vérification par script
`/tmp/lot4pb/verifier.py` : **OK** (répétitions comprises). Versement testé hors dépôt (17 faits, 15 questions, 3 rattachées).

## Points pour le comité
- [ ] Numéro 4750 confirmé : retirer « à vérifier » de la leçon.
- [ ] Fait 03 (sensible) en appui de b03 : « paroles très blessantes » suffit-il ?
- [ ] Fait 15 et b12 : tirés du conseil aux parents (sécurité de l'enfant).
- [ ] Traductions de sens (agent Sources).
