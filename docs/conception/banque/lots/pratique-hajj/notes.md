# Lot « Le Hajj » (pratique-hajj, niveau 5)

*Agents Sources, Scénario et Pédagogue, 15 décembre 2026. Faits : `faits.json` (15 : 13 `verifie`, 2 `a_verifier`). Questions : `questions.json` (10 nouvelles, b01 à b10) ; `#q`, `#r1`, `#r2` rattachées.*

## Vérifications (rôle Sources)

| Référence | Vérification | Résultat |
| --- | --- | --- |
| Muslim 16a / al-Bukhari 8 | Lot `pratique-cinq-piliers` | Le Hajj est le 5e pilier dans Muslim 16a (ordre retenu le 10 décembre 2026) |
| 3:97, 22:26-27, 2:158 | `versets.json`, `traduction_fr.json` (Hamidullah), copiés par script | Exacts. 22:27 ne nomme pas Ibrahim : c'est 22:26 |
| al-Bukhari 1549 | [sunnah.com/bukhari:1549](https://sunnah.com/bukhari:1549) : livre 25 hadith 35, Ibn 'Umar | « لَبَّيْكَ اللَّهُمَّ لَبَّيْكَ، لَبَّيْكَ لاَ شَرِيكَ لَكَ لَبَّيْكَ ». Exact |
| al-Bukhari 1603 | [sunnah.com/bukhari:1603](https://sunnah.com/bukhari:1603) : livre 25 hadith 89, Salim d'Ibn 'Umar | « يَخُبُّ ثَلاَثَةَ أَطْوَافٍ مِنَ السَّبْعِ ». Exact |
| al-Bukhari 1773 | [sunnah.com/bukhari:1773](https://sunnah.com/bukhari:1773) : livre 26 hadith 1, Abu Hurayra | « وَالْحَجُّ الْمَبْرُورُ لَيْسَ لَهُ جَزَاءٌ إِلاَّ الْجَنَّةُ ». Exact |
| al-Bukhari 3364 | [sunnah.com/bukhari:3364](https://sunnah.com/bukhari:3364) : livre 60 hadith 38 | « فَفَعَلَتْ ذَلِكَ سَبْعَ مَرَّاتٍ » ; « فَذَلِكَ سَعْىُ النَّاسِ بَيْنَهُمَا ». Le texte dit « la mère d'Ismaïl », sans le nom Hajar |
| Une fois dans la vie | [sunnah.com/muslim:1337](https://sunnah.com/muslim:1337) : livre 15 hadith 461, Abu Hurayra | « لَوْ قُلْتُ نَعَمْ لَوَجَبَتْ » ; chapitre « le Hajj obligatoire une fois dans la vie » |
| Arafat | [sunnah.com/tirmidhi:889](https://sunnah.com/tirmidhi:889) : livre 9 hadith 82, 'Abd ar-Rahman ibn Ya'mar ; **sahih (Dar as-Salam)** affiché, jugement d'al-Albani non affiché | « الْحَجُّ عَرَفَةُ » |

## Références de la leçon à corriger
1. Ajouter « Sahih Muslim 1337 (Abu Hurayra) » pour « Une fois dans sa vie ».
2. Source « autre » : ajouter « Jami' at-Tirmidhi 889, sahih (Dar as-Salam) » pour Arafat. « Ils invoquent Allah » à Arafat : source à relire (long hadith de Jabir, Muslim 1218, numéro à vérifier) ; fait 13 `a_verifier`.
3. « Deux tissus blancs » : aucune source dans la leçon (al-Bukhari 1545 décrit le pagne et le manteau, sans la couleur ; le blanc est recommandé, pas obligatoire). Fait 06 `a_verifier`, aucune question.
4. 2:158 : préciser que le nom Hajar vient d'al-Bukhari 3358 ; 3364 dit « la mère d'Ismaïl ».
5. al-Bukhari 1549, 1603, 1773 : ajouter livre et numéro interne (25/35, 25/89, 26/1).

## Sensibilités
- Hajj = 5e pilier. Jamais « le quatrième » en mauvaise réponse (al-Bukhari 8 met le pèlerinage avant le jeûne).
- Rites tels que la leçon les donne : sept tours, Safa et Marwa, Arafat. Rien sur le ramal (trois tours rapides), le nombre de va-et-vient du sa'y, les jours, les femmes, l'ihram : jamais questionnés.
- Pas de mauvaise réponse « Mina », « Muzdalifa » (les pèlerins y vont aussi) ni « Médine » en dehors de b02 (le Hajj ne s'y fait pas).

## Questions existantes
- `#q` : type deviné « quoi », corrigé en **`parole`** (« Que disent les pèlerins ? »), fait 07. Conforme : les mauvaises réponses sont des invocations vraies d'autres moments, dites par des pèlerins, pas prêtées au Prophète ﷺ.
- `#r1` (combien) : fait 09. Conforme (c'est l'exemple du type « Combien ? » dans `pedagogue.md`). « Trois fois » n'est pas à moitié vrai pour des tours complets ; le retour ne parle pas du ramal.
- `#r2` (vrai-faux, VRAI) : faits 10, 11. Conforme.

Aucune réécriture proposée ; rien à retirer.

## Refus
Vrai/faux « Le Hajj est le cinquième pilier » (déjà `pratique-cinq-piliers#b04`). « Entre Safa et Marwa, les pèlerins font comme qui ? » (Khadija, Halima… : rite prêté à d'autres ; et un vrai/faux répétait `#r2`). « Combien de tissus ? » (fait 06). « Que dit le Prophète ﷺ de la récompense ? » à choix (récompenses fausses prêtées au Prophète ﷺ : remplacé par le vrai/faux b09). L'eau de Zamzam (seulement la situation ; déjà au niveau 3).

## Répartition
10 questions de révision : vrai-faux 5 (50 %, tous VRAI), où-quand 3 (30 %), sens 1, combien 1 · difficulté 1 : 2, 2 : 5, 3 : 3.

## Vérification par script
`/tmp/lot5c/verifier.py` (même calcul que la base : trigrammes, énoncé ≥ 0,45 **et** réponse ≥ 0,5, contre tous les lots, le pilote, toutes les `#q`/`#r` des leçons, `assets/arabe/questions.json` et les réécritures proposées) : **OK**. Versement testé hors dépôt (`verser_lot.py` copié dans `/tmp/lot5c/essai`).

## Points pour le comité
- [ ] Faits 06 (deux tissus blancs) et 13 (invocations à Arafat) : sources à ajouter.
- [ ] Appuis Muslim 1337 et at-Tirmidhi 889 (jugement d'al-Albani à relever).
- [ ] Traduction de sens de la talbiya (« me voici, ô Allah, me voici ») et des passages.
