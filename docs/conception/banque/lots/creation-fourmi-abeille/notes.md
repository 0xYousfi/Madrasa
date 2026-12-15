# Banque, étape 5 : lot « La fourmi et l'abeille » (`creation-fourmi-abeille`)

*Agents Sources, Scénario et Pédagogue, 15 décembre 2026. Niveau 3 (jeune arbre). Fichiers : `faits.json` (13 faits, tous `verifie`), `questions.json` (11 questions de révision, b01 à b11 ; `#q`, `#r1`, `#r2` rattachées).*

## Ce qui a été vérifié

| Référence de la leçon | Vérification | Résultat |
| --- | --- | --- |
| an-Naml 27:18-19 | `traduction_fr.json` (Hamidullah écrit « Salomon ») : v. 18 « Quand ils arrivèrent à la Vallée des Fourmis, une fourmi dit : "Ô fourmis ! Entrez dans vos demeures, [de peur] que Salomon et ses armées ne vous écrasent [sous leurs pieds] sans s’en rendre compte !" » ; v. 19 « Il sourit, amusé, par ses propos et dit : "Permets-moi Seigneur, de rendre grâce… » | Conforme ; la citation de la note de la leçon est exacte (« Salomon » dans Hamidullah, la leçon dit Soulaymane hors guillemets) |
| Sens selon as-Sa'di (27:18-19) | quran.ksu.edu.sa : sur 27:18 « فنصحت هذه النملة وأسمعت النمل » ; « فسمع سليمان عليه الصلاة والسلام قولها وفهمه » ; sur 27:19 « إعجابا منه بفصاحتها ونصحها » | Conforme. La note cite 27:16 pour le langage des animaux : 27:16 dit « le langage des oiseaux » ; c'est as-Sa'di sur 27:18 qui dit que Soulaymane a compris la fourmi |
| an-Nahl 16:68-69 | « Prenez des demeures dans les montagnes, les arbres, et les treillages que [les hommes] font. » ; « De leur ventre, sort une liqueur, aux couleurs variées, dans laquelle il y a une guérison pour les gens. » | Conforme |
| Sens selon as-Sa'di (16:68-69) | quran.ksu.edu.sa (sura16-aya69, passage commun) : « يخرج من بطونها هذا العسل اللذيذ » ; « مختلف الألوان بحسب اختلاف أرضها ومراعيها » ; « فيه شفاء للناس من أمراض عديدة » ; « بتعليم الله لها، وهدايته لها » | Conforme (le miel ; Allah lui a appris) |

## Références de la leçon à corriger (`sources` du JSON)

1. Histoire : « De son ventre sort le miel, de toutes les couleurs. » : le verset dit « aux couleurs variées » ; « toutes » va plus loin. Proposition : « De son ventre sort le miel, aux couleurs variées. »
2. Note de 27:18-19 : remplacer « Allah lui avait appris le langage des animaux, 27:16 » par « Soulaymane a entendu et compris la fourmi (as-Sa'di sur 27:18) ; 27:16 parle du langage des oiseaux ».
3. Note de 16:68-69 : ajouter la traduction Hamidullah mot pour mot (elle manque) et la phrase d'as-Sa'di sur le miel.
4. Histoire : « Une petite fourmi l'a vue arriver » : « petite » et « l'a vue arriver » ne sont pas dans 27:18 (omission permise, ajout non) : au comité.

## Choix faits pour les faits

- 10 faits de fond : les noms des deux sourates, l'arrivée à la Vallée des Fourmis, la parole de la fourmi (mot pour mot), sa raison (« pour ne pas être écrasées »), Soulaymane qui sourit et remercie (fait 06, **sans question**), la maison de l'abeille (16:68), le miel qui sort du ventre (as-Sa'di), ses couleurs variées, la guérison.
- 3 faits de conduite : prévenir d'un danger, aider quelqu'un de chargé, observer les abeilles de loin.
- **Ne pas répéter `coran-souleymane-fourmi`** (niveau suivant, en relecture par l'administrateur, fichier non touché) : aucune question sur le sourire ou le remerciement de Soulaymane, son armée (hommes, djinns, oiseaux) ou le langage des animaux. Le fait 06 reste pour le comité.
- « Écraser » reste au mot de la leçon, sans image ; l'excuse de la fourmi (« sans s'en rendre compte ») n'est pas dans l'histoire : pas de question.

## Questions (11)

| Type | Diff. 1 | Diff. 2 | Diff. 3 | Total |
| --- | --- | --- | --- | --- |
| vrai-faux | b01, b07 | b02, b03, b04, b06 | b08 | 7 (64 %) |
| pourquoi | | | b05 | 1 |
| situation | b09 | b10 | b11 | 3 |
| **Total** | **3** | **5** | **3** | **11** |

- Les 7 vrai-faux sont « vrai ». b05 (« pourquoi ») est permis au niveau 3 : la raison est dite mot pour mot dans l'histoire (« pour ne pas être écrasées »).
- Rattachées : `#q` → faits 04, 05 (`quoi`) ; `#r1` → fait 07 (type **`ou-quand`**, au lieu de `quoi` : « où l'abeille fait-elle sa maison ? ») ; `#r2` → faits 10, 08 (`vrai-faux`).

## Questions existantes

`#q` (« Qu'a fait la petite fourmi… ? ») : gardée ; ses mauvaises réponses parlent de la fourmi, pas d'un prophète.

**`#r1`** à réécrire : « D'après le Coran, où l'abeille fait-elle sa maison ? » avec « Sous la terre » et « Au fond des rivières » : la mauvaise réponse se lit « d'après le Coran, … au fond des rivières » (règle du 14 décembre) et prête à Allah un enseignement faux. Proposition, vrai/faux VRAI :

```json
{"type": "vrai_faux", "difficulte": 2, "prompt": "Allah a appris à l'abeille où faire sa maison : montagnes et arbres.", "vrai": true,
 "feedback": "C'est vrai. Allah lui a appris où faire sa maison."}
```

Fait 07, type `vrai-faux`. **Si elle est acceptée, retirer b06** (même clé).

`#r2` (« D'après le Coran, le miel soigne les gens. ») : gardée (vrai-faux VRAI). « Soigne » pour « il y a une guérison » : fidèle selon as-Sa'di (« شفاء للناس من أمراض عديدة »), sans « toutes les maladies ».

## Ce que j'ai refusé d'écrire

| Question écartée | Raison |
| --- | --- |
| « Qu'a fait Soulaymane en entendant la fourmi ? » et toute question sur son sourire ou son remerciement | Répète `coran-souleymane-fourmi#q` ; une mauvaise réponse prêterait un acte à un prophète. |
| « Où l'abeille fait-elle sa maison ? » (choix) | Mauvaises réponses = faux enseignement d'Allah ; « dans les maisons » serait à moitié vrai (les treillages). |
| « La sourate an-Nahl porte le nom de quel animal ? » | Une mauvaise réponse donnerait un faux nom de sourate. |
| « De quelles couleurs est le miel ? » | Pas de liste de couleurs dans le texte. |
| « Que mange l'abeille ? » (16:69, « toute espèce de fruits ») | Pas dans l'histoire (retiré par la fiche de vérification). |
| « Le miel guérit toutes les maladies » | Généralisation absente du texte. |
| « Dans le Coran, une sourate porte le nom des fourmis. » | Répétition avec b07 de `coran-reve-youssouf` ; réécrite (b01). |
| Situation « Mamie rentre avec des sacs de courses » | Répétition avec `bon-caractere-aider-maison` b08 ; réécrite (Papi et le panier, b10). |

## Questions dont je doute

1. **b01** (« An-Naml… veut dire : les fourmis ») : sens d'un nom de sourate, au niveau 3.
2. **b09** (flaque de boue glissante) : un vrai « danger » d'enfant, sans rien qui fasse peur ?
3. **b11** (abeille) : prudence sans parler de piqûre.

## Vérification par script

Même script que `croire-les-livres/notes.md` : tout passe ; « Ô fourmis ! Entrez dans vos demeures » trouvé mot pour mot dans Hamidullah. Répétitions : **aucune**, réécriture comprise ; aucune ressemblance avec les questions de `coran-souleymane-fourmi`. `verser_lot.py` passe (essai hors du dépôt).

## Points pour le comité

- [ ] Réécriture de `#r1` (vrai-faux).
- [ ] Histoire : « de toutes les couleurs » → « aux couleurs variées » ; « une petite fourmi l'a vue arriver ».
- [ ] Note de la leçon : 27:16 (oiseaux) et non « langage des animaux ».
- [ ] « Le miel » : la boisson de 16:69 selon as-Sa'di (déjà ouvert).
- [ ] Traductions de sens d'as-Sa'di écrites par l'agent.
