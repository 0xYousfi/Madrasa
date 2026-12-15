# Banque, étape 5 : lot « La patience face aux moqueries » (`sira-moqueries`)

*Rôles Sources, Scénario et Pédagogue, 15 décembre 2026. Niveau 4 (arbre en fleurs). Fichiers : `faits.json` (16 faits : 15 `verifie`, 1 `a_verifier`), `questions.json` (8 questions de révision, b01 à b08 ; `#q`, `#r1`, `#r2` rattachées).*

## Pas de violence

Seules les moqueries **en paroles** sont dans la leçon et dans les faits (poète, magicien, Moudhammam). Les violences de Qouraych (Bilal, Soumayya, le placenta de chamelle…) ne sont ni racontées ni questionnées. La suite de 52:30 (« Attendons pour lui le coup de la mort ») et 15:96 (la menace) ne sont jamais cités. La malédiction (« يَلْعَنُونَ ») de 3533 n'est pas dite. Les termites du boycott (retirés le 14 décembre) n'apparaissent nulle part.

## Ce qui a été vérifié

| Référence | Vérification | Résultat |
| --- | --- | --- |
| Sahih al-Bukhari 3533 (Abu Hurayra) | [sunnah.com/bukhari:3533](https://sunnah.com/bukhari:3533) : Kitab al-Manaqib, livre 61 hadith 42 (chapitre des noms du Prophète ﷺ). « أَلاَ تَعْجَبُونَ كَيْفَ يَصْرِفُ اللَّهُ عَنِّي شَتْمَ قُرَيْشٍ وَلَعْنَهُمْ، يَشْتِمُونَ مُذَمَّمًا وَيَلْعَنُونَ مُذَمَّمًا وَأَنَا مُحَمَّدٌ » | Exact |
| 15:95, 15:97-98, 52:30, 38:4, 73:10 | Hamidullah copié par script | 15:95 : « Nous t’avons effectivement défendu vis-à-vis des railleurs. » ; 15:98 : « Glorifie donc Ton Seigneur par Sa louange et sois de ceux qui se prosternent ! » ; 52:30 : « Ou bien ils disent : "C’est un poète! … » ; 38:4 : « … "C’est un magicien et un grand menteur. » ; 73:10 : « Et endure ce qu’ils disent; et écarte-toi d’eux d’une façon convenable. » |
| Sahih al-Bukhari 4838 ('Abdallah ibn 'Amr) | [sunnah.com/bukhari:4838](https://sunnah.com/bukhari:4838) : Kitab at-Tafsir, livre 65 hadith 359. « وَلاَ يَدْفَعُ السَّيِّئَةَ بِالسَّيِّئَةِ وَلَكِنْ يَعْفُو وَيَصْفَحُ » | **Proposition** (nouvelle source) pour « il n'a pas répondu aux moqueries par des moqueries » |

## Références de la leçon à corriger

1. **Traduction officielle** (décision du 10 décembre, point 5) : les notes de 15:95 (« Nous te suffisons contre les railleurs »), 15:97-98 et 73:10 (« d'une belle manière ») ne sont pas les mots de Hamidullah. Les remplacer par le texte de `traduction_fr.json` (ci-dessus), ou les présenter comme sens selon as-Sa'di, sans guillemets.
2. Note de 3533 : la parole du Prophète ﷺ entre guillemets (« Ne vous étonnez-vous pas… ») est une traduction de l'agent ; préciser « Kitab al-Manaqib, livre 61 hadith 42 ».
3. Histoire : « **Il n'a pas répondu aux moqueries par des moqueries.** » est déduit de 73:10 (fiche de vérification : « à valider »). Proposition : ajouter **al-Bukhari 4838** (description du Prophète ﷺ : « il ne repousse pas le mal par le mal, mais il excuse et pardonne »). Fait 12 `a_verifier` d'ici là, sans question.
4. Histoire : « Ils refusaient même de dire son beau nom » : 3533 dit qu'ils l'insultaient sous le nom de Moudhammam ; « refusaient de dire » est une lecture du hadith, à confirmer par le comité.

## Questions existantes à réécrire

- **`#r1`** (« Que veut dire le nom Muhammad ? ») : la mauvaise réponse « **Celui qu'on critique** » propose comme sens du nom du Prophète ﷺ l'insulte de Qouraych. Même expliquée par le retour, c'est indigne (règle : rien d'indigne, même en mauvaise réponse). Réécriture d'un choix :

```json
{
  "text": "Celui qui voyage",
  "correct": false,
  "feedback": "Pas celui qui voyage. C'est un nom de louange : que veut-il dire ?"
}
```
  Fait 05, type `sens` inchangé. Le sens de Moudhammam reste questionné à part (b02), sans le mêler au nom du Prophète ﷺ.
- **`#q`**, retour du choix « Je me moque d'eux à mon tour » : « Le Prophète ﷺ ne répondait pas aux moqueries par des moqueries » repose sur le fait 12 (`a_verifier`). Si al-Bukhari 4838 n'est pas ajouté, retour proposé :

```json
{
  "text": "Je me moque d'eux à mon tour",
  "correct": false,
  "feedback": "Allah a demandé au Prophète ﷺ de s'écarter d'eux, d'une belle façon. Et toi ?"
}
```
  Faits 13, 15 (`situation`) inchangés.
- `#r2` → faits 10, 09 (`vrai-faux`, « vrai ») : conforme.

## Questions (8)

| Type | Diff. 1 | Diff. 2 | Diff. 3 | Total |
| --- | --- | --- | --- | --- |
| vrai-faux | b03 | b01 | b04, b05 | 4 (50 %) |
| situation | b06 | b07 | | 2 |
| sens | | b02 | | 1 |
| complete | b08 | | | 1 |
| **Total** | **3** | **3** | **2** | **8** |

- Les 4 vrai/faux sont « vrai ». b05 cite 15:95 mot pour mot. b01 dit ce que les moqueurs disaient ; le retour précise que c'était faux.
- ﷺ après chaque « Muhammad » qui désigne le Prophète ﷺ, même dans sa propre parole (b03).

## Ce que j'ai refusé d'écrire

| Question écartée | Raison |
| --- | --- |
| « Allah a dit au Prophète ﷺ de Le glorifier et de prier » (vrai/faux, fait 10) | Même clé que `#r2`, et énoncé proche. |
| « Allah parle au Prophète ﷺ : « Et endure ce qu’ils disent; … » » (vrai/faux) | Répète `bon-caractere-patience#b07` (énoncé 0,58, « vrai ») : ce verset est déjà questionné dans la leçon sur la patience. |
| « Que disaient-ils pour se moquer ? » (quoi) | Il faudrait inventer d'autres insultes en mauvaises réponses. |
| « Qui protégeait le Prophète ﷺ des insultes ? » (qui) | « Abou Talib » ou « Abou Bakr » seraient à moitié vrais. |
| « Il n'a pas répondu par des moqueries » (vrai/faux) | Fait 12 `a_verifier`. |
| 15:97 (« ta poitrine se serre »), 52:30 (fin), 15:96 | Émotion non racontée ; menace ; peur. |

## Questions dont je doute

1. **b02** (le sens de Moudhammam) : on fait dire le sens d'une insulte ; mais c'est le cœur du hadith, et la bonne réponse renvoie au vrai nom. À trancher par le comité.
2. **b01** : un vrai/faux « vrai » sur des moqueries peut surprendre ; le retour dit « c'était faux ».
3. **b06** : la bonne réponse suit la mission et le conseil aux parents (« si les moqueries se répètent, parlez-en »).

## Vérification par script

`/tmp/n4lots/verifier.py` : tout passe. Comparé avec toute la banque, dont les lots du niveau 4 écrits en même temps (`bon-caractere-patience`, `bon-caractere-pardonner`, `bon-caractere-colere`…) : aucune répétition. `verser_lot.py` passe (essai hors du dépôt).

## Points pour le comité

- [ ] `#r1` : retirer « Celui qu'on critique » des choix du nom Muhammad ﷺ.
- [ ] `#q` : retour qui s'appuie sur une déduction ; ajouter al-Bukhari 4838 à la leçon, ou changer le retour.
- [ ] Notes de 15:95, 15:97-98 et 73:10 : mettre la traduction Hamidullah.
- [ ] « Ils refusaient de dire son nom » (lecture de 3533).
- [ ] b02 : questionner le sens de l'insulte Moudhammam ?
- [ ] Traductions de sens (3533, 4838) écrites par l'agent.
