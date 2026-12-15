# Lot « La prière du vendredi » (pratique-vendredi, niveau 4 · arbre en fleurs)

*Agents Sources, Scénario et Pédagogue, 15 décembre 2026. Faits : `faits.json` (13, tous `verifie` : 9 de fond, 4 tirés de la leçon). Questions : `questions.json` (13 nouvelles, b01 à b13) ; `#q`, `#r1`, `#r2` rattachées.*

## Vérifications (rôle Sources)

| Référence | Vérification | Résultat |
| --- | --- | --- |
| Muslim 854 | [sunnah.com/muslim:854a](https://sunnah.com/muslim:854a) : livre 7 hadith 26, Abu Hurayra | « خَيْرُ يَوْمٍ طَلَعَتْ عَلَيْهِ الشَّمْسُ يَوْمُ الْجُمُعَةِ » ; la suite (Adam) hors leçon |
| al-Bukhari 880 | [sunnah.com/bukhari:880](https://sunnah.com/bukhari:880) : livre 11 hadith 5, Abu Sa'id | « الْغُسْلُ يَوْمَ الْجُمُعَةِ وَاجِبٌ عَلَى كُلِّ مُحْتَلِمٍ، وَأَنْ يَسْتَنَّ وَأَنْ يَمَسَّ طِيبًا إِنْ وَجَدَ » |
| 62:9 | `versets.json`, `traduction_fr.json` (Hamidullah) | « Quand on appelle à la Ṣalāt du jour du Vendredi, accourez à l’invocation d’Allah et laissez tout négoce » |
| al-Bukhari 934 | [sunnah.com/bukhari:934](https://sunnah.com/bukhari:934) : livre 11 hadith 58 | « إِذَا قُلْتَ لِصَاحِبِكَ يَوْمَ الْجُمُعَةِ أَنْصِتْ وَالإِمَامُ يَخْطُبُ فَقَدْ لَغَوْتَ ». Exact |
| al-Bukhari 935 | [sunnah.com/bukhari:935](https://sunnah.com/bukhari:935) : livre 11 hadith 59 | « فِيهِ سَاعَةٌ لاَ يُوَافِقُهَا عَبْدٌ مُسْلِمٌ وَهْوَ قَائِمٌ يُصَلِّي يَسْأَلُ اللَّهَ … إِلاَّ أَعْطَاهُ » ; il a montré de la main qu'il est court |

## Références de la leçon à corriger
1. Muslim 854 → « Muslim 854a ». Le hadith dit « le meilleur jour **où le soleil se lève** » ; la leçon dit « de la semaine ». Le fait 01 dit seulement « le meilleur jour ».
2. al-Bukhari 880 : la note dit bien « pubère » ; garder.
3. « À midi » (histoire) : l'heure de la Joumou'a n'est jamais questionnée (avis différents sur le début de son temps).

## Sensibilités (fiqh)
- Qui doit aller à la Joumou'a, le degré d'obligation du bain (wajib / sunna), l'heure, le moment exaucé (après le 'asr ? pendant la khoutba ?) : **jamais questionnés**. b11 dit « à un moment de ce jour », sans heure ; la mission (« l'après-midi ») n'est pas reprise.
- Le parfum : seulement « si on en a » (880), pas de question sur qui peut en mettre.

## Questions existantes
- `#q` (quoi) : fait 08. Conforme.
- `#r1` (quoi) : fait 02. Conforme.
- `#r2` (vrai-faux) : faits 09, 08. Conforme.

## Refus
« Quand a lieu la Joumou'a ? À midi » (heure discutée). « Le bain est obligatoire » (vrai/faux de fiqh). « Quel moment Allah exauce-t-il ? » (avis différents). « Qui doit aller à la Joumou'a ? » (fiqh ; conseil aux parents seulement). Un intrus sur la préparation (trois gestes seulement dans le texte). Une situation où l'enfant rapporte à Papa pendant la khoutba (ce serait parler, et on ne veut pas lui apprendre à se taire sur ce qui ne va pas).

## Répartition (13 questions de révision)
vrai-faux 4 (30 %), situation 4 (30 %), ou-quand 2, quoi, complète, sens 1 chacun · difficulté 1 : 5, 2 : 4, 3 : 4.

## Vérification par script
`/tmp/lot4pb/verifier.py` : **OK**. Plus proche : b05 ~ `sira-04-al-amin#b01` (0,43). Versement testé hors dépôt (13 faits, 13 questions, 3 rattachées).

## Points pour le comité
- [ ] « Le meilleur jour de la semaine » (leçon) contre « le meilleur jour où le soleil se lève » (854a).
- [ ] b04 et b03 : bain, dents et parfum présentés comme préparation, sans obligation, pour un enfant.
- [ ] Traductions de sens (agent Sources).
