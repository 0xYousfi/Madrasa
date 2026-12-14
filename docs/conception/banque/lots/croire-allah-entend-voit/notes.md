# Banque, étape 5 : lot « Allah voit et entend tout » (`croire-allah-entend-voit`)

*Agents Sources, Scénario et Pédagogue, 15 décembre 2026. Niveau 2 (pousse). Fichiers : `faits.json` (13 faits, tous `verifie`), `questions.json` (12 questions de révision, b01 à b12 ; `#q`, `#r1`, `#r2` rattachées).*

## Ce qui a été vérifié

| Référence | Vérification | Résultat |
| --- | --- | --- |
| Ta-Ha 20:7 | `traduction_fr.json` : « Et si tu élèves la voix, Il connaît certes les secrets, mêmes les plus cachés. » ; as-Sa'di relu (quran.ksu.edu.sa, sura20-aya7) : « السر: الكلام الخفي » ; « وأخفى من السر، الذي في القلب، ولم ينطق به » | Conforme. « mêmes » est dans le texte Hamidullah (coquille de la source, à ne pas corriger) |
| Ta-Ha 20:42-49 | `traduction_fr.json` : v. 45 « Nous craignons… », v. 46 « Ne craignez rien. Je suis avec vous: J’entends et Je vois. », v. 47 « Allez donc chez lui ! », v. 49 Pharaon leur parle | Conforme |
| Maryam 19:53 | « Et par Notre miséricorde, Nous lui donnâmes Aaron son frère comme Prophète. » | Conforme |

Le texte arabe des faits est copié par script depuis `assets/quran/cites/versets.json`, la traduction depuis `traduction_fr.json`.

## Références de la leçon à corriger (`sources` du JSON)

1. Ta-Ha 20:42-49, note : la citation « Ne craignez rien. Je suis avec vous : J'entends et Je vois. » n'est pas mot pour mot : Hamidullah écrit « vous: J’entends » (pas d'espace avant les deux-points, apostrophe ’). Corriger la note ou la mettre au discours indirect.
2. Ta-Ha 20:7, note : ajouter la traduction Hamidullah mot pour mot (« Il connaît certes les secrets, mêmes les plus cachés ») séparée du sens d'as-Sa'di, comme pour 76:1 au niveau 1.
3. `docs/verification/croire-allah-entend-voit.md` cite al-Mujadila 58:1, absente des `sources` de la leçon : l'ajouter ou la retirer de la fiche.

## Choix faits pour les faits

- 8 faits de fond : 20:7 (les secrets), le murmure (20:7 selon as-Sa'di), l'envoi des deux frères, Haroun prophète (19:53), leur peur dite à Allah (20:45), « Ne craignez rien. » (20:46, mot pour mot), Allah avec eux, entend et voit (20:46, paraphrase sans guillemets), ils sont allés parler à Pharaon (20:47-49).
- 3 faits de conduite (`lecon`) : remercier tout bas le soir (mission), le bien en cachette (morale de l'histoire), dire sa peur à Allah (tiré du récit de Moussa et Haroun).
- 2 faits de valeur : as-Sami', al-Basir (sens des mots, racines سمع / بصر, appui أسمع وأرى de 20:46).
- **Non retenus** : « Pharaon, un roi très dur » (simplification de 20:43 « Il s'est vraiment rebellé », déjà au comité) ; 20:44 « parlez-lui gentiment » (pas dans l'histoire) ; la suite de l'histoire de Moussa (autre leçon).

## Questions (12)

| Type | Diff. 1 | Diff. 2 | Diff. 3 | Total |
| --- | --- | --- | --- | --- |
| vrai-faux | b01, b02, b05 | b03, b04 | b06, b07, b12 | 8 (67 %) |
| situation | b08 | b09 | b10 | 3 |
| sens | | b11 | | 1 |
| **Total** | **4** | **4** | **4** | **12** |

- Les 8 vrai-faux sont « vrai » : aucune phrase fausse sur Allah ni sur un prophète. Plus de 25 % de vrai-faux : règle du 14 décembre (leçons sur Allah et les prophètes).
- Rattachées : `#q` → faits 02, 09 (type **`qui`**, au lieu de `quoi` : « Qui t'entend ? ») ; `#r1` → 03, 04 (type **`qui`**, au lieu de `quoi` : « Quels prophètes… ? ») ; `#r2` → 10 (`vrai-faux`).
- Questions existantes : aucune à réécrire (les mauvaises réponses de `#q` sont Maman et le voisin ; celles de `#r1` sont des noms de prophètes, sans parole ni acte prêté).

## Ce que j'ai refusé d'écrire

| Question écartée | Raison |
| --- | --- |
| « Qu'a dit Allah à Moussa et Haroun ? » (parole) | Les mauvaises réponses seraient des paroles fausses prêtées à Allah. Remplacée par les vrai-faux b05 et b06. |
| « Complète : Je suis avec vous : J'entends et Je … » | Un mauvais choix ferait un faux verset. |
| « Qu'ont fait Moussa et Haroun quand ils ont eu peur ? » (quoi) | Les mauvaises réponses (« ils se sont cachés », « ils sont restés chez eux ») seraient indignes de deux prophètes. Remplacée par b04. |
| « Qui est allé avec Moussa chez Pharaon ? » (qui) | Même savoir que `#r1`. |
| « D'après le Coran, qu'est-ce qu'Allah connaît ? » | Mauvaises réponses fausses sur Allah (règle du 14 décembre). |
| « Que veut dire al-Basir ? » (sens) | Avec b11, énoncé et réponse trop proches (répétition). Écrite en vrai-faux (b12). |
| Situation « Je parle très fort pour qu'Allah m'entende » comme mauvaise réponse | Idée fausse sur Allah mise dans un choix : écartée. |

## Questions dont je doute

1. **b11** : les mauvaises réponses sont d'autres attributs vrais d'Allah (« Celui qui voit tout », « Celui qui pardonne », « Le Tout Miséricordieux »…). Aucune n'est fausse sur Allah ; elles sont fausses seulement comme sens du mot as-Sami'. Le retour le dit à chaque fois (« Allah pardonne, c'est vrai. Mais… »). À trancher par le comité ; sinon retirer b11.
2. **b10** (fait 11) : « dire sa peur à Allah » est tiré du récit (20:45-46), pas dit tel quel par la leçon.

## Vérification par script

`python3 -I verif.py /tmp/mad docs/conception/banque/lots/<lecon> …` (script de travail hors dépôt) : JSON valide, 15 mots au plus par phrase (élisions comptées comme deux mots), clés (fait principal, type) uniques avec `#q`, `#r1`, `#r2`, 1 bonne et 5 mauvaises réponses par question à choix avec un retour chacune, faits cités existants et `verifie`, citations entre « » trouvées mot pour mot dans Hamidullah, ﷺ après « Prophète », aucune mauvaise réponse « D'après / Selon … », pas de vrai-faux « faux » sur Allah ou un prophète. Répétitions (trigrammes comme la base : énoncé ≥ 0,45 et réponse ≥ 0,5) contre tous les lots, le pilote, les questions et révisions de toutes les leçons et `assets/arabe/questions.json` : **aucune**. La plus proche : b11 / arabe-nombres-6-10#r1 (énoncé 0,68 « Que veut dire… », réponse 0). `verser_lot.py` passe (essai hors du dépôt).

## Points pour le comité

- [ ] b11 : d'autres attributs vrais d'Allah comme mauvaises réponses d'une question « sens ».
- [ ] Fait 11 : « Quand j'ai peur, je peux le dire à Allah » (tiré du récit de Moussa et Haroun).
- [ ] Faits 12-13 : sens d'as-Sami' et al-Basir appuyés sur la racine et 20:46 ; proposer d'ajouter à la leçon un verset où les deux noms sont écrits (par exemple ash-Shura 42:11, « وَهُوَ ٱلسَّمِيعُ ٱلۡبَصِيرُ » : traduction Hamidullah à récupérer par `tools/sources_coran.py`). Nouvelle source : non utilisée ici.
- [ ] Traductions de sens d'as-Sa'di (20:7) écrites par l'agent.
- [ ] Note de la leçon : citation de 20:46 à remettre mot pour mot.
