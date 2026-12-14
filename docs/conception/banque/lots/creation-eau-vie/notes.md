# Banque, étape 5 : lot « L'eau qui donne la vie » (`creation-eau-vie`)

*Agents Sources, Scénario et Pédagogue, 15 décembre 2026. Niveau 2 (pousse). Fichiers : `faits.json` (14 faits : 13 `verifie`, 1 `a_verifier`), `questions.json` (11 questions de révision, b01 à b11 ; `#q`, `#r1`, `#r2` rattachées).*

## Ce qui a été vérifié

| Référence de la leçon | Vérification | Résultat |
| --- | --- | --- |
| al-Anbiya 21:30 | `traduction_fr.json` : « …et fait de l’eau toute chose vivante. » | Conforme (discours indirect dans l'histoire) |
| an-Nahl 16:10-11 | « C’est Lui qui, du ciel, a fait descendre de l’eau qui vous sert de boisson et grâce à laquelle poussent des plantes… » ; v. 11 : « les cultures, les oliviers, les palmiers, les vignes et aussi toutes sortes de fruits » | Conforme |
| ar-Rum 30:50 | « Regarde donc les effets de la miséricorde d’Allah comment Il redonne la vie à la terre après sa mort. » | Conforme |
| al-Bukhari et Muslim, Anas (mudd) | [bukhari:201](https://sunnah.com/bukhari:201) (al-Wudu', livre 4 hadith 67) : « وَيَتَوَضَّأُ بِالْمُدِّ » ; [muslim:325b](https://sunnah.com/muslim:325b) (al-Hayd, livre 3 hadith 59) : « يَتَوَضَّأُ بِالْمُدِّ وَيَغْتَسِلُ بِالصَّاعِ إِلَى خَمْسَةِ أَمْدَادٍ ». 325a dit « مكوك » (makkuk) | Exact : **al-Bukhari 201 ; Muslim 325b** |

## Références de la leçon à corriger (`sources` du JSON)

1. « Sahih al-Bukhari et Sahih Muslim, hadith d'Anas » : écrire **Sahih al-Bukhari 201 ; Sahih Muslim 325b** et retirer « Numéros à vérifier ».
2. Même note : « (environ deux mains jointes) » n'est pas dans le hadith (définition des lexiques et des juristes) : fait 08 `a_verifier`. Le retirer de la note ou l'attribuer.
3. ar-Rum 30:50, note : « Regarde les traces » ; Hamidullah dit « les effets ». Séparer la traduction mot pour mot du sens.

## Choix faits pour les faits

- 7 faits de fond : 21:30, l'eau du ciel qu'on boit (16:10), les plantes qui poussent (16:10-11), la liste de 16:11 (texte complet de la source citée, qui précise « les plantes »), la terre qui revit (30:50), les effets de la miséricorde (30:50), le mudd (201 / 325b).
- **Fait 08 `a_verifier`** : « un mudd, c'est à peu près deux mains jointes ». Aucune question.
- 6 faits de conduite (`lecon`) : brosse à dents (`#q`), savon, verre d'eau, ablutions, remercier Allah pour l'eau, robinet de l'école.
- **Non retenus** : le bain avec un sa' (pas dans l'histoire) ; le début de 21:30 (cieux et terre séparés) ; la fin de 30:50 (résurrection des morts) ; le hadith « ne gaspille pas, même au bord d'une rivière » (chaîne faible, déjà retiré par Sources) ; le cycle de l'eau (conseil aux parents, sciences).
- **Fait « Shukr veut dire : remercier » retiré** : la question « Que veut dire shukr ? » existe déjà dans `bon-caractere-merci` (b05), répétition exacte.

## Questions (11)

| Type | Diff. 1 | Diff. 2 | Diff. 3 | Total |
| --- | --- | --- | --- | --- |
| vrai-faux | b01, b02, b03 | b05 | b04, b06 | 6 (55 %) |
| situation | b07 | b08, b09 | b10, b11 | 5 |
| **Total** | **4** | **3** | **4** | **11** |

- Les 6 vrai-faux sont « vrai ». Plus de 25 % : versets sur la création, où toute question à choix « qu'a fait Allah ? » aurait des mauvaises réponses fausses sur Allah.
- Rattachées : `#q` → fait 09 (`situation`) ; `#r1` → 01 (`quoi`) ; `#r2` → 07 (`vrai-faux`). Types inchangés.

## Question existante à réécrire

**`#r2`** : le retour « C'est vrai : à peu près ce que tiennent deux mains jointes ! » donne une mesure non sourcée (fait 08 `a_verifier`). Proposition (texte complet, format de la leçon) :

```json
{
  "type": "vrai_faux",
  "difficulte": 3,
  "prompt": "Le Prophète ﷺ faisait ses ablutions avec très peu d'eau.",
  "vrai": true,
  "feedback": "C'est vrai : le Prophète ﷺ prenait très peu d'eau pour ses ablutions."
}
```

Si le comité valide l'équivalence du mudd, le retour actuel peut rester.

`#r1` (« De quoi toute chose vivante a-t-elle été faite ? », « Du sable », « Du vent ») : ne commence plus par « D'après le Coran » ; gardée.

## Ce que j'ai refusé d'écrire

| Question écartée | Raison |
| --- | --- |
| « Que fait pousser l'eau du ciel, d'après le Coran ? » (quoi) | Mauvaises réponses prêtées au Coran. Écrite en vrai-faux (b04). |
| « Complète : Allah a fait de l'eau toute chose… » | Un mauvais choix ferait un faux verset. |
| « Avec combien d'eau le Prophète ﷺ faisait-il ses ablutions ? » (combien) | Le mot « mudd » n'est pas dans l'histoire ; l'équivalence est `a_verifier`. |
| « Qui faisait ses ablutions avec très peu d'eau ? » (qui) | Même savoir que `#r2`. |
| « Que veut dire shukr ? » | Répétition de `bon-caractere-merci#b05`. |
| Nombre de lavages dans les ablutions | Fiqh. |

## Questions dont je doute

1. **b09** (ablutions avec Papa) : suppose que l'enfant fait déjà ses ablutions au niveau 2 ; aucune règle de fiqh dans les choix.
2. **b07** et `#q` : deux robinets (savon, brosse à dents). Énoncés et réponses différents (pas de répétition au calcul), mais même geste.

## Vérification par script

Même script que les autres lots du niveau 2 (voir `croire-allah-entend-voit/notes.md`) : tout passe après le retrait de la question « shukr ». Répétitions : **aucune**. `verser_lot.py` passe (essai hors du dépôt).

## Points pour le comité

- [ ] Fait 08 (`a_verifier`) et retour de `#r2` : « deux mains jointes » pour le mudd.
- [ ] b09 : ablutions au niveau 2.
- [ ] Traductions de sens des hadiths 201 et 325b, écrites par l'agent.
- [ ] Exception aux 25 % (55 % de vrai-faux).
