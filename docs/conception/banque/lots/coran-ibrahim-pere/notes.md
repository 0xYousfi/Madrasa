# Banque, étape 5 : lot « Ibrahim et son père » (`coran-ibrahim-pere`)

*Agents Sources, Scénario et Pédagogue, 15 décembre 2026. Niveau 2 (pousse). Fichiers : `faits.json` (13 faits, tous `verifie`), `questions.json` (10 questions de révision, b01 à b10 ; `#q`, `#r1`, `#r2` rattachées).*

## Ce qui a été vérifié

| Référence de la leçon | Vérification | Résultat |
| --- | --- | --- |
| Maryam 19:41-48 | `traduction_fr.json` (Hamidullah écrit « Abraham ») : v. 41 « C’était un très véridique et un Prophète. » ; v. 42-45 commencent par « Ô mon cher père ! » (quatre fois, يَـٰٓأَبَتِ) ; v. 42 « Pourquoi adores-tu ce qui n’entend ni ne voit, et ne te profite en rien ? » ; v. 43 « suis-moi donc, je te guiderai sur une voie droite » ; v. 46 « éloigne-toi de moi pour bien longtemps » ; v. 47 « "Paix sur toi", dit Abraham. » | Conforme |
| Sens selon as-Sa'di | Relu sur quran.ksu.edu.sa : 19:42 « مهجنا له عبادة الأوثان » ; 19:43 « وفي هذا من لطف الخطاب ولينه، ما لا يخفى » ; 19:47 « ولم يشتمه، بل صبر، ولم يقابل أباه بما يكره » | Conforme : la douceur est bien dite par as-Sa'di (sur 19:43 et 19:47) |

## Références de la leçon à corriger (`sources` du JSON)

1. Note de 19:41-48 : préciser où as-Sa'di relève la douceur : **19:43** (« لطف الخطاب ولينه ») et **19:47** (« ولم يشتمه… ولم يقابل أباه بما يكره »).
2. Histoire : « Pourquoi adores-tu ce qui n'entend ni ne voit… » : Hamidullah écrit « n’entend » (apostrophe ’) et la phrase continue (« et ne te profite en rien ? ») ; même cas que le verset 6 d'al-Fatiha (« … »). Typographie à trancher par le comité.
3. `docs/verification/coran-ibrahim-pere.md` cite al-An'am 6:74, absente des `sources` de la leçon : l'ajouter ou la retirer de la fiche.

## Choix faits pour les faits

- 7 faits de fond (Coran) : le père adorait des statues qui n'entendent ni ne voient, Ibrahim prophète (19:41), « Ô mon cher père ! » plusieurs fois (mot pour mot), la question « pourquoi adorer… » (discours indirect), l'offre de le guider sur une voie droite, « éloigne-toi de moi », « Paix sur toi » (mot pour mot).
- 2 faits de tafsir (as-Sa'di) : la douceur de ses paroles (19:43) ; il n'a pas répondu par des mots durs (19:47).
- 3 faits de conduite et 1 fait de valeur (Rifq).
- **Le père d'Ibrahim** : uniquement ce que disent 19:42-47, sans moquerie ni jugement. Jamais questionnés : la menace de lapidation (19:46, fait 06 `sensible`), la demande de pardon et sa suite (19:47 ; 9:114), les versets 44-45 (le Diable, le châtiment), le nom Azar (6:74, hors leçon).
- **Le nombre « quatre »** n'est pas dit dans l'histoire (« plusieurs fois ») : pas de question « combien ».

## Questions (10)

| Type | Diff. 1 | Diff. 2 | Diff. 3 | Total |
| --- | --- | --- | --- | --- |
| vrai-faux | b01, b02, b05 | b03 | b04, b06 | 6 (60 %) |
| situation | b07 | b08 | b09 | 3 |
| sens | | b10 | | 1 |
| **Total** | **4** | **3** | **3** | **10** |

- Les 6 vrai-faux sont « vrai » ; aucune mauvaise réponse ne parle d'Ibrahim : il n'apparaît que dans les retours, toujours en modèle.
- Rattachées : `#q` → faits 07, 09 (type **`parole`**, au lieu de `quoi`) ; `#r1` → 03 (type **`parole`**, au lieu de `quoi`) ; `#r2` → 01, 04 (`vrai-faux`).

## Questions existantes à réécrire (propositions)

Les deux questions à choix de la leçon mettent dans la bouche d'Ibrahim des paroles qu'il n'a pas dites (règle du 14 décembre : jamais de mauvaise réponse qui prête à un prophète une parole fausse). Les mots ne sont pas indignes (« Bismillah », « Ô mon ami »), mais « Ô mon peuple » est une parole qu'Ibrahim a dite **à son peuple** (6:78) : à moitié vraie.

**`#q`** (question de la leçon) : garder la réponse « Paix sur toi », mettre les autres paroles dans la bouche de l'enfant.

```json
{
  "prompt": "Quelqu'un se fâche très fort contre toi. Que peux-tu répondre, comme Ibrahim à son père ?",
  "choices": [
    {"text": "« Tu es méchant ! »", "correct": false, "feedback": "Ce mot blesse. Qu'a répondu Ibrahim à son père fâché ?"},
    {"text": "« Paix sur toi »", "correct": true, "feedback": "Oui ! Comme Ibrahim : il n'a pas crié, il est resté doux."},
    {"text": "« Laisse-moi tranquille ! »", "correct": false, "feedback": "Ça fâche encore plus. Qu'a répondu Ibrahim à son père ?"}
  ]
}
```

Type `situation`, faits 11 et 07. **Si elle est acceptée, retirer b08** (même clé : fait 11, situation).

**`#r1`** : vrai/faux VRAI.

```json
{
  "type": "vrai_faux",
  "difficulte": 2,
  "prompt": "Ibrahim appelait son père avec douceur : « Ô mon cher père ! »",
  "vrai": true,
  "feedback": "C'est vrai : il le lui a dit plusieurs fois, avec douceur."
}
```

Fait 03, type `vrai-faux`. **Si elle est acceptée, retirer b02** (même clé).

`#r2` (« adorait des statues qui n'entendent pas et ne voient pas ») : gardée ; rien de dur ni de moqueur.

## Ce que j'ai refusé d'écrire

| Question écartée | Raison |
| --- | --- |
| « Qu'a dit Ibrahim à son père ? » (parole, autres formes) | Paroles inventées dans la bouche d'un prophète. |
| « Combien de fois Ibrahim dit-il « Ô mon cher père ! » ? » | « Quatre » n'est pas dit dans l'histoire. |
| « Qui adorait des statues ? » (qui) | « Ibrahim » serait une mauvaise réponse indigne. |
| « Que voulait faire le père d'Ibrahim ? » | Menace de lapidation : dureté, peur. |
| « Ibrahim n'a pas répondu par des mots durs » (vrai-faux) | Phrase négative (refusée par la grille) ; le fait sert d'appui à `#q` et b05. |
| « Complète : Ô mon cher … » | Un mauvais choix ferait un faux verset. |
| Mauvaise réponse « Ibrahim s'est fâché » / « il a crié » | Indigne d'un prophète. |

## Questions dont je doute

1. **b04** (« Le père d'Ibrahim lui a dit de s'éloigner de lui. ») : fidèle au texte et sans la menace ; utile pour comprendre « Paix sur toi ». À garder si le comité juge la phrase assez douce.
2. **b09** (Papa dit non) : la douceur envers un parent, sans parler d'obéissance (autre leçon).

## Vérification par script

Même script que les autres lots du niveau 2 (voir `croire-allah-entend-voit/notes.md`) : tout passe ; « Ô mon cher père ! » et « Paix sur toi » trouvés mot pour mot dans Hamidullah. Répétitions : **aucune**. `verser_lot.py` passe (essai hors du dépôt).

## Propositions hors leçon (pas dans les faits)

1. Ta-Ha 20:44 : Allah demande à Moussa et Haroun de parler « gentiment » à Pharaon (lien avec le Rifq, spirale avec `croire-allah-entend-voit`).
2. Hadith de 'Aïcha sur le rifq (Sahih Muslim, livre al-Birr) : numéro et texte à relever sur sunnah.com avant tout usage.

## Points pour le comité

- [ ] Réécritures proposées de `#q` et `#r1` (paroles prêtées à Ibrahim ; « Ô mon peuple » à moitié vrai).
- [ ] b04 et fait 06 (`sensible`) : « lui a dit de s'éloigner ».
- [ ] Faits 08-09 : traductions de sens d'as-Sa'di écrites par l'agent.
- [ ] Typographie de la citation de 19:42 dans l'histoire.
- [ ] Exception aux 25 % (60 % de vrai-faux).
