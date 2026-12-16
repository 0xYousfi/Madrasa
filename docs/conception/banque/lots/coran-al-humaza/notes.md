# Banque, étape 5 : lot « Al-Humaza » (`coran-al-humaza`)

*Rôles Sources, Scénario et Pédagogue, 16 décembre 2026. Niveau 5. Fichiers : `faits.json` (10 faits : 9 `verifie`, 1 `a_verifier`), `questions.json` (7 questions de révision, b01 à b07 ; `#q`, `#r1`, `#r2` rattachées).*

## Rien qui fait peur

« Malheur » (v. 1) et les versets 4 à 9 (la Hutamah, le feu) ne sont jamais cités ni questionnés. Du verset 4, seuls les mots « Mais non ! » sont utilisés (fait 06, marqué `sensible` pour que personne n'y ajoute la suite). Aucune question ne parle de punition.

## Ce qui a été vérifié

| Référence | Vérification | Résultat |
| --- | --- | --- |
| Al-Humaza (104), versets 1-4 | Arabe et Hamidullah copiés par script (`cites/versets.json`, `cites/traduction_fr.json`) | 1 : « Malheur à tout calomniateur diffamateur, » ; 2 : « qui amasse une fortune et la compte, » ; 3 : « pensant que sa fortune l’immortalisera. » ; 4 : « Mais non ! … » |
| As-Sa'di sur 104:1 (par la parole et par le geste) | **Non relu** : quran.com n'a pas répondu pendant cette session | Fait 03 `a_verifier` ; seul `#r2` (existant) s'y appuie |

## Références de la leçon à corriger

1. Note de la source : séparer la traduction Hamidullah (« calomniateur diffamateur ») et le sens d'as-Sa'di (par la parole et par le geste).
2. Histoire : « Il croit que son argent le gardera pour toujours » résume « l’immortalisera » : fidèle, sans guillemets. Rien à changer.

## Questions existantes

- `#q` → fait 02 (`qui`) : les mauvaises réponses (« celui qui donne en cachette », « celui qui patiente… ») sont des personnes dont la sourate ne parle pas, pas des enseignements prêtés à Allah. Conforme.
- `#r1` → fait 05 (`quoi`) : « Qu'il doit tout donner aux pauvres », « Qu'il n'a pas assez pour manger » : pensées prêtées à un personnage de la sourate, pas à Allah. Conforme, à signaler au comité par prudence.
- `#r2` → fait 03 (`vrai-faux`, vrai) : conforme, fait à relire (as-Sa'di).

Aucune réécriture proposée.

## Questions (7)

| Type | Diff. 1 | Diff. 2 | Diff. 3 | Total |
| --- | --- | --- | --- | --- |
| vrai-faux | b01 | | b02 | 2 (29 %) |
| situation | b03 | b04, b05 | b06 | 4 (57 %) |
| combien | b07 | | | 1 |

Tous les vrai/faux sont « vrai ». b01 reprend 104:2 presque mot pour mot, sans guillemets (« amasse une fortune et la compte » est dans le verset ; l'énoncé n'est pas présenté comme une citation).

## Ce que j'ai refusé d'écrire

| Question écartée | Raison |
| --- | --- |
| « La sourate parle de celui qui se moque des gens » (vrai/faux) | Répète `#r2` (énoncé 0,45, même réponse) et `#q`. |
| Tout sur la Hutamah, le feu, « Malheur » | Peur (consigne). |
| « Que veut dire humaza ? » | Sens d'as-Sa'di non relu (fait 03). |
| « Que fait celui qui aime l'argent ? » (choix) | Les mauvaises réponses prêteraient à la sourate ce qu'elle ne dit pas : b01 en vrai/faux. |
| Une situation « il compte ses pièces » | Même réponse que b06 ; risque de faire de l'argent une faute. |

## Questions dont je doute

1. **b02** : le seul vrai/faux qui touche au verset 4 ; il s'arrête à « Mais non ! ». À retirer si le comité préfère ne rien prendre du verset 4.
2. **b06** : « Il faut lui donner nos pièces » est clairement faux ; gardé pour la variété.

## Vérification par script

`/tmp/n5lots/verifier.py` (même calcul que la base, contre tous les lots, dont ceux du niveau 5, le pilote, toutes les `#q`/`#r` et l'arabe) : tout passe.

## Points pour le comité

- [ ] Fait 03 : « par la parole et par le geste » (as-Sa'di), à relire.
- [ ] Fait 06 / b02 : « Mais non ! » seul, sans la suite du verset 4.
- [ ] `#r1` : pensées prêtées à un personnage de la sourate (mauvaises réponses).
