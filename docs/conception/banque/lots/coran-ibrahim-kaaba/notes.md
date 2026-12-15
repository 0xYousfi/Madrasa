# Banque, étape 5 : lot « Ibrahim et Ismaïl bâtissent la Kaaba » (`coran-ibrahim-kaaba`)

*Agents Sources, Scénario et Pédagogue, 15 décembre 2026. Niveau 3 (jeune arbre). Fichiers : `faits.json` (13 faits, tous `verifie`), `questions.json` (10 questions de révision, b01 à b10 ; `#q`, `#r1`, `#r2` rattachées).*

## Ce qui a été vérifié

| Référence de la leçon | Vérification | Résultat |
| --- | --- | --- |
| al-Baqara 2:127-128 | `traduction_fr.json` : « Et quand Abraham et Ismaël élevaient les assises de la Maison: "Ô notre Seigneur! Accepte ceci de notre part! Car c’est Toi l’Audient, l’Omniscient. » | Conforme ; l'histoire cite « Ô notre Seigneur ! Accepte ceci de notre part ! » mot pour mot (espaces à la française avant « ! ») |
| Sens selon as-Sa'di (2:127) | quran.ksu.edu.sa (sura2-aya127) : « دعوا الله أن يتقبل منهما عملهما » ; « وكيف كانت حالهما من الخوف والرجاء » | Conforme pour « ils demandaient qu'Allah accepte leur travail ». **Le mot « ikhlas » et l'idée « pas de bravos » n'y sont pas** |
| al-Hajj 22:26 | « Et quand Nous indiquâmes pour Abraham le lieu de la Maison (Al Ka'bah) » | Conforme |
| Bukhari 3364 | [sunnah.com/bukhari:3364](https://sunnah.com/bukhari:3364) : livre 60, hadith 38, Ibn 'Abbas. « فَجَعَلَ إِسْمَاعِيلُ يَأْتِي بِالْحِجَارَةِ، وَإِبْرَاهِيمُ يَبْنِي، حَتَّى إِذَا ارْتَفَعَ الْبِنَاءُ جَاءَ بِهَذَا الْحَجَرِ فَوَضَعَهُ لَهُ، فَقَامَ عَلَيْهِ وَهْوَ يَبْنِي » ; « وَهُمَا يَقُولاَنِ {رَبَّنَا تَقَبَّلْ مِنَّا…} » | Exact |

## Références de la leçon à corriger (`sources` du JSON)

1. Note de 2:127-128 : « Sens selon le tafsir d'as-Sa'di » : préciser ce qu'il dit (« دعوا الله أن يتقبل منهما عملهما », crainte et espoir). « Ils ne voulaient pas de bravos » n'est pas chez as-Sa'di : c'est la morale du narrateur (classée « cadre » par `docs/verification/coran-ibrahim-kaaba.md`), mais elle prête une intention à deux prophètes. Proposition : « Ils demandaient à Allah d'accepter : pas des bravos. » (à trancher par le comité).
2. `docs/verification/coran-ibrahim-kaaba.md`, phrases 7-8 : la fiche cite « Notre Seigneur, accepte cela de notre part ! Tu es Celui qui entend, Celui qui sait. » ; l'histoire cite maintenant Hamidullah. Mettre la fiche à jour. Même chose pour le retour de `#q` dans `supabase/donnees/0001_existant.sql` (ancienne formule ; le JSON de la leçon est à jour).
3. « Ibrahim les posait, une par une » : al-Bukhari dit « وَإِبْرَاهِيمُ يَبْنِي » (Ibrahim bâtissait) ; « une par une » est une image du narrateur. Aucune question ne la reprend.

## Choix faits pour les faits

- 7 faits de fond : l'endroit montré par Allah (22:26), la construction à deux (2:127), Ismaïl apporte les pierres, Ibrahim bâtit, la pierre où il monte (3364), l'invocation mot pour mot (2:127), « l'Audient, l'Omniscient » redit simplement.
- 1 fait de tafsir (08) : ils demandaient qu'Allah accepte leur travail (as-Sa'di).
- 1 fait de sens (09) : « Rabbana taqabbal minna » (mission).
- 4 faits de conduite (10-13) : dire « Rabbana taqabbal minna » après avoir aidé ; faire de son mieux sans témoin ; la phrase à retenir (sert à `#q` réécrite) ; demander à Allah d'accepter même sans bravo.
- **Ibrahim et Ismaïl** : aucune description physique, aucune émotion ni pensée prêtée. Jamais questionnés : l'âge d'Ismaïl, Hajar, Zamzam, le nom de la pierre (maqam), la suite de l'invocation (2:128).

## Questions (10)

| Type | Diff. 1 | Diff. 2 | Diff. 3 | Total |
| --- | --- | --- | --- | --- |
| vrai-faux | b01, b02 | b03 | b04, b05 | 5 (50 %) |
| sens | b10 | b06 | | 2 |
| situation | b07 | b08 | b09 | 3 |
| **Total** | **4** | **3** | **3** | **10** |

- Les 5 vrai-faux sont « vrai ». Aucune mauvaise réponse ne parle d'Ibrahim ou d'Ismaïl : dans les situations, les mauvais choix sont des paroles ou des gestes de l'enfant.
- b06 : les mauvaises réponses sont les sens vrais d'autres formules (Bismillah, al-hamdou lillah…), rien de faux sur Allah.
- Rattachées : `#q` → faits 08, 06 (`quoi`) ; `#r1` → fait 03 (`quoi`) ; `#r2` → fait 05 (`vrai-faux`).

## Questions existantes à réécrire (propositions)

**`#q`** : ses mauvaises réponses prêtent à Ibrahim et Ismaïl des invocations qu'ils n'ont pas faites (« Qu'Allah leur envoie de la pluie », « Qu'Allah rende les pierres légères »). Même cas que `coran-ibrahim-pere#q` au niveau 2. Proposition : la demande dans la bouche de l'enfant.

```json
{
  "prompt": "Tu as fini d'aider Papa. Que peux-tu demander à Allah, comme Ibrahim et Ismaïl ?",
  "choices": [
    {"text": "Qu'Il accepte mon travail", "correct": true, "feedback": "Oui ! Comme eux : « Ô notre Seigneur ! Accepte ceci de notre part ! »"},
    {"text": "Que tout le monde me dise bravo", "correct": false, "feedback": "Ibrahim et Ismaïl demandaient autre chose à Allah. Quoi ?"},
    {"text": "Qu'on me donne un cadeau", "correct": false, "feedback": "Pense à l'invocation d'Ibrahim et d'Ismaïl. Que demandaient-ils ?"}
  ]
}
```

Fait 12 (et 08), type `situation`. Aucune clé du lot n'est prise.

**`#r1`** : la mauvaise réponse « Il posait les pierres » est à moitié vraie (2:127 : Ibrahim **et** Ismaïl élevaient les assises) ; « Il gardait les moutons » lui prête un autre acte. Proposition, vrai/faux VRAI :

```json
{"type": "vrai_faux", "difficulte": 2, "prompt": "Pendant la construction de la Kaaba, Ismaïl apportait les pierres.", "vrai": true,
 "feedback": "C'est vrai. Ismaïl apportait les pierres, et Ibrahim bâtissait."}
```

Fait 03, type `vrai-faux`. **Si elle est acceptée, retirer b03** (même clé).

`#r2` (la pierre où Ibrahim monte) : gardée.

## Ce que j'ai refusé d'écrire

| Question écartée | Raison |
| --- | --- |
| « Que disaient Ibrahim et Ismaïl ? » (parole) | Mauvaises réponses = paroles prêtées à deux prophètes. |
| « Complète : Ô notre Seigneur ! Accepte … » | Un mauvais choix ferait un faux verset. |
| « Quand le mur est devenu haut, qu'a fait Ibrahim ? » | Mauvaises réponses = actes prêtés à un prophète ; déjà `#r2`. |
| « Ibrahim et Ismaïl ne voulaient pas de bravos » (vrai-faux) | Intention prêtée sans texte (morale du narrateur). |
| « Comment s'appelle la pierre ? » / « Où est la Kaaba ? » | Maqam et La Mecque : pas dans l'histoire. |
| « Qui apportait les pierres ? » (qui) | Ibrahim en mauvaise réponse = à moitié vrai ; même savoir que `#r1`. |

## Questions dont je doute

1. **b10** (« qu'est-ce que la Kaaba ? ») : mauvaises réponses « une montagne », « un puits »… plausibles à 6-7 ans ? Rien sur un prophète.
2. **b05** : redit « l'Audient, l'Omniscient » en « entend tout et sait tout », comme la leçon.

## Vérification par script

Même script que `croire-les-livres/notes.md` : tout passe ; « Ô notre Seigneur ! Accepte ceci de notre part ! » trouvé mot pour mot dans Hamidullah (espaces mis à part). Répétitions : **aucune**, réécritures comprises. `verser_lot.py` passe (essai hors du dépôt).

## Propositions hors leçon (pas dans les faits)

1. al-Baqara 2:125 (la station d'Ibrahim, maqam) : seulement si le comité veut nommer la pierre ; traduction à récupérer par `tools/sources_coran.py`.

## Points pour le comité

- [ ] Réécritures de `#q` (demande dans la bouche de l'enfant) et `#r1` (vrai-faux).
- [ ] « Ils ne voulaient pas de bravos » : intention prêtée à deux prophètes, absente d'as-Sa'di.
- [ ] Faits 10-13 : conduites tirées de la mission et de la phrase à retenir (« Rabbana taqabbal minna » après une tâche).
- [ ] Traductions de sens d'al-Bukhari 3364 et d'as-Sa'di écrites par l'agent.
