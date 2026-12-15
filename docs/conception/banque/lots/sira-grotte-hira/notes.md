# Banque, étape 5 : lot « La grotte de Hira : « Lis ! » » (`sira-grotte-hira`)

*Rôles Sources, Scénario et Pédagogue, 15 décembre 2026. Niveau 3 (jeune arbre). Fichiers : `faits.json` (18 faits, tous `verifie`), `questions.json` (10 questions de révision, b01 à b10 ; `#q`, `#r1`, `#r2` rattachées).*

**Ligne suivie** : Jibril n'est jamais décrit ; rien qui fait peur. L'ange qui le serre trois fois (« فَغَطَّنِي ») n'est ni raconté ni questionné. Le retour « le cœur tremblant » (« يَرْجُفُ فُؤَادُهُ ») et sa peur ne deviennent jamais une question : seul le fait qu'il est rentré chez Khadija est questionné (b06), sans un mot sur la peur. Waraqa n'est pas dans la leçon.

## Ce qui a été vérifié

| Référence | Vérification | Résultat |
| --- | --- | --- |
| Hadith de 'Aïcha | [sunnah.com/bukhari:3](https://sunnah.com/bukhari:3) (Bad' al-Wahy, livre 1 hadith 3) : « ثُمَّ حُبِّبَ إِلَيْهِ الْخَلاَءُ، وَكَانَ يَخْلُو بِغَارِ حِرَاءٍ فَيَتَحَنَّثُ فِيهِ ـ وَهُوَ التَّعَبُّدُ ـ اللَّيَالِيَ ذَوَاتِ الْعَدَدِ » ; « فَجَاءَهُ الْمَلَكُ فَقَالَ اقْرَأْ » ; « مَا أَنَا بِقَارِئٍ » ; « فَدَخَلَ عَلَى خَدِيجَةَ » ; « كَلاَّ وَاللَّهِ مَا يُخْزِيكَ اللَّهُ أَبَدًا، إِنَّكَ لَتَصِلُ الرَّحِمَ، وَتَحْمِلُ الْكَلَّ، وَتَكْسِبُ الْمَعْدُومَ، وَتَقْرِي الضَّيْفَ، وَتُعِينُ عَلَى نَوَائِبِ الْحَقِّ » | Exact, numéro juste |
| Quarante ans | [sunnah.com/bukhari:3902](https://sunnah.com/bukhari:3902) (Manaqib al-Ansar, livre 63 hadith 127, Ibn 'Abbas) : « بُعِثَ رَسُولُ اللَّهِ ﷺ لأَرْبَعِينَ سَنَةً » | Exact |
| Al-'Alaq (96), 1-5 | Arabe et Hamidullah copiés par script : 1 : « Lis, au nom de ton Seigneur qui a créé, » | L'histoire cite le verset 1 mot pour mot |
| Le nom Jibril | al-Bukhari 3 dit « l'ange » (الْمَلَكُ). Le nom vient d'al-Baqara 2:97 (Hamidullah : « … c’est lui qui, avec la permission d’Allah, a fait descendre sur ton cœur cette révélation », Gabriel) et de l'explication de « an-Namus » par Jibril (al-Buti, *Fiqh as-Sira* p. 63, shamela) | Identification reçue de tous ; fait 06 `verifie`, référence de tafsir à ajouter par le comité s'il le souhaite |

## Références de la leçon à corriger

1. Ajouter **al-Baqara 2:97** (ou un tafsir) pour le nom « Jibril » : al-Bukhari 3 dit seulement « l'ange ».
2. Note de la source al-Bukhari 3 : les paroles de Khadija entre guillemets sont une traduction de l'agent (à fixer par le comité).
3. Phrase à retenir « **Le Coran a commencé par un mot : lis !** » et `pratique-bismillah#b01` (« Le Coran commence par Bismillah », vrai) : deux vérités (ordre de la révélation, ordre du Mushaf) qu'un enfant peut confondre ; le script les a d'ailleurs trouvées trop proches (0,48). Proposition : « **La révélation a commencé par un mot : lis !** » (au comité et à l'agent Scénario).

## Questions existantes à réécrire

- **`#r1`** (« Quel âge avait Muhammad ﷺ quand Jibril est venu ? ») : le retour du choix « Vingt-cinq ans » affirme « Ça, c'est son mariage avec Khadija ! » : âge d'Ibn Ishaq, discuté, `a_verifier` (`sira-khadija`, fait 10). Réécriture du retour seulement :

```json
{
  "text": "Vingt-cinq ans",
  "correct": false,
  "feedback": "Il était plus grand. Quel âge avait-il, dans la grotte de Hira ?"
}
```
  Type à corriger : `quoi` → **`combien`** (fait 04).
- **`#r2`** (« Khadija a rassuré le Prophète ﷺ : tu aides les faibles, Allah ne t'humiliera jamais. ») : la question ne porte pas sur la peur, mais « rassuré » la suppose. Proposition légère (même fait, même réponse) :

```json
{
  "type": "vrai_faux",
  "difficulte": 3,
  "prompt": "Khadija a dit au Prophète ﷺ : tu aides les faibles, Allah ne t'humiliera jamais.",
  "vrai": true,
  "feedback": "C'est vrai : elle lui a rappelé tout le bien qu'il faisait."
}
```
- **`#q`** (« quel est le premier mot que Jibril a dit… ? ») : type `quoi` → **`parole`**. Les mauvaises réponses « Prie ! » et « Écoute ! » mettent un mot faux dans la bouche de l'ange : rien d'indigne, mais à signaler au comité (`pedagogue.md` §3.5).

## Choix faits pour les faits

- 18 faits : la grotte, l'isolement, l'adoration plusieurs nuits, quarante ans (3902), l'ange, son nom, « Lis ! », « je ne sais pas lire », le verset 96:1, la phrase à retenir, le retour chez Khadija, « Allah ne t'humiliera jamais », trois qualités dites par la leçon (famille, faibles, invités), le mot iqra', deux conduites (rappeler à quelqu'un le bien qu'il fait ; Bismillah avant de lire).
- Les deux autres qualités du hadith (« تَكْسِبُ الْمَعْدُومَ », « تُعِينُ عَلَى نَوَائِبِ الْحَقِّ ») ne sont pas dans la leçon : pas de fait.
- Fait 18 (Bismillah avant de lire) : aucune question, déjà dans `pratique-bismillah#b03`.

## Questions (10)

| Type | Diff. 1 | Diff. 2 | Diff. 3 | Total |
| --- | --- | --- | --- | --- |
| vrai-faux | b02 | b03, b05 | b06, b08 | 5 (50 %) |
| qui | | b04 | b07 | 2 |
| ou-quand | b01 | | | 1 |
| situation | b09 | | | 1 |
| sens | | | b10 | 1 |
| **Total** | **3** | **3** | **4** | **10** |

- Les 5 vrai/faux sont « vrai ». b05 cite le verset 1 mot pour mot (Hamidullah), entre guillemets : ce n'est pas une question « compléter ». Avec `#q`, `#r1`, `#r2` : 13 questions.

## Ce que j'ai refusé d'écrire

| Question écartée | Raison |
| --- | --- |
| Tout sur la peur, le cœur tremblant, l'ange qui serre | Consigne : rien qui fait peur. |
| Toute description de Jibril | Ghayb ; consigne. |
| « Qu'a répondu Muhammad ﷺ à l'ange ? » (parole) | Mauvaises réponses = paroles inventées dans sa bouche. Remplacée par le vrai/faux b03. |
| « Quels sont les premiers versets ? » (choix) | Mauvaises réponses = autres versets ou versets inventés ; « premier » est discuté pour al-Muddaththir (al-Bukhari 4922). Remplacée par le vrai/faux b05. |
| « Quel ange est venu ? » avec d'autres noms d'anges | Peu de noms sûrs ; certains font peur (l'ange de la mort). b04 oppose des personnes. |
| « Quelle belle action Khadija a-t-elle rappelée ? » (choix) | Toute bonne action en mauvaise réponse serait à moitié vraie. |
| Vrai/faux « Le Coran a commencé par un mot : lis ! » | Répétait `pratique-bismillah#b01` (0,48) ; voir la proposition ci-dessus. |
| Mauvaise réponse « Récite ! » pour iqra' (b10) | À moitié vraie (اقرأ veut aussi dire « récite »). |
| Waraqa, an-Namus | Absents de la leçon. |

## Questions dont je doute

1. **b06** (« rentré chez Khadija ») : proche du moment de la peur ; l'énoncé et le retour n'en disent rien.
2. **b04**, **b07** : les mauvaises réponses (oncle, grand-père, Halima, un marchand, un berger, un voisin) ne sont pas toutes du même moment ; aucune n'est à moitié vraie.
3. **b10** (iqra') : le mot est le nom de la valeur de la leçon ; difficulté 3.

## Vérification par script

`/tmp/l3work/verifier.py` : tout passe ; aucune répétition avec la banque, les lots (niveaux 1 à 3), le pilote, les révisions ni les réécritures proposées (dont `#r2` ci-dessus). `verser_lot.py` passe (essai hors du dépôt).

## Points pour le comité

- [ ] Le nom « Jibril » : référence à ajouter (2:97 ou tafsir).
- [ ] Phrase à retenir : « Le Coran a commencé » ou « La révélation a commencé » (confusion possible avec Bismillah).
- [ ] `#r1` : retour qui donne l'âge du mariage (25 ans, discuté) ; type `combien`.
- [ ] `#r2` : « rassuré » → « a dit » (proposition).
- [ ] `#q` : mots faux dans la bouche de l'ange (« Prie ! », « Écoute ! ») ; type `parole`.
- [ ] Traductions de sens d'al-Bukhari 3 et 3902 écrites par l'agent.
