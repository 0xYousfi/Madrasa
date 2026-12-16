# Lot « La zakat » (pratique-zakat, niveau 5)

*Agents Sources, Scénario et Pédagogue, 15 décembre 2026. Faits : `faits.json` (13 : 11 `verifie`, 2 `a_verifier`). Questions : `questions.json` (10 nouvelles, b01 à b10) ; `#q`, `#r1`, `#r2` rattachées.*

## Vérifications (rôle Sources)

| Référence | Vérification | Résultat |
| --- | --- | --- |
| Muslim 16 / al-Bukhari 8 | Déjà relus pour `pratique-cinq-piliers` (Muslim **16a**, livre 1 hadith 19 ; al-Bukhari 8, livre 2 hadith 1) | La zakat est la troisième dans les deux ordres. Exact |
| 9:103 | `versets.json`, `traduction_fr.json` (Hamidullah), copiés par script | « Prélève de leurs biens une aumône (As-Sadaqâh) par laquelle tu les purifies et les bénis… » |
| 9:60 | idem | « Les aumônes (As-Sadaqât) ne sont destinées que pour les pauvres, les indigents… » |
| Année (hawl) | [sunnah.com/abudawud:1573](https://sunnah.com/abudawud:1573) : livre 9 hadith 18, 'Ali ; **sahih selon al-Albani** (affiché) | « وَلَيْسَ فِي مَالٍ زَكَاةٌ حَتَّى يَحُولَ عَلَيْهِ الْحَوْلُ ». Appui du fait 03 ; les seuils et taux du même hadith ne sont pas repris |
| Tafsir d'as-Sa'di sur 9:103 | Non relu ici (cité par la note de la leçon) | Faits 06 et 12 s'appuient sur la traduction ; « le cœur » vient du sens donné par la leçon |

## Références de la leçon à corriger
1. Muslim 16 : écrire « Sahih Muslim 16a (livre 1 hadith 19) » et retirer « à vérifier par le comité » (vérifié dans le lot `pratique-cinq-piliers`).
2. Source « autre » (hawl, nisab) : ajouter l'appui « Sunan Abi Dawud 1573 ('Ali), sahih selon al-Albani » pour « chaque année ». Le seuil (« assez d'argent ») reste sans chiffre.
3. Histoire : « Elle rend l'argent propre » n'est pas dans 9:103 (Hamidullah : « tu **les** purifies et les bénis ») ; selon la note de la leçon, as-Sa'di parle de purifier des péchés et des défauts et de **faire croître** les biens. Proposition : « Elle purifie le cœur, et Allah bénit les biens. » (fait 07 `a_verifier`, aucune question).
4. « Quand un adulte a assez d'argent » : la zakat sur les biens d'un enfant est discutée entre écoles (la majorité la demande, par le tuteur). Proposition : « Quand on a assez d'argent… » (fait 04 `a_verifier`, sensible, aucune question).

## Sensibilités
- Aucun taux, aucun seuil, aucune date ; aucune question « à qui va la zakat ? » à choix (les mauvaises réponses contrediraient la liste de 9:60).
- La zakat n'est jamais une mauvaise réponse à moitié vraie pour la sadaqa, ni l'inverse, sauf là où la leçon les oppose (b02, b05).
- Rien ne suppose que la famille paie la zakat : b02 et b09 parlent de Papa comme dans la situation de la leçon.

## Questions existantes
- `#q` (quoi) : faits 02, 03, 10. Conforme : les mauvaises réponses sont des définitions fausses, pas des paroles prêtées à Allah ou au Prophète ﷺ.
- `#r1` (quoi) : fait 01. Conforme (comme `pratique-cinq-piliers#b03`, déjà validée). Les mauvaises réponses « le premier », « le cinquième » ne sont pas défendables.
- `#r2` (vrai-faux, VRAI) : fait 05. Énoncé conforme (« D'après le Coran » + chose vraie, comme le miel au niveau 3). **Retour à corriger** : « elle rend l'argent propre, et le cœur aussi » → « C'est vrai : elle purifie ceux qui la donnent. » (même clé).

Aucune réécriture ne prend la clé d'une question b (rien à retirer).

## Refus
« Quel est le troisième pilier ? » et « Le cinquième pilier est… » (déjà `pratique-cinq-piliers#b03`, `#b04`). « Qui reçoit la zakat ? » à choix (liste du Coran). « Combien donne-t-on ? » (taux). « La zakat purifie ceux qui la donnent » en vrai/faux (trop proche de `#r2`). « Comment appelle-t-on ce qu'on donne quand on veut ? » (répétait `pratique-sadaqa#b01` à 0,46 : reformulée en b05). La zakat al-fitr (seulement dans le conseil aux parents).

## Répartition
10 questions de révision : vrai-faux 5 (50 %, tous VRAI), quoi 2, sens 1, situation 1, complète 1 · difficulté 1 : 3, 2 : 5, 3 : 2. Leçon de pratique : plus de 25 % de vrai-faux, comme aux niveaux 1 à 4.

## Vérification par script
`/tmp/lot5c/verifier.py` (même calcul que la base : trigrammes, énoncé ≥ 0,45 **et** réponse ≥ 0,5, contre tous les lots, le pilote, toutes les `#q`/`#r` des leçons, `assets/arabe/questions.json` et les réécritures proposées) : **OK**. Plus proche, sous le seuil : b06 ~ `pratique-proprete#b01` (0,41). Versement testé hors dépôt (`verser_lot.py` copié dans `/tmp/lot5c/essai`).

## Points pour le comité
- [ ] Fait 04 : « un adulte » (zakat sur les biens de l'enfant, divergence).
- [ ] Fait 07 : « rend l'argent propre » (histoire et retour de `#r2`).
- [ ] Appui Abu Dawud 1573 pour l'année (hawl).
- [ ] Traductions de sens (agent Sources).
