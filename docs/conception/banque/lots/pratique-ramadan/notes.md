# Lot « Le jeûne du Ramadan » (pratique-ramadan, niveau 4 · arbre en fleurs)

*Agents Sources, Scénario et Pédagogue, 15 décembre 2026. Faits : `faits.json` (14, tous `verifie` : 11 de fond, 3 de conduite). Questions : `questions.json` (14 nouvelles, b01 à b14) ; `#q`, `#r1`, `#r2` rattachées.*

## Vérifications (rôle Sources)

| Référence | Vérification | Résultat |
| --- | --- | --- |
| 2:183, 2:185, 2:187 | `assets/quran/cites/versets.json` et `traduction_fr.json` (Hamidullah), copiés par script | 2:183 « ainsi atteindrez-vous la piété » ; 2:185 « au cours duquel le Coran a été descendu », « qu’il jeûne! » ; 2:187 « jusqu’à ce que se distingue … le fil blanc de l’aube … Puis accomplissez le jeûne jusqu’à [la tombée de] la nuit » |
| Abu Dawud 2356 | [sunnah.com/abudawud:2356](https://sunnah.com/abudawud:2356) : livre 14 hadith 44, Anas ; hasan sahih (al-Albani, affiché) | « يُفْطِرُ عَلَى رُطَبَاتٍ قَبْلَ أَنْ يُصَلِّيَ … فَإِنْ لَمْ تَكُنْ رُطَبَاتٌ فَعَلَى تَمَرَاتٍ … حَسَا حَسَوَاتٍ مِنْ مَاءٍ ». Exact |
| al-Bukhari 1904 | [sunnah.com/bukhari:1904](https://sunnah.com/bukhari:1904) : livre 30 hadith 14, Abu Hurayra | « لِلصَّائِمِ فَرْحَتَانِ يَفْرَحُهُمَا إِذَا أَفْطَرَ فَرِحَ، وَإِذَا لَقِيَ رَبَّهُ فَرِحَ بِصَوْمِهِ ». Exact |
| al-Bukhari 1960 (conseil aux parents) | [sunnah.com/bukhari:1960](https://sunnah.com/bukhari:1960) : livre 30 hadith 67, ar-Rubayyi' bint Mu'awwidh, jour d'Achoura | « وَنُصَوِّمُ صِبْيَانَنَا … وَنَجْعَلُ لَهُمُ اللُّعْبَةَ مِنَ الْعِهْنِ ». Exact. **Aucun fait** : jamais questionné à l'enfant |

## Références de la leçon à corriger
1. 2:185 : l'histoire et `#r2` disent « le Coran **a commencé** à descendre » ; Hamidullah dit « a été descendu ». « Commencé » est une lecture des savants (début de la révélation), pas le mot du verset. Le fait 04 suit Hamidullah. Au comité : garder « commencé » ou écrire « C'est pendant le Ramadan que le Coran a été descendu ».
2. 2:187 dit « jusqu'à la nuit » ; la leçon dit « jusqu'au coucher du soleil » (consensus). Appui possible, hors leçon : al-Bukhari 1954 ('Umar, livre 30 hadith 61, vérifié) « وَغَرَبَتِ الشَّمْسُ فَقَدْ أَفْطَرَ الصَّائِمُ ».
3. Abu Dawud 2356 : préciser « livre 14 hadith 44 » ; al-Bukhari 1960 : « livre 30 hadith 67 ».

## Sensibilités
- **Jeûne de l'enfant** : il n'est pas obligatoire avant la puberté. Chaque fait le rappelle dans `ne_dit_pas`. Aucune question ne demande à l'enfant de jeûner, ne parle de « casser » son jeûne ni ne le compare aux grands. Les situations parlent de l'iftar, des dattes et d'un petit effort de patience (mission), jamais d'un jeûne de l'enfant.
- La deuxième joie (« quand il rencontrera son Seigneur ») : seulement la phrase de la leçon (b11), aucune description.
- Malades, voyageurs, autres annulations du jeûne : fiqh, jamais questionnés.

## Questions existantes
- `#q` (quoi) : faits 06, 07, 08. Conforme. Les mauvaises réponses (soupe, pain) prêtent au Prophète ﷺ un geste neutre, pas une parole : gardées (l'eau, à moitié vraie, n'y est pas). À signaler au comité.
- `#r1` (quoi) : fait 05. Conforme.
- `#r2` (vrai-faux) : fait 04. Conforme, sous réserve du point « commencé » ci-dessus.

## Refus
« Combien de joies a celui qui jeûne ? » et « Quelle est la première joie ? » (mauvaises réponses = paroles fausses prêtées au Prophète ﷺ) : remplacées par des vrai/faux VRAI (b09-b11). « Pendant quel mois le Coran a-t-il été descendu ? » (mauvaises réponses fausses sur le Coran ; la clé vrai-faux est déjà `#r2`). Toute situation où l'enfant jeûne ou mange devant quelqu'un qui jeûne (culpabilisante). Vrai/faux « faux » sur les règles du jeûne (oubli, eau : fiqh). Al-Bukhari 1960 (Achoura, enfants qui jeûnent) : conseil aux parents seulement.

## Répartition (14 questions de révision)
vrai-faux 7 (50 %, tous VRAI), situation 3, quoi 2, ou-quand 1, sens 1 · difficulté 1 : 5, 2 : 5, 3 : 4. Plus de 25 % de vrai-faux : c'est la forme sûre pour les paroles du Prophète ﷺ et le Coran (décisions des niveaux 1 à 3).

## Vérification par script
`/tmp/lot4pb/verifier.py` (celui du niveau 3, avec en plus : passages coraniques retrouvés mot pour mot dans les fichiers du dépôt, mots de famille interdits) : **OK**. JSON, 15 mots par phrase (élisions comptées deux fois), clés (fait, type) uniques avec `#q`/`#r`, 5-6 mauvaises réponses, faits cités `verifie`, ﷺ, aucune mauvaise réponse « D'après… / Allah… / Le Prophète… ». Répétitions contre tous les lots (y compris ceux du niveau 4 déjà écrits), le pilote, toutes les `#q`/`#r` et `assets/arabe/questions.json` : aucune. Plus proches, sous le seuil : b09 ~ `coran-moussa-pharaon#b08` (0,41), b10 ~ b11 (0,42). Versement testé hors dépôt (14 faits, 14 questions, 3 rattachées).

## Points pour le comité
- [ ] « Le Coran a commencé à descendre » (histoire, `#r2`) contre « a été descendu » (Hamidullah, fait 04).
- [ ] `#q` : gestes neutres prêtés au Prophète ﷺ dans les mauvaises réponses (soupe, pain) : gardés ?
- [ ] Fait 11 (« quand il rencontrera son Seigneur ») au niveau 4.
- [ ] Traductions de sens des hadiths (agent Sources).
