# Banque, étape 5 : lot « Le soleil et la lune » (`creation-soleil-lune`)

*Agents Sources, Scénario et Pédagogue, 14 décembre 2026. Niveau 1 (graine). Méthode : `docs/conception/banque/methode-lot.md`.*

**Faits :** 10 (10 `verifie`). **Questions :** 8 nouvelles (réserve révision, b01 à b08) ; `#q`, `#r1`, `#r2` rattachées sans changement de texte.

## Vérifications (rôle Sources)

| Référence | Vérification | Résultat |
| --- | --- | --- |
| Ya-Sin 36:38 | Arabe et Hamidullah relus dans `assets/quran/cites` | « le soleil court vers un gîte qui lui est assigné ; telle est la détermination du Tout-Puissant, de l'Omniscient » |
| Ya-Sin 36:39 | Idem | « la lune, Nous lui avons déterminé des phases jusqu'à ce qu'elle devienne comme la palme vieillie » |
| Ya-Sin 36:40 | Idem | « Le soleil ne peut rattraper la lune, ni la nuit devancer le jour ; et chacun vogue dans une orbite » |

Aucun hadith. Les mots de la leçon (« un lieu fixé », « des étapes », « vieille branche de palmier », « nage ») sont des sens selon as-Sa'di, déjà soumis au comité ; les faits disent les mots de la leçon et le `passage` donne Hamidullah mot pour mot.

## Références de la leçon à corriger (`sources` du JSON)

1. La note de 36:38-40 dit « par décret du Tout-Puissant, de l'Omniscient » et « chacun vogue dans une orbite (sens selon as-Sa'di) ». Hamidullah dit « telle est la **détermination** du Tout-Puissant… ». Écrire clairement ce qui est sens (as-Sa'di) et ce qui est Hamidullah (décision du 10 décembre, point 5).
2. Rien d'autre : la fiche de vérification est à jour.

## Questions existantes rattachées

- `#q` (pourquoi) → faits 03, 09. Type « pourquoi » permis au niveau 1 : la raison (« Allah lui a fixé des étapes ») est dite mot pour mot.
- `#r1` (quoi) → fait 04.
- `#r2` (vrai-faux) → fait 05.

## Répartition (rôle Pédagogue)

| Type | Diff. 1 | Diff. 2 | Diff. 3 | Total |
| --- | --- | --- | --- | --- |
| vrai-faux | b01, b07, b08 | | b03, b05 | 5 (62 %) |
| quoi | | b02 | b04 | 2 |
| sens | | b06 | | 1 |
| **Total** | 3 | 2 | 3 | 8 |

Vrai-faux : 4 « vrai », 1 « faux » (b08 : « la lune toute fine est cassée », la question même de la situation). Lot volontairement court : 3 versets, et la leçon les a déjà questionnés trois fois (`#q`, `#r1`, `#r2`).

## Ce que j'ai refusé d'écrire

| Question écartée | Raison |
| --- | --- |
| « D'après le Coran, … ? » en choix | Les mauvaises réponses prêteraient au Coran ce qu'il ne dit pas. b02 et b04 demandent ce que font le soleil et la lune, sans « Allah dit ». |
| « Ce soir, tu vois la lune. Que dis-tu ? » (situation) | « Al-hamdu lillah », « Allahu akbar » seraient aussi justes : mauvaises réponses à moitié vraies. Remplacée par le vrai-faux b07. |
| « La nuit peut passer avant le jour » (faux) | Phrase qui contredit un verset ; on garde le « vrai » (b03). `#r2` existante (« Le soleil rattrape parfois la lune », faux) est déjà de cette forme : au comité. |
| « Pourquoi la lune est-elle toute fine ? » | Répétition de `#q`. |
| « Que veut dire Subhan Allah ? » | Le sens n'est pas expliqué dans la leçon. |
| Phases de la lune par la lumière du soleil | Conseil aux parents seulement ; pas enseigné à l'enfant (point déjà au comité). |
| « Comme un poisson dans l'eau » | Image du narrateur : jamais une bonne réponse (b02 l'utilise comme piste dans un retour). |
| Noms al-'Aziz / al-'Alim en « sens » | Mots du Coran : niveau 7. |

## Doutes

1. **b04** : mauvaises réponses imagées (« Vers la mer, pour s'y baigner », « Vers les montagnes, pour s'y cacher ») : enfantines mais pas absurdes à 6 ans ? « Vers la lune, pour l'attraper » est tentante et contredite par 36:40 (le retour le dit).
2. **b02** : « Dans la mer » est très tentante après « comme un poisson dans l'eau » ; c'est voulu, le retour explique l'image.
3. **b07** « Quand on regarde la lune, on peut dire Subhan Allah » : mission de la leçon ; ne dit pas que c'est obligatoire.

## Points pour le comité

- [ ] `#r2` existante (« Le soleil rattrape parfois la lune », faux) : une phrase fausse sur un signe d'Allah, mais pas sur Allah ; à garder ?
- [ ] Les traductions de la leçon (lieu fixé, étapes, branche de palmier, nage) : déjà ouvertes.
- [ ] Exception au plafond de 25 % pour les vrai-faux sur un passage court du Coran.

## Vérification par script

JSON valide ; phrases de 15 mots au plus ; ids dans l'ordre ; clés uniques avec `#q`, `#r1`, `#r2` ; 5 mauvaises réponses par question à choix ; faits cités `verifie` ; citations Hamidullah mot pour mot ; comparaison des énoncés avec tous les lots ; versement testé hors dépôt : 10 faits, 8 questions, 3 rattachées.
