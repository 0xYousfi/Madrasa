# Banque, étape 5 : lot « Le mariage avec Khadija » (`sira-khadija`)

*Rôles Sources, Scénario et Pédagogue, 15 décembre 2026. Niveau 3 (jeune arbre). Fichiers : `faits.json` (12 faits : 6 `verifie`, 6 `a_verifier`), `questions.json` (5 questions de révision, b01 à b05 ; `#q`, `#r1`, `#r2` rattachées).*

## La règle du 14 décembre appliquée

Presque tout le récit vient d'Ibn Ishaq sans chaîne complète (mursal selon al-A'zami ; version d'Ibn Sa'd « لا يصح » ; `recits-sira.md` n° 7). Ce qui suit « On raconte que… » (marchandises, Cham, Maysara, commerce, récit de Maysara) n'est **jamais questionné** : faits 06 à 08 `a_verifier`. Le même récit donne aussi, hors de la formule, « femme riche qui faisait du commerce », « elle lui a proposé le mariage » et « vingt-cinq ans » : faits 05, 09, 10, `a_verifier`, sans question. **Rien d'inventé sur le mariage** : ni âges, ni dot, ni demande ; le seul fait questionné du mariage est qu'il a eu lieu (al-Bukhari 3818).

## Ce qui a été vérifié

| Référence | Vérification | Résultat |
| --- | --- | --- |
| 'Aïcha, Khadija épouse du Prophète ﷺ | [sunnah.com/bukhari:3818](https://sunnah.com/bukhari:3818) (Manaqib al-Ansar, livre 63 hadith 43) : « مَا غِرْتُ عَلَى أَحَدٍ مِنْ نِسَاءِ النَّبِيِّ ﷺ مَا غِرْتُ عَلَى خَدِيجَةَ » ; « وَكَانَ لِي مِنْهَا وَلَدٌ » | Exact. Appuie « Khadija est devenue sa femme » |
| Ibn 'Abbas, « que la vérité » | al-Bukhari 4770 / Muslim 208a, déjà vérifiés pour le pilote (`fait-bon-caractere-verite-03`) : « مَا جَرَّبْنَا عَلَيْكَ إِلَّا صِدْقًا » | Exact ; appuie « il disait la vérité » |
| Ibn Hicham, Ar-Rahiq | Passages non relus en ligne | Restent « à vérifier par le comité », comme dans la leçon |

## Références de la leçon à corriger

1. Histoire : « À La Mecque vivait une femme respectée et riche… Elle faisait du commerce… Elle a entendu parler d'un jeune homme. » vient du **même récit faible** que la suite, mais se trouve **avant** « On raconte que… ». Proposition (au comité et à l'agent Scénario) : placer la formule plus tôt (« On raconte qu'elle a entendu parler d'un jeune homme… ») ou dire que la formule couvre tout le paragraphe. Aucune question ne porte sur ces phrases.
2. « Elle lui a proposé de se marier avec elle. Il avait vingt-cinq ans. » : Ibn Ishaq seulement ; l'âge est discuté. À confirmer par le comité ; sinon « Ils se sont mariés. » (une omission, pas un ajout).
3. Source al-Bukhari 3818 : écrire « Manaqib al-Ansar, livre 63 hadith 43 ».

## Questions existantes à réécrire

- **`#r2`** (vrai/faux « Avant d'être prophète, Muhammad ﷺ était déjà connu pour dire la vérité. ») : énoncé conforme ; le **retour** généralise (« à La Mecque, **tous** savaient… »), ce que 4770 ne dit pas. Réécriture du retour seulement :

```json
{
  "type": "vrai_faux",
  "difficulte": 3,
  "prompt": "Avant d'être prophète, Muhammad ﷺ était déjà connu pour dire la vérité.",
  "vrai": true,
  "feedback": "C'est vrai : les gens de La Mecque n'avaient trouvé chez lui que la vérité."
}
```
- `#q` → faits 03, 02 (`pourquoi`) : conforme ; « pourquoi » est accepté avant le niveau 6 parce que la raison est dite presque mot pour mot (« Il disait la vérité, et on pouvait lui faire confiance »). `#r1` → fait 01 (`qui`) : conforme.

## Choix faits pour les faits

- 12 faits : le mariage (3818) ; « connu pour dire la vérité » (4770) ; la confiance gagnée par l'honnêteté (question et phrase à retenir) ; six faits faibles `a_verifier` (pour mémoire, aucun questionnable) ; deux faits de conduite (être honnête chaque jour ; rapporter en entier ce qu'on confie).
- La monnaie rapportée (situation de la leçon) est déjà questionnée dans `sira-04-al-amin#b04` (même situation, même réponse) : ici, l'objet confié change (six gâteaux).
- **Hors leçon, proposé pour plus tard** (non questionné) : al-Bukhari 3818 dit aussi qu'il **parlait très souvent d'elle** (« يُكْثِرُ ذِكْرَهَا ») et envoyait de la viande à ses amies (« ثُمَّ يَبْعَثُهَا فِي صَدَائِقِ خَدِيجَةَ ») : une belle révision authentique (fidélité), si l'agent Scénario l'ajoute à l'histoire. Al-Bukhari 3820 (la salutation d'Allah à Khadija) : nouvelle source, non relue.

## Questions (5)

| Type | Diff. 1 | Diff. 2 | Diff. 3 | Total |
| --- | --- | --- | --- | --- |
| vrai-faux | b01, b03 | | b04 | 3 (60 %) |
| situation | | b02 | b05 | 2 (40 %) |
| **Total** | **2** | **1** | **2** | **5** |

- Vrai/faux : 2 « vrai », 1 « faux » (b04, l'argent qui donnerait la confiance : rien sur le Prophète ﷺ).
- Avec `#q`, `#r1`, `#r2` : **8 questions**, bien sous 15 : c'est le prix de la règle du 14 décembre. Toute question de plus porterait sur le voyage, Maysara, l'âge ou la demande en mariage.

## Ce que j'ai refusé d'écrire

| Question écartée | Raison |
| --- | --- |
| Cham, marchandises, Maysara, commerce, retour | « On raconte que… ». |
| Âge (25 ans), âge de Khadija, qui a demandé, dot | Ibn Ishaq seulement, discuté ; consigne : rien d'inventé. |
| « Khadija faisait du commerce » (vrai/faux) | Même récit faible, hors formule. |
| « Qui est devenue sa femme ? » (qui) | Même question que `#r1`. |
| « Que disait-on du jeune Muhammad ﷺ ? » (parole) | Paroles inventées prêtées aux gens ; « jamais menti » déjà dans le pilote. |
| Situation de la monnaie | Répète `sira-04-al-amin#b04`. |
| Vrai/faux « on lui faisait confiance parce qu'il était riche » | Phrase fausse sur le Prophète ﷺ ; b04 la pose sur l'enfant. |

## Questions dont je doute

1. **b02** : « Je promets beaucoup, sans le faire » est la plus tentante ; le retour explique.
2. **b05** : chiffre « six » donné dans l'énoncé (cadre), pas un fait de Sira.

## Vérification par script

`/tmp/l3work/verifier.py` : tout passe (aucune question ni question rattachée sur un fait `a_verifier` ; aucun mot « Cham », « Maysara », « vingt-cinq »). Aucune répétition avec la banque, les lots (niveaux 1 à 3), le pilote, les révisions ni les réécritures. `verser_lot.py` passe (essai hors du dépôt).

## Points pour le comité

- [ ] Où commence « On raconte que… » dans l'histoire (phrases 1 à 3, et la demande en mariage).
- [ ] L'âge de vingt-cinq ans dans l'histoire (aucune question ne le reprend).
- [ ] `#r2` : retour « tous savaient » ; réécriture ci-dessus.
- [ ] Proposition : une révision authentique sur al-Bukhari 3818 (« il parlait très souvent d'elle »), si l'histoire l'ajoute.
- [ ] Traduction de sens de 3818 écrite par l'agent.
