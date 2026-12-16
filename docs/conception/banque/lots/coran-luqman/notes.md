# Banque, étape 5 : lot « Luqman conseille son fils » (`coran-luqman`)

*Rôles Sources, Scénario et Pédagogue, 16 décembre 2026. Niveau 5. Fichiers : `faits.json` (18 faits, tous `verifie`), `questions.json` (14 questions de révision, b01 à b14 ; `#q`, `#r1`, `#r2` rattachées).*

**Règle suivie :** les conseils de Luqman tels que dans 31:12-19, traduction Hamidullah. Aucune mauvaise réponse ne change ses conseils (paroles rapportées par le Coran) : les conseils sont questionnés en vrai/faux « vrai », et en situations où l'enfant agit. Luqman n'est jamais appelé prophète (divergence rapportée par as-Sa'di). Les versets 14-15 (les parents) restent à la leçon du respect des parents.

## Ce qui a été vérifié

| Référence de la leçon | Vérification | Résultat |
| --- | --- | --- |
| Luqman 31:12-19 | Hamidullah (`traduction_fr.json`) relu : « Nous avons effectivement donné à Luqmân la sagesse » ; « Ô mon fils, ne donne pas d’associé à Allah, car l’association à [Allah] est vraiment une injustice énorme » ; « fût-ce le poids d’un grain de moutarde, au fond d’un rocher… Allah le fera venir » ; « accomplis la prière (As-Salât), commande le convenable, interdis le blâmable et endure ce qui t’arrive avec patience » ; « ne détourne pas ton visage des hommes, et ne foule pas la terre avec arrogance » ; « Sois modeste dans ta démarche, et baisse ta voix » | Conforme à la note de la leçon |
| as-Sa'di sur 31:12 | [sura31-aya12](https://quran.ksu.edu.sa/tafseer/saadi/sura31-aya12.html) : « واختلف المفسرون، هل كان لقمان نبيا، أو عبدا صالحا؟ واللّه تعالى لم يذكر عنه إلا أنه آتاه الحكمة » | « Un homme très sage » (histoire) est juste ; ne jamais dire « prophète » |
| as-Sa'di sur 31:13-19 | Non relu dans ce lot (une page par verset) | Les faits s'appuient sur Hamidullah |

## Références de la leçon à corriger

1. **Question `#r1` : le texte de la base et celui de la leçon diffèrent.** Base (`0001_existant.sql`) : « marche tranquillement, et … ta voix » ; leçon : « « Sois modeste dans ta démarche, et … ta voix. » ». À réaligner (la réécriture proposée plus bas règle le problème).
2. Histoire : « Allah voit tout, même une graine minuscule cachée dans un rocher » : le verset dit « Allah le fera venir » ; « voit tout » est le sens (science d'Allah) : ajouter « sens selon as-Sa'di sur 31:16 » à la note, après relecture. Au comité.
3. Histoire : « Ne pas détourner son visage des gens, par orgueil » : « par orgueil » vient du sens (as-Sa'di), Hamidullah dit seulement « ne détourne pas ton visage des hommes » ; à appuyer de la même façon.

## Choix faits pour les faits

- 13 faits du Coran : la sagesse donnée, les conseils au fils, ne rien associer à Allah, l'association est une injustice énorme, le grain dans le rocher, « Doux et Connaisseur », la prière, ordonner le bien, la patience, le visage, la marche sans arrogance, la démarche et la voix, les conseils dans la sourate Luqman ; 1 fait de vocabulaire (hikma) ; 4 faits de conduite (parler doucement, se tourner vers celui qui parle, prier à l'heure, écouter le conseil de Papi).
- Le fait 03-04 (ne rien associer à Allah) porte l'idée « adorer Allah seul » de la leçon : questions b03 et b04.
- **Non retenus** : 31:14-15 (les parents : autre leçon), « Sois reconnaissant » (31:12 : pas dans l'histoire), « interdis le blâmable » à part, « Allah n'aime pas le présomptueux », la voix des ânes (pourrait servir à se moquer).

## Questions (14)

| Type | Diff. 1 | Diff. 2 | Diff. 3 | Total |
| --- | --- | --- | --- | --- |
| vrai-faux | b01, b03, b14 | b05, b06, b09 | b04, b07, b08 | 9 (64 %) |
| situation | b10 | b11, b12 | b13 | 4 |
| sens |  | b02 |  | 1 |
| **Total** | **4** | **6** | **4** | **14** |

- Les 9 vrai/faux sont « vrai ». Les situations n'ont aucune mauvaise réponse sur Luqman : ce sont des gestes d'enfant.
- b12 (l'heure de la prière) : sans rien sur l'obligation à cet âge ; « Je prie en courant, très vite » a un retour doux (« avec calme »).
- Rattachées : `#q` → fait 05 (`quoi` → **`vrai-faux`**) ; `#r1` → fait 12 (`complete` → **`vrai-faux`**) ; `#r2` → fait 07 (`vrai-faux`).

## Questions existantes à réécrire (propositions)

**`#q`** : « D'après Luqman, où était cachée la graine qu'Allah voit ? » ; « Dans une poche », « Dans un panier » changent une parole rapportée par le Coran (et la question commence par « D'après Luqman »). Proposition, deux choix :

```json
{
  "prompt": "Luqman a parlé d'un grain au fond d'un rocher : Allah le fera venir. Est-ce vrai ?",
  "choices": [
    { "text": "C'est vrai", "correct": true, "feedback": "Oui ! Rien n'est caché pour Allah, même un tout petit grain." },
    { "text": "C'est faux", "correct": false, "feedback": "Écoute encore Luqman : même un grain dans un rocher… ?" }
  ]
}
```

Fait 05, type `vrai-faux`. Aucune question b n'a cette clé : **rien à retirer**.

**`#r1`** : « Complète : … et … ta voix » ; « lève », « change » complètent un verset par un mot faux (règle de `creation-mon-corps#r1`, niveau 4). Proposition, vraie :

```json
{
  "type": "vrai_faux",
  "difficulte": 2,
  "prompt": "Luqman a dit à son fils : « Sois modeste dans ta démarche, et baisse ta voix »",
  "vrai": true,
  "feedback": "C'est vrai. On marche tranquillement, et on parle doucement."
}
```

Fait 12, type `vrai-faux` (citation mot pour mot de 31:19). Aucune question b n'a cette clé : **rien à retirer**.

**`#r2`** (« Luqman a conseillé à son fils d'accomplir la prière. », vrai) : gardée.

## Ce que j'ai refusé d'écrire

| Question écartée | Raison |
| --- | --- |
| « Quel conseil Luqman a-t-il donné ? » (quoi, parole) | Faux conseils prêtés à une parole rapportée par le Coran. |
| « Complète : … » sur un verset | Verset complété par un mot faux. |
| « Qui a donné ces conseils ? » (qui) | Mauvaises réponses = prophètes à qui on prêterait ses paroles. |
| La voix des ânes | Peut servir à se moquer. |
| « Luqman était un prophète : vrai/faux » | Divergence des commentateurs. |
| « Luqman a conseillé d'ordonner le bien » (1er jet de b05) | Répétait `#r2` (0,48, même réponse) : réécrite. |

## Questions dont je doute

1. **b04** (« l'association est une injustice énorme ») : mot difficile ; le retour l'explique (« adorer autre chose qu'Allah »).
2. **b09** (« infiniment Doux et Parfaitement Connaisseur ») : sans guillemets (deux phrases) ; mots de Hamidullah, non dits dans l'histoire.
3. **b02** proche de `bon-caractere-aider-maison#b05` par l'énoncé (0,67), réponses différentes.

## Vérification par script

`/home/claude/build5/verif.py` : tout passe ; citations trouvées dans Hamidullah. Répétitions contre tous les lots (niveau 5 compris), les leçons, réécritures comprises, et l'arabe : **aucune** (b05 réécrite).

## Points pour le comité

- [ ] Réécritures de `#q` et `#r1` (et le texte de `#r1` différent entre la base et la leçon).
- [ ] « Allah voit tout » et « par orgueil » : sens d'as-Sa'di sur 31:16 et 31:18 à relire et à citer.
- [ ] Luqman jamais appelé prophète (as-Sa'di rapporte la divergence).
