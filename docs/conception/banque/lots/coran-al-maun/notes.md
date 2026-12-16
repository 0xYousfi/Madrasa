# Banque, étape 5 : lot « Al-Ma'un » (`coran-al-maun`)

*Rôles Sources, Scénario et Pédagogue, 16 décembre 2026. Niveau 5 (l'arbre qui donne des fruits). Fichiers : `faits.json` (11 faits : 10 `verifie`, 1 `a_verifier`), `questions.json` (8 questions de révision, b01 à b08 ; `#q`, `#r1`, `#r2` rattachées).*

## Ce qui a été vérifié

| Référence | Vérification | Résultat |
| --- | --- | --- |
| Al-Ma'un (107), versets 1-7 | Arabe (`assets/quran/cites/versets.json`) et Hamidullah (`cites/traduction_fr.json`) copiés par script | 2 : « C’est bien lui qui repousse l’orphelin, » ; 3 : « et qui n’encourage point à nourrir le pauvre. » ; 6 : « qui sont pleins d’ostentation, » ; 7 : « et refusent l’ustensile (à celui qui en a besoin). » |
| As-Sa'di sur 107:7 (seau, marmite, hache) | **Non relu** : quran.com n'a pas répondu pendant cette session | Fait 06 `a_verifier` ; seul `#q` s'y appuie (existant) |

## Rien qui fait peur

« Malheur » (v. 4) et la Rétribution (v. 1) ne sont ni cités ni questionnés. Seuls les versets 2, 3, 6 et 7 sont utilisés.

## Références de la leçon à corriger

1. Note de la source : écrire la traduction Hamidullah à part (« et refusent l’ustensile (à celui qui en a besoin) ») et le sens d'as-Sa'di à part (seau, marmite, hache), comme pour `creation-soleil-lune` au niveau 1.
2. Histoire : « un peu de sel » n'est pas dans la note d'as-Sa'di reprise par la leçon (seau, marmite, hache). Le sel est cité par d'autres commentateurs ; à confirmer par le comité, ou remplacer par « une hache » (aucune question ne porte sur le sel comme exemple d'al-ma'un ; b06 est une situation de conduite).

## Questions existantes

- `#q` → faits 06, 05 (`sens`) : conforme ; les mauvaises réponses sont de faux sens d'un mot, rien n'est prêté à Allah.
- `#r1` → fait 02 (`quoi`) : « Le voyageur », « Le vieux voisin » disent ce que la sourate ne dit pas (même famille que `coran-al-falaq#r1`, réécrit au niveau 2). Pas indigne, pas à moitié vrai : gardé, **signalé au comité**. Si le comité veut une réécriture, le vrai/faux est déjà pris par b01 (02, vrai-faux) : il faudrait alors retirer b01.
- `#r2` → fait 04 (`vrai-faux`, vrai) : conforme.

## Questions (8)

| Type | Diff. 1 | Diff. 2 | Diff. 3 | Total |
| --- | --- | --- | --- | --- |
| vrai-faux | b01, b08 | b02 | b03 | 4 (50 %) |
| situation | b04 | b05, b06 | b07 | 4 (50 %) |

Tous les vrai/faux sont « vrai ». b03 cite 107:7 mot pour mot (« se termine ainsi » : c'est le dernier verset) (Hamidullah, apostrophe typographique comprise). Plus de 25 % de vrai/faux et de situations : exception déjà admise pour le Coran et la conduite.

## Ce que j'ai refusé d'écrire

| Question écartée | Raison |
| --- | --- |
| « Dans al-Ma'un, à quoi n'encourage-t-il pas ? » (choix) | Les mauvaises réponses prêteraient au Coran ce qu'il ne dit pas : b02 en vrai/faux. |
| « Que refusent-ils ? » (choix) | Même raison : b03 en vrai/faux. |
| Tout sur « Malheur », la Rétribution, la prière négligée | Peur, ou sens qui demande une explication de fiqh. |
| « Combien de versets a al-Ma'un ? » (sept) | Répète `coran-al-fatiha#r1` (énoncé 0,72, même réponse « Sept »). |
| « Que veut dire al-Ma'un ? » sous une autre forme | Fait 06 `a_verifier`, et `#q` le prend déjà. |

## Questions dont je doute

1. **b07** : situation de prière devant des invités ; ne dit pas de prier en cachette.

## Vérification par script

`/tmp/n5lots/verifier.py` (même calcul que la base : trigrammes, énoncé ≥ 0,45 et réponse ≥ 0,5, contre tous les lots, dont ceux du niveau 5, le pilote, toutes les `#q`/`#r` et l'arabe) : tout passe.

## Points pour le comité

- [ ] Fait 06 : sens d'al-ma'un selon as-Sa'di, à relire ; « le sel » de l'histoire.
- [ ] `#r1` : mauvaises réponses qui disent ce que la sourate ne dit pas.
- [ ] Traductions de sens des faits de conduite (agent Sources).
