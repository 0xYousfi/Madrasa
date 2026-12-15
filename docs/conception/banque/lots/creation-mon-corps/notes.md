# Banque, étape 5 : lot « Mon corps, un cadeau d'Allah » (`creation-mon-corps`)

*Rôles Sources, Scénario et Pédagogue, 15 décembre 2026. Niveau 4. Fichiers : `faits.json` (14 faits : 13 `verifie`, 1 `a_verifier`), `questions.json` (7 questions de révision, b01 à b07 ; `#q`, `#r1`, `#r2` rattachées).*

**Règle suivie :** rien d'intime, rien de médical discuté. Le conseil aux parents sur les parties intimes reste aux parents : jamais une question à l'enfant. Pas de régime, pas d'heure de sommeil, pas de maladie ; les gestes restent simples (dormir à l'heure, aider, bien parler).

## Ce qui a été vérifié

| Référence de la leçon | Vérification | Résultat |
| --- | --- | --- |
| at-Tin 95:4 | Hamidullah : « Nous avons certes créé l’homme dans la forme la plus parfaite. » ; [as-Sa'di](https://quran.ksu.edu.sa/tafseer/saadi/sura95-aya4.html) : « تام الخلق، متناسب الأعضاء، منتصب القامة » | Conforme ; l'histoire dit « la plus belle forme » (paraphrase sans guillemets) |
| al-Balad 90:8-9 | « Ne lui avons-Nous pas assigné deux yeux, et une langue et deux lèvres ? » | Conforme ; « pour voir le ciel » et « pour parler » sont ajoutés par l'histoire |
| an-Nahl 16:78 | « …et vous a donné l’ouïe, les yeux et les cœurs (l’intelligence), afin que vous soyez reconnaissants. » ; [as-Sa'di](https://quran.ksu.edu.sa/tafseer/saadi/sura16-aya78.html) : « وذلك لأجل أن يشكروا الله، باستعمال ما أعطاهم من هذه الجوارح في طاعة الله » | Conforme ; « on l'utilise pour faire le bien » vient d'as-Sa'di |
| Sahih al-Bukhari 1975 | [sunnah.com/bukhari:1975](https://sunnah.com/bukhari:1975) : Kitab as-Sawm, livre 30 hadith 82, 'Abdallah ibn 'Amr. « صُمْ وَأَفْطِرْ، وَقُمْ وَنَمْ » ; « فَإِنَّ لِجَسَدِكَ عَلَيْكَ حَقًّا » ; « وَإِنَّ لِعَيْنِكَ عَلَيْكَ حَقًّا » | Exact (la traduction anglaise du site omet les yeux ; l'arabe les donne) |

## Références de la leçon et histoire à corriger

1. **« Ton corps est un cadeau, et un dépôt confié par Allah. »** et la valeur « Amana » : aucune source de la leçon ne dit que le corps est une amana. Le sens est connu des savants, mais il faut une référence (par exemple al-Isra 17:36, ou un hadith à juger) : au comité. Fait 10 `a_verifier`.
2. **« Il t'a donné deux yeux pour voir le ciel. Une langue et deux lèvres pour parler. »** : « pour voir le ciel » n'est pas dans 90:8 (ajout). Proposition : « Il t'a donné deux yeux pour voir. » « Pour parler » : évident, au comité.
3. **« la plus belle forme »** : Hamidullah dit « la forme la plus parfaite » ; paraphrase permise, mais `#r1` réécrite suit Hamidullah.
4. **« on dort, on mange bien, on se lave »** : seul « dormir » est dans al-Bukhari 1975 ; « manger » et « se laver » sont des exemples (cadre).
5. **Conseil aux parents (parties intimes)** : conseil de protection utile, hors des sources religieuses ; il reste aux parents, jamais dans une question. Au comité, pour la formulation.
6. **Al-Bukhari 1975** : ajouter « livre 30 hadith 82 (sunnah.com) ».

## Choix faits pour les faits

- 5 faits de Coran et de tafsir : la forme la plus parfaite (95:4), deux yeux, une langue, deux lèvres (90:8-9, un seul fait), l'ouïe, les yeux, les cœurs (16:78), « afin que vous soyez reconnaissants », remercier en faisant le bien (as-Sa'di).
- 3 faits du hadith 1975 : le corps a un droit, les yeux ont un droit, « prie la nuit et dors ».
- 6 faits de la leçon : le corps est un cadeau, un dépôt (à vérifier), dormir à l'heure, prendre soin (dormir, manger, se laver), la langue pour de bonnes paroles, les mains pour aider.
- **Peu de questions, honnêtement** : 16:78 (faits 03, 04) est déjà questionné au niveau 1 (`croire-allah-createur`, b05, b06) ; le droit des yeux (fait 07) se répète avec `#r2`. Ces faits servent d'appui, sans question nouvelle.

## Questions (7)

| Type | Diff. 1 | Diff. 2 | Diff. 3 | Total |
| --- | --- | --- | --- | --- |
| vrai-faux | b01, b02, b05 |  | b03, b04 | 5 (71 %) |
| situation |  | b06, b07 |  | 2 |
| **Total** | **3** | **2** | **2** | **7** |

- Les 5 vrai/faux sont « vrai ». Aucun « combien de lèvres ? » : un nombre faux sur ce qu'Allah a créé.
- Les deux situations (b06, b07) : la langue et les mains pour faire le bien ; mauvais choix = gestes d'enfant, sans rien d'intime.
- Rattachées : `#q` → faits 04, 03 (`pourquoi`) ; `#r1` → fait 01 (`complete`) ; `#r2` → fait 06 (`vrai-faux`).

## Questions existantes à réécrire (propositions)

**`#q`** (« Pourquoi Allah nous a-t-Il donné l'ouïe, la vue et le cœur ? ») : ses mauvaises réponses prêtent à Allah de faux buts (« Pour qu'on gagne à tous les jeux », « Pour qu'on ait moins de travail ») ; et le même savoir est déjà au niveau 1 (`croire-allah-createur`). Proposition, sur la valeur de la leçon (prendre soin) et la mission (« couche-toi à l'heure ») :

```json
{
  "prompt": "C'est l'heure de dormir, mais tu veux encore jouer. Que fais-tu ?",
  "choices": [
    {
      "text": "Je continue à jouer en cachette",
      "correct": false,
      "feedback": "Ton corps a besoin de dormir. Qu'a dit le Prophète ﷺ sur ton corps ?"
    },
    {
      "text": "Je vais dormir : mon corps a un droit sur moi",
      "correct": true,
      "feedback": "Oui ! Le Prophète ﷺ a dit : ton corps a un droit sur toi."
    },
    {
      "text": "Je demande encore une heure, puis une autre",
      "correct": false,
      "feedback": "Ton corps attend son sommeil. Comment en prendre soin ?"
    }
  ]
}
```

Fait 11 (et 06), type `situation`. Aucune question b n'a cette clé.

**`#r1`** (« Complète : l'être humain a été créé dans la plus belle… », « maison », « couleur ») : compléter le sens d'un verset avec un mot faux. Proposition, vraie, au plus près de Hamidullah :

```json
{
  "type": "vrai_faux",
  "difficulte": 2,
  "prompt": "Allah a créé l'homme dans la forme la plus parfaite, dit le Coran.",
  "vrai": true,
  "feedback": "C'est vrai. Ton corps est un cadeau d'Allah : prends-en soin."
}
```

Fait 01, type `vrai-faux`. Aucune question b n'a cette clé : **rien à retirer**.

**`#r2`** (« ton corps a un droit sur toi ») : gardée. Le retour « …de ne pas jeûner tous les jours » reste fidèle (« صُمْ وَأَفْطِرْ ») ; aucune question de fiqh.

## Ce que j'ai refusé d'écrire

| Question écartée | Raison |
| --- | --- |
| « Combien d'yeux / de lèvres ? » (combien) | Nombre faux sur ce qu'Allah a créé. |
| « Pourquoi Allah nous a-t-Il donné… ? » (choix) | Faux buts prêtés à Allah ; déjà au niveau 1. |
| « Quels cadeaux Allah cite-t-Il ensemble ? » | Répète `croire-allah-createur#b05`. |
| Vrai/faux « tes yeux ont un droit sur toi » | Répète `#r2` (même modèle, même réponse). |
| « Que veut dire amana ? » | Fait 10 à vérifier ; mot déjà questionné ailleurs. |
| Tout ce qui touche au corps intime, à la santé, aux maladies, à la nourriture « bonne / mauvaise » | Rien d'intime, rien de médical. |
| Situation « mains sales » | Leçon `pratique-proprete`. |

## Questions dont je doute

1. **b02** : reprend la phrase à retenir ; facile (difficulté 1).
2. **b05** : « on mange bien » reste général, sans aliment cité.
3. **b06** : mauvais choix « Tu es nul ! » (parole blessante d'enfant, tentation réelle) ; retour doux.

## Vérification par script

Même script que `croire-rahman-rahim/notes.md` (hors dépôt) : tout passe. Deux premiers jets se répétaient (« Ton corps est un cadeau d'Allah » / `bon-caractere-patience#b15`, 0,50 ; « C'est Allah qui te l'a donné » / `croire-allah-createur#b02`, 0,48) : reformulés. Répétitions : **aucune**, réécritures comprises. Les plus proches : b07 / `bon-caractere-partager#b03` (0,39), b02 / `bon-caractere-patience#b15` (0,39). `verser_lot.py` passe (essai hors du dépôt).

## Points pour le comité

- [ ] Fait 10 (`a_verifier`) : source de « ton corps est un dépôt (amana) confié par Allah ».
- [ ] Histoire : « pour voir le ciel » (ajout à 90:8).
- [ ] Conseil aux parents sur les parties intimes : formulation (hors sources, jamais questionné).
- [ ] Réécritures de `#q` (situation du sommeil) et `#r1` (vrai/faux).
- [ ] Traductions de sens d'as-Sa'di et du hadith écrites par l'agent.
