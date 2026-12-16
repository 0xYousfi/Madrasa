# Lot « Les invocations du voyage et de l'éternuement » (pratique-voyage-eternuement, niveau 5)

*Agents Sources, Scénario et Pédagogue, 15 décembre 2026. Faits : `faits.json` (15 : 15 `verifie`). Questions : `questions.json` (13 nouvelles, b01 à b13) ; `#q`, `#r1`, `#r2` rattachées.*

## Vérifications (rôle Sources)

| Référence | Vérification | Résultat |
| --- | --- | --- |
| Muslim 1342 | [sunnah.com/muslim:1342](https://sunnah.com/muslim:1342) : livre 15 hadith 479, Ibn 'Umar | « إِذَا اسْتَوَى عَلَى بَعِيرِهِ خَارِجًا إِلَى سَفَرٍ كَبَّرَ ثَلاَثًا » puis « سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ ». Exact |
| 43:13-14 | `versets.json`, `traduction_fr.json` (Hamidullah) | « Gloire à Celui qui nous a soumis tout cela alors que nous n'étions pas capables de les dominer. » L'invocation de la leçon est exacte, mot pour mot |
| al-Bukhari 6224 | [sunnah.com/bukhari:6224](https://sunnah.com/bukhari:6224) : livre 78 hadith 248, Abu Hurayra | « الْحَمْدُ لِلَّهِ » ; « يَرْحَمُكَ اللَّهُ » ; « يَهْدِيكُمُ اللَّهُ وَيُصْلِحُ بَالَكُمْ ». Exact |

## Références de la leçon à corriger
1. Muslim 1342 : écrire « livre 15 hadith 479 » ; « vérifié (sunnah.com, recherche) » peut devenir « vérifié sur sunnah.com ».
2. al-Bukhari 6224 : ajouter « livre 78 hadith 248 ».
3. Histoire : « Le Prophète ﷺ avait une invocation pour chaque moment » : généralisation sans texte. Proposition : « Le Prophète ﷺ avait des invocations pour beaucoup de moments. » (non questionnée).
4. « yahdikoumou Llah » est au pluriel (« vous ») ; la leçon traduit « qu'Allah te guide », le conseil aux parents « qu'Allah vous guide » : harmoniser (au comité).

## Sensibilités
- Invocations exactes de la leçon, translittération de la leçon. Aucune question « complète » sur l'invocation du voyage (mots du Coran : une mauvaise réponse ferait un faux verset).
- Mauvaises réponses : jamais « Bismillah », « Allahou akbar » ou « al-hamdou lillah » pour le départ en voyage (à moitié vraies : Muslim 1342 commence par trois Allahou akbar).
- Rien sur celui qui éternue sans louer Allah (autre hadith). La réponse complète (« wa youslihou balakoum ») n'est jamais une mauvaise réponse.

## Questions existantes
- `#q` : type deviné « parole » (« Que dit-on quand on éternue ? »), fait 06. Conforme : mauvaises réponses = autres invocations vraies, dites au mauvais moment, rien n'est prêté au Prophète ﷺ.
- `#r1` : type deviné « quoi », corrigé en **`parole`**, fait 09. Conforme.
- `#r2` (vrai-faux, VRAI) : faits 01, 02. Conforme.

Aucune réécriture proposée ; rien à retirer.

## Refus
« Complète : Soubhana lladhi sakhkhara lana… » (faux mots dans un verset). « Que disait le Prophète ﷺ en voyage ? » à choix (invocations fausses prêtées au Prophète ﷺ). « Allahou akbar » et « Bismillah » en mauvaises réponses au voyage (à moitié vraies). Le vrai/faux « C'est Allah qui nous donne la voiture… » (répétait `croire-allah-createur#b02` à 0,46 : reformulé en b05).

## Répartition
13 questions de révision : vrai-faux 5 (38 %, tous VRAI), situation 4 (30 %), sens 3, qui 1 · difficulté 1 : 4, 2 : 6, 3 : 3. Leçon de pratique : plus de 25 % de vrai-faux et de situations.

## Vérification par script
`/tmp/lot5c/verifier.py` (même calcul que la base : trigrammes, énoncé ≥ 0,45 **et** réponse ≥ 0,5, contre tous les lots, le pilote, toutes les `#q`/`#r` des leçons, `assets/arabe/questions.json` et les réécritures proposées) : **OK**. Versement testé hors dépôt (`verser_lot.py` copié dans `/tmp/lot5c/essai`).

## Points pour le comité
- [ ] « Une invocation pour chaque moment » (histoire).
- [ ] « yahdikoumou Llah » : « te » ou « vous ».
- [ ] Invocation du voyage dans le train ou l'avion (fait 13, application de la leçon).
- [ ] Traductions de sens (agent Sources).
