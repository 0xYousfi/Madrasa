# Banque, étape 5 : lot « Nouh et l'arche » (`coran-nouh-arche`)

*Agents Sources, Scénario et Pédagogue, 15 décembre 2026. Niveau 2 (pousse). Fichiers : `faits.json` (16 faits, tous `verifie`), `questions.json` (14 questions de révision, b01 à b14 ; `#q`, `#r1`, `#r2` rattachées).*

## Ce qui a été vérifié

| Référence de la leçon | Vérification | Résultat |
| --- | --- | --- |
| Hud 11:25-44 | `traduction_fr.json` (Hamidullah écrit « Noé ») : v. 25-26 l'appel, v. 37 « Et construis l’arche sous Nos yeux », v. 38 « Et il construisait l’arche. Et chaque fois que des notables de son peuple passaient près de lui, ils se moquaient de lui. », v. 40 « un couple de chaque espèce… Or, ceux qui avaient cru avec lui étaient peu nombreux. », v. 41 « Montez dedans » ; as-Sa'di relu sur 11:40 (quran.ksu.edu.sa) : « من كل صنف من أصناف المخلوقات، ذكر وأنثى » | Conforme |
| al-'Ankabut 29:14-15 | « Il demeura parmi eux mille ans moins cinquante années. » ; « Puis, Nous les sauvâmes, lui et les gens de l’arche » | Conforme |
| al-Qamar 54:11-12 | « Nous ouvrîmes alors les portes du ciel à une eau torrentielle, et fîmes jaillir la terre en sources. » | Conforme |

## Références de la leçon à corriger

Aucune : les trois références sont exactes et les notes ne citent pas de traduction entre guillemets. Petite précision possible : 11:40 dit aussi « ta famille » (as-Sa'di : sauf le fils) ; l'histoire l'omet volontairement (omission permise).

## Choix faits pour les faits

- 12 faits de fond : l'envoi, l'appel à adorer Allah seul, « très, très longtemps », peu de croyants, l'ordre de construire, « l'arche = un grand bateau » (الفلك), les moqueries, Nouh continue, l'eau du ciel et de la terre, un couple de chaque espèce, les croyants montent, Allah les sauve.
- 3 faits de conduite (vélo, puzzle de la mission, sourate récitée) et 1 fait de valeur (Sabr).
- **Rien qui fait peur** : faits 03, 05 et 09 marqués `sensible` (la fin de 29:14, la fin de 11:37 et le déluge touchent à la noyade). Jamais questionnés : la noyade du peuple et du fils (11:42-43), la menace (11:39), les « vagues comme des montagnes », « Que disparaissent les gens pervers ! » (11:44).
- **Nouh a répondu aux moqueurs** (11:38-39) : aucun fait ni aucune question ne dit qu'il s'est tu, et aucune mauvaise réponse « je me moque à mon tour » n'est présentée comme un défaut (elle contredirait le texte).
- **Non retenus** : le nombre « mille ans moins cinquante » (déjà au comité) ; « sous Nos yeux » ; « au nom d'Allah » (11:41) et le mont Joudi (11:44) : pas dans l'histoire, proposés plus bas.

## Questions (14)

| Type | Diff. 1 | Diff. 2 | Diff. 3 | Total |
| --- | --- | --- | --- | --- |
| vrai-faux | b01, b04, b10 | b02, b03 | b07, b09 | 7 (50 %) |
| situation | b11 | b12 | b13 | 3 |
| sens | b05 | | b14 | 2 |
| quoi | | b06 | | 1 |
| ou-quand | | b08 | | 1 |
| **Total** | **5** | **5** | **4** | **14** |

- Les 7 vrai-faux sont « vrai ». Plus de 25 % : leçon sur un prophète.
- Rattachées : `#q` → faits 08, 07 (`quoi`) ; `#r1` → 11, 10 (`qui`) ; `#r2` → 04 (`vrai-faux`, réponse « faux » sur un détail neutre : le nombre de gens qui ont écouté). Types inchangés.
- Questions existantes : aucune à réécrire. Les mauvaises réponses de `#q` (« une grande maison », « un grand jardin ») ne prêtent rien d'indigne à Nouh.

## Ce que j'ai refusé d'écrire

| Question écartée | Raison |
| --- | --- |
| « Qu'est-ce qu'Allah a demandé à Nouh de construire ? » (quoi) | Mauvaises réponses = ordres faux prêtés à Allah. Écrite en vrai-faux (b04) et en sens (b05, « qu'est-ce que l'arche ? »). |
| « Qu'a fait Nouh quand on se moquait de lui ? » avec « il a arrêté », « il s'est caché » | Indigne d'un prophète, même en mauvaise réponse ; et `#q` pose déjà la question. |
| « Combien d'années Nouh est-il resté ? » | Nombre exclu pour les 6-7 ans (point du comité). |
| « Qu'est-il arrivé à ceux qui n'étaient pas dans l'arche ? » / le fils de Nouh | Peur. |
| « Qui est monté dans l'arche ? » (autre forme) | Même savoir que `#r1`. |
| Situation « je me moque d'eux à mon tour » comme mauvaise réponse | Nouh a répondu aux moqueurs (11:38) : ce choix ferait juger sa réponse. |

## Questions dont je doute

1. **b05** : « Un arc-en-ciel » comme mauvaise réponse (les mots « arche » et « arc » se ressemblent) : tentant, pas absurde ; à confirmer.
2. **b08** (d'où est venue l'eau ?) : touche au déluge ; la réponse reste neutre (« du ciel et de la terre »), sans force ni noyade.
3. **b06** : « les notables » : mot de Hamidullah, un peu difficile au niveau 2.

## Vérification par script

Même script que les autres lots du niveau 2 (voir `croire-allah-entend-voit/notes.md`) : tout passe. Répétitions : **aucune** ; les plus proches sont les « Que veut dire le mot … ? » d'autres leçons (réponses différentes). `verser_lot.py` passe (essai hors du dépôt).

## Propositions hors leçon (pas dans les faits)

1. Hud 11:41 : Nouh dit « au nom d'Allah » en montant dans l'arche (lien avec `pratique-bismillah`).
2. Hud 11:44 : l'arche se pose sur le mont Joudi (fin calme de l'histoire).

## Points pour le comité

- [ ] Faits 03, 05, 09 (`sensible`) : aucune question sur la fin du peuple ; d'accord pour b08 (d'où est venue l'eau) au niveau 2 ?
- [ ] b05 : « arc-en-ciel » comme mauvaise réponse.
- [ ] Fait 06 : « l'arche est un grand bateau » (sens de الفلك).
- [ ] Exception aux 25 % (50 % de vrai-faux).
