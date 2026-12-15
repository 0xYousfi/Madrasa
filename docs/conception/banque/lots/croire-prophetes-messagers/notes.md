# Banque, étape 5 : lot « Les prophètes et les messagers » (`croire-prophetes-messagers`)

*Agents Sources, Scénario et Pédagogue, 15 décembre 2026. Niveau 3 (jeune arbre). Fichiers : `faits.json` (10 faits, tous `verifie`), `questions.json` (9 questions de révision, b01 à b09 ; `#q`, `#r1`, `#r2` rattachées).*

## Ce qui a été vérifié

| Référence de la leçon | Vérification | Résultat |
| --- | --- | --- |
| an-Nahl 16:36 | `traduction_fr.json` : « Nous avons envoyé dans chaque communauté un Messager, [pour leur dire] : "Adorez Allah… » | Conforme |
| al-Anbiya 21:25 | « …aucun Messager à qui nous n'ayons révélé : "Point de divinité [véritable] en dehors de Moi. Adorez-moi donc !" » | Conforme |
| an-Nisa 4:164 | « Et il y a des Messagers dont Nous t’avons raconté l’histoire précédemment, et des Messagers dont Nous ne t’avons point raconté l’histoire » | Conforme |
| al-Ahzab 33:40 | « …le messager d’Allah et le dernier des Prophètes. » ; as-Sa'di (quran.ksu.edu.sa) ne dit pas mot pour mot « plus de prophète après lui » | Conforme par le texte de Hamidullah |
| al-Baqara 2:285 | « Nous ne faisons aucune distinction entre Ses Messagers. » | Conforme |
| Bukhari 3443 | [sunnah.com/bukhari:3443](https://sunnah.com/bukhari:3443) : livre 60, hadith 113, Abu Hurayra. « وَالأَنْبِيَاءُ إِخْوَةٌ لِعَلاَّتٍ، أُمَّهَاتُهُمْ شَتَّى، وَدِينُهُمْ وَاحِدٌ » | Exact |
| Muslim 2365 | [2365a](https://sunnah.com/muslim:2365a) (livre 43, hadith 188) : « الأَنْبِيَاءُ أَوْلاَدُ عَلاَّتٍ », **sans** « دينهم واحد » ; [2365c](https://sunnah.com/muslim:2365c) (livre 43, hadith 190, Hammam ibn Munabbih) : « الأَنْبِيَاءُ إِخْوَةٌ مِنْ عَلاَّتٍ وَأُمَّهَاتُهُمْ شَتَّى وَدِينُهُمْ وَاحِدٌ » | Écrire **2365c** |

## Références de la leçon à corriger (`sources` du JSON)

1. Hadith des frères : « Sahih al-Bukhari 3443 ; Sahih Muslim 2365c (sunnah.com, livre 43 hadith 190) » ; retirer « à vérifier par le comité ».
2. Adam cité parmi les prophètes sans source dans la leçon (point déjà ouvert) : le comité choisit le texte (aucun n'est ajouté ici).
3. an-Nisa 4:163 (Noé, Abraham, Jésus) appuie la liste des noms de l'histoire ; elle n'est pas dans les `sources` (4:164 seulement, qui nomme Moïse). L'ajouter.

## Choix faits pour les faits

- 8 faits de fond : messagers envoyés à beaucoup de peuples (16:36), même message (21:25), Nouh-Ibrahim-Moussa-'Issa prophètes (4:163-164), histoires racontées de certains (4:164), le dernier des prophètes (33:40), les prophètes frères et leur religion une (deux faits, même hadith), croire en tous (2:285).
- 1 fait de conduite (09) et 1 fait de sens (10) : « 'alayhi s-salam ».
- **Non retenus** : Adam prophète (sans source dans la leçon) ; un nombre de prophètes ; nabi / rasoul ; « Nous les aimons » (pas dans 2:285) ; « frères de même père, mères différentes » (image du hadith, pas dans la leçon).

## Questions (9)

| Type | Diff. 1 | Diff. 2 | Diff. 3 | Total |
| --- | --- | --- | --- | --- |
| vrai-faux | b01, b03 | b02, b04, b06 | b05, b07 | 7 (78 %) |
| sens | | b08 | | 1 |
| situation | b09 | | | 1 |
| **Total** | **3** | **4** | **2** | **9** |

- Les 7 vrai-faux sont « vrai » : aucune phrase fausse sur Allah ou un prophète.
- Rattachées : `#q` → fait 05 (`qui`) ; `#r1` → fait 06 (`quoi`) ; `#r2` → fait 04 (`vrai-faux`).

## Questions existantes

**`#q`** (« Qui est le dernier des prophètes ? », mauvaises réponses Ibrahim et Nouh) : gardée. Ce sont des noms de prophètes, sans parole ni acte prêté ; chaque retour dit qu'il est un grand prophète venu avant. À confirmer par le comité.

**`#r1`** à réécrire : l'énoncé commence par « D'après le Prophète ﷺ » et ses mauvaises réponses (« Des anges », « Des voisins ») lui prêtent un enseignement faux (règle du 14 décembre). Proposition, vrai/faux VRAI :

```json
{"type": "vrai_faux", "difficulte": 2, "prompt": "Tous les prophètes sont des frères, a enseigné le Prophète ﷺ.", "vrai": true,
 "feedback": "C'est vrai. Des prophètes frères, avec un seul message : adorer Allah."}
```

Fait 06, type `vrai-faux`. **Si elle est acceptée, retirer b04** (même clé).

`#r2` (histoire de certains, pas de tous) : gardée.

## Ce que j'ai refusé d'écrire

| Question écartée | Raison |
| --- | --- |
| « Qui a dit que les prophètes sont des frères ? » (qui) | Un autre prophète en mauvaise réponse se verrait prêter une parole. |
| « Quel message tous les prophètes ont-ils apporté ? » (quoi) | Mauvaises réponses = faux messages prêtés aux prophètes. |
| « Combien y a-t-il de prophètes ? » | Nombre non donné (chiffres discutés). |
| Situation « Un copain croit en Moussa, pas en 'Issa » | Choix proches de la mécréance. |
| « Que veut dire 'alayhi s-salam ? » (forme « Que veut dire… ») | Répétition avec bon-caractere-salam b02 (« as-salamu 'alaykum ») ; réécrite en b08. |
| « Le Prophète ﷺ a dit que les prophètes sont des frères. » | Répétition avec bon-caractere-partager b08 et croire-les-anges b01 ; réécrite (b04). |
| L'intrus (Nouh, Ibrahim, Moussa, un compagnon) | Dire qu'un prophète n'en est pas un, même comme mauvais choix. |

## Questions dont je doute

1. **b08** : mauvaises réponses « Un bon appétit », « Une bonne nuit »… : formules du quotidien, assez tentantes à 6-7 ans ? (sans rien de faux sur un prophète).
2. **b07** (« Nous croyons en tous les messagers d'Allah. ») : 2:285 dit « aucune distinction » ; je n'ai pas écrit « tous pareils » (2:253).

## Vérification par script

Même script que `croire-les-livres/notes.md` : tout passe. Répétitions : **aucune** (la plus proche : b04 / pratique-01-pourquoi-ablutions b07, énoncé 0,41). `verser_lot.py` passe (essai hors du dépôt).

## Points pour le comité

- [ ] Réécriture de `#r1` ; `#q` gardée (noms de prophètes en mauvaises réponses).
- [ ] Muslim 2365c (et non 2365a) pour « leur religion est une ».
- [ ] Adam parmi les prophètes : source à ajouter à la leçon.
- [ ] Fait 09 : « 'alayhi s-salam » présenté comme usage, sans dire si c'est obligatoire.
- [ ] 78 % de vrai-faux (leçon sur les prophètes, règle du 14 décembre).
- [ ] Traductions de sens du hadith écrites par l'agent.
