# Lot « La patience (sabr) » (bon-caractere-patience, niveau 4 · arbre en fleurs)

*Agents Sources, Scénario et Pédagogue, 15 décembre 2026. Faits : `faits.json` (18 : 17 `verifie`, 1 `a_verifier`). Questions : `questions.json` (14 nouvelles, b01 à b14) ; `#q`, `#r1`, `#r2` rattachées.*

## Vérifications (rôle Sources)

| Référence | Vérification | Résultat |
| --- | --- | --- |
| al-Bukhari 1469 | [sunnah.com/bukhari:1469](https://sunnah.com/bukhari:1469) : livre 24 hadith 71, Abu Sa'id al-Khudri | « وَمَنْ يَتَصَبَّرْ يُصَبِّرْهُ اللَّهُ … وَمَا أُعْطِيَ أَحَدٌ عَطَاءً خَيْرًا وَأَوْسَعَ مِنَ الصَّبْرِ ». Exact |
| 2:153 | `versets.json`, `traduction_fr.json` (Hamidullah) | « Car Allah est avec les endurants. » (la leçon dit « les patients ») |
| 38:44 | idem | « Oui, Nous l’avons trouvé vraiment endurant. » |
| 73:10 | idem | « Et endure ce qu’ils disent; » |
| « Ayyoub a patienté dans la maladie » | 38:44 ne parle pas de maladie ; 21:83 (Hamidullah) : « Le mal m’a touché » ; tafsir d'as-Sa'di sur 38:41 **non relu ici** (quran.com inaccessible) | Fait 08 `a_verifier`, sans question |

## Références de la leçon à corriger
1. « Ayyoub a patienté dans la maladie » : ajouter la source de la maladie (21:83-84 ou 38:41-44, sens selon as-Sa'di), comme le fait `coran-ayyoub`.
2. al-Bukhari 1469 : préciser « livre 24 hadith 71 ».
3. 2:153 : Hamidullah dit « les endurants » ; la leçon dit « les patients » (sens, sans guillemets : correct).

## Sensibilités
- Félicite l'effort : aucune situation ne culpabilise un enfant qui a du mal à attendre (conseil aux parents).
- Ayyoub (maladie) et les moqueries : rappels de leçons voisines ; leurs questions sont dans `coran-ayyoub` et `sira-moqueries` (b07 et b08 de ce lot, sur 38:44 et 73:10, ont été retirés : ils répétaient `coran-ayyoub#r2` à 0,84 et `sira-moqueries#b06` à 0,58).
- Maman au téléphone (b11) : une urgence se dit tout de suite (`ne_dit_pas` du fait 16).

## Questions existantes
- `#q` (quoi) : fait 04. Conforme : les mauvaises réponses (« Le temps passe plus vite », « On oublie ce qu'on attendait ») sont des idées d'enfant, pas des paroles prêtées au Prophète ﷺ.
- `#r1` : type deviné « quoi », corrigé en **`sens`** (« Comment dit-on « la patience » en arabe ? »), fait 01. Conforme.
- `#r2` (vrai-faux) : faits 06, 14. Conforme.

## Refus
« De quel prophète Allah dit-il : Nous l'avons trouvé endurant ? » (d'autres prophètes sont dits endurants, 21:85 : mauvaises réponses à moitié vraies). Fait 08 (`a_verifier`). « Complète : celui qui s'efforce d'être patient, Allah le rend… » (parole fausse prêtée au Prophète ﷺ). « Attendre sans se plaindre / se presser » comme mauvaises réponses de b02 (à moitié vraies). « Que veut dire le sabr ? » (déjà `coran-nouh-arche#b14`).

## Répartition (14 questions de révision)
situation 8 (57 %), vrai-faux 5 (36 %, tous VRAI), complète 1 · difficulté 1 : 4, 2 : 6, 3 : 4. Leçon de conduite : plus de 25 % accepté.

## Vérification par script
`/tmp/lot4pb/verifier.py` : **OK** (répétitions comprises). Plus proches, sous le seuil : b04 ~ `pratique-invocation-repas#b08` et `coran-reve-youssouf#b08` (0,42). Versement testé hors dépôt (18 faits, 14 questions, 3 rattachées).

## Points pour le comité
- [ ] Fait 08 : maladie d'Ayyoub (as-Sa'di sur 38:41 à relire).
- [ ] « Les patients » (leçon) pour « les endurants » (Hamidullah).
- [ ] Traductions de sens (agent Sources).
