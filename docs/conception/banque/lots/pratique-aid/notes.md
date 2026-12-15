# Lot « Les deux fêtes de l'Aïd » (pratique-aid, niveau 4 · arbre en fleurs)

*Agents Sources, Scénario et Pédagogue, 15 décembre 2026. Faits : `faits.json` (13, tous `verifie` : 7 de fond, 6 tirés de la leçon). Questions : `questions.json` (12 nouvelles, b01 à b12) ; `#q`, `#r1`, `#r2` rattachées.*

## Vérifications (rôle Sources)

| Référence | Vérification | Résultat |
| --- | --- | --- |
| Abu Dawud 1134 | [sunnah.com/abudawud:1134](https://sunnah.com/abudawud:1134) : livre 2 hadith 745, Anas ; sahih (al-Albani, affiché) | « قَدِمَ رَسُولُ اللَّهِ ﷺ الْمَدِينَةَ وَلَهُمْ يَوْمَانِ يَلْعَبُونَ فِيهِمَا … إِنَّ اللَّهَ قَدْ أَبْدَلَكُمْ بِهِمَا خَيْرًا مِنْهُمَا يَوْمَ الأَضْحَى وَيَوْمَ الْفِطْرِ ». Exact |
| al-Bukhari 953 | [sunnah.com/bukhari:953](https://sunnah.com/bukhari:953) : livre 13 hadith 5, Anas | « لاَ يَغْدُو يَوْمَ الْفِطْرِ حَتَّى يَأْكُلَ تَمَرَاتٍ ». **« وَيَأْكُلُهُنَّ وِتْرًا » vient d'une seconde chaîne introduite par « وَقَالَ مُرَجَّى بْنُ رَجَاءٍ »** (récit suspendu, mu'allaq, d'al-Bukhari) |
| al-Bukhari 986 | [sunnah.com/bukhari:986](https://sunnah.com/bukhari:986) : livre 13 hadith 35, Jabir | « كَانَ النَّبِيُّ ﷺ إِذَا كَانَ يَوْمُ عِيدٍ خَالَفَ الطَّرِيقَ ». Exact |
| al-Bukhari 952 | [sunnah.com/bukhari:952](https://sunnah.com/bukhari:952) : livre 13 hadith 4, 'Aïcha | « يَا أَبَا بَكْرٍ إِنَّ لِكُلِّ قَوْمٍ عِيدًا، وَهَذَا عِيدُنَا ». Contexte : deux jeunes filles des Ansar chantaient (Bu'ath) ; non raconté, jamais questionné |

## Références de la leçon à corriger
1. al-Bukhari 953 : écrire que le nombre impair vient de la chaîne de Murajja ibn Raja' citée par al-Bukhari (« وقال »). Le fait 06 est gardé `verifie` (récit d'al-Bukhari, au mode affirmatif) ; **le comité confirme**.
2. Abu Dawud 1134 : préciser « livre 2 hadith 745 » ; al-Bukhari 952, 953, 986 : livre 13, hadiths 4, 5, 35.
3. « Ce jour-là, on joue et on se réjouit en famille » : appuyé par 1134 (jours de jeux) ; le chant de 952 reste hors leçon (bien).

## Sensibilités
- **Fiqh** : le statut de la prière de l'Aïd, l'heure, les takbirs, la zakat al-fitr et le sacrifice ne sont pas dans la leçon : aucun fait, aucune question. Pas de « combien de fêtes ? » (le vendredi est aussi appelé jour de fête dans d'autres hadiths : mauvaise réponse « trois » à moitié vraie).
- Le chant (952) et le « temps de l'ignorance » (1134) : jamais questionnés.

## Questions existantes
- `#q` (quoi) : faits 03, 02. Conforme. Les mauvaises réponses (« deux jours de jeûne », « de repos ») ne sont pas mises dans la bouche du Prophète ﷺ par l'énoncé.
- `#r1` (quoi) : faits 05, 06. Conforme (pain, olives : gestes neutres ; même remarque que `pratique-ramadan#q`, à signaler).
- `#r2` (vrai-faux) : fait 09. **À réécrire** : c'est un vrai/faux **faux** sur un geste du Prophète ﷺ. Au niveau 3, tous les vrai/faux « faux » sur le Prophète ﷺ sont devenus « vrai » (Youssouf, al-Kafirun). Proposition (même clé, fait 09, `vrai-faux`) :
  ```json
  {
    "type": "vrai_faux",
    "difficulte": 3,
    "prompt": "Le jour de l'Aïd, le Prophète ﷺ revenait par un autre chemin.",
    "vrai": true,
    "feedback": "C'est vrai : il ne revenait pas par le même chemin qu'à l'aller."
  }
  ```
  Aucune question b ne prend cette clé (rien à retirer).

## Refus
« Par où rentres-tu de la prière de l'Aïd ? » (impossible de trouver 5 mauvaises réponses de même nature qui ne soient pas à moitié vraies : « le plus court », « celui de tous les jours »). « Pourquoi changeait-il de chemin ? » (raisons discutées). « Complète : l'Aïd, c'est notre fête, un … d'Allah » (mauvaises réponses étranges sur Allah). « Qui a dit : chaque peuple a sa fête ? » (paroles prêtées à d'autres). La zakat al-fitr : pas dans la leçon (proposée plus bas).

## Répartition (12 questions de révision)
vrai-faux 6 (50 %, tous VRAI), situation 3, ou-quand 2, combien 1 · difficulté 1 : 5, 2 : 4, 3 : 3.

## Vérification par script
`/tmp/lot4pb/verifier.py` : **OK** (répétitions comprises, avec la réécriture proposée de `#r2`). Une première version de b05 répétait `#r1` (0,47) et une de b03 `pratique-vendredi#b01` (0,46) : réécrites. Versement testé hors dépôt (13 faits, 12 questions, 3 rattachées).

## Propositions hors leçon
- al-Bukhari 948 ('Umar et la tunique pour l'Aïd) pour « les plus beaux habits » (fait 12, tiré de la situation) : numéro **non vérifié ici**.
- La zakat al-fitr (avant la prière de l'Aïd) : une future leçon, avec numéros vérifiés.

## Points pour le comité
- [ ] Fait 06 : nombre impair rapporté en mu'allaq par al-Bukhari : fait sûr ?
- [ ] `#r2` : réécriture en VRAI ci-dessus.
- [ ] `#r1` : gestes neutres prêtés au Prophète ﷺ (pain, olives) dans les mauvaises réponses.
- [ ] Traductions de sens (agent Sources).
