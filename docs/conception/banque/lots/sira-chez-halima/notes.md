# Banque, étape 5 : lot « Chez Halima » (`sira-chez-halima`)

*Agents Sources, Scénario et Pédagogue, 14 décembre 2026. Niveau 1 (graine). Fichiers : `faits.json` (8 faits : 6 `verifie`, 2 `a_verifier`), `questions.json` (4 questions de révision, b01 à b04 ; `#q`, `#r1`, `#r2` rattachées).*

## La règle du 14 décembre appliquée

Dans l'histoire, tout ce qui suit « On raconte qu'une année de sécheresse… » vient du récit de Halima (Ibn Ishaq, chaîne faible selon al-'Umari) : la sécheresse, les femmes des Banu Sa'd qui arrivent, les cadeaux espérés du père, aucune nourrice ne prend l'orphelin, Halima sans autre bébé, ses paroles à son mari, la chamelle, l'ânesse. **Aucun de ces détails ne devient un fait questionnable** ; chaque `ne_dit_pas` le rappelle. Restent questionnables : la coutume des nourrices (phrase avant « On raconte que »), Halima nourrice (Ar-Rahiq ; Muslim 162c sans le nom), l'orphelin (93:6), le sens de « baraka ».

## Ce qui a été vérifié

| Référence | Vérification | Résultat |
| --- | --- | --- |
| Hadith d'Anas (la nourrice) | [sunnah.com/muslim:162c](https://sunnah.com/muslim:162c) : livre 1 hadith 318. « يَلْعَبُ مَعَ الْغِلْمَانِ », « يَسْعَوْنَ إِلَى أُمِّهِ - يَعْنِي ظِئْرَهُ » | Exact. **Numéro : 162c**. Le hadith raconte l'ouverture de la poitrine : jamais questionnée |
| Coutume des nourrices, Halima | *Ar-Rahiq*, « في بني سعد » ([usul.ai](https://usul.ai/t/the-sealed-nectar-with-additions)) : « وَكَانَتِ الْعَادَةُ … أَنْ يَلْتَمِسُوا الْمَرَاضِعَ لِأَوْلَادِهِمْ » ; « وَهِيَ حَلِيمَةُ بِنْتُ أَبِي ذُؤَيْبٍ » | Confirmé |
| Banu Sa'd | Ahmad 17648 ('Utba ibn 'Abd) : « كَانَتْ حَاضِنَتِي مِنْ بَنِي سَعْدِ بْنِ بَكْرٍ ». Seul avis trouvé : Ibn Hajar, *al-Isaba* 3/161, « الحديث معروف لعتبة » ([dorar](https://dorar.net/h/AMb2r1aq)), qui n'est pas un jugement de la chaîne | **`a_verifier`** (fait 03) |
| Orphelin | Hamidullah 93:6 : « Ne t’a-t-Il pas trouvé orphelin ? Alors Il t’a accueilli ! » ; as-Sa'di : « بل قد مات أبوه وأمه » ([quran.com](https://quran.com/en/93:6/tafsirs/ar-tafseer-al-saddi)) | Exact |

## Références de la leçon à corriger

1. « Sahih Muslim, livre de la foi, hadith d'Anas … Numéro à vérifier » → **Sahih Muslim 162c** (sunnah.com).
2. **Retour de `#r1`** (« Chez des voyageurs du Yémen ») : « Une femme des Banu Sa'd l'a pris : qui ? ». Les Banu Sa'd ne sont nommés que dans la phrase « On raconte que… » et le fait est `a_verifier`. Proposition : « Ce n'est pas ça. Une nourrice du désert l'a pris : qui ? ».
3. Ar-Rahiq peut être ajouté comme appui de « Autrefois, à La Mecque, on confiait les bébés à des nourrices du désert » (déjà cité pour la coutume).

## Choix faits pour les faits

- 6 faits vérifiés : la coutume des nourrices du désert, Halima nourrice, Halima a pris l'orphelin (fait de `#q`, sans les circonstances), orphelin dont le père est mort (**sensible** : décès, une seule question, `#r2`), Allah l'a trouvé orphelin et l'a accueilli (appui de `#r2`), « baraka ».
- **Fait 03 `a_verifier`** : la tribu des Banu Sa'd.
- **Fait 08 `a_verifier`** : la conduite « inviter l'enfant resté seul » (situation et mission). Dans la leçon, elle ne s'appuie que sur le choix de Halima, raconté sous « On raconte que… ». Aucune situation écrite tant qu'un appui authentique n'est pas choisi (piste : ad-Duha 93:9-10, déjà dans `assets/quran/93.json`, mais pas citée par la leçon).

## Questions (4)

| Type | Diff. 1 | Diff. 2 | Diff. 3 | Total |
| --- | --- | --- | --- | --- |
| vrai-faux | b02, b03 | | | 2 |
| qui | | b01 | | 1 |
| sens | | | b04 | 1 |
| **Total** | **2** | **1** | **1** | **4** |

- Rattachées : `#q` → fait 04 (`quoi`) ; `#r1` → 02, **type corrigé `quoi` → `qui`** (« chez qui ») ; `#r2` → 05, 06 (`vrai-faux`).
- **4 questions seulement** : c'est honnête. Presque tout le récit est sous « On raconte que… », et la conduite n'a pas encore d'appui authentique. Avec `#q`, `#r1`, `#r2`, le thème a 7 questions. Il en aurait 5 ou 6 de plus si le comité valide les faits 03 et 08.

## Ce que j'ai refusé d'écrire

| Question écartée | Raison |
| --- | --- |
| Toute question sur la sécheresse, la chamelle, l'ânesse, les cadeaux, le refus des autres nourrices | Règle du 14 décembre : détail faible, jamais questionné. |
| « Pourquoi Halima a-t-elle pris l'orphelin ? » | Le motif vient du récit faible ; et ce serait lui prêter une intention. |
| « Qui était la nourrice du Prophète ﷺ ? » | Répétition de `#r1` (même bonne réponse : Halima). Mauvaises réponses à risque : Thuwayba l'a aussi allaité, Umm Ayman l'a élevé. |
| « De quelle tribu était Halima ? » | Fait 03 `a_verifier`. |
| Vrai-faux « Allah a trouvé le Prophète ﷺ orphelin… » | Répétition de `sira-01-orphelin#r2`. |
| Situations « un enfant reste seul… » | Fait 08 `a_verifier`. |
| Toute question sur le père mort | Décès : déjà dit une fois par `#r2`. |

## Questions dont je doute

1. **b01 et b02** : même fait (la coutume) sous deux formes ; voulu.
2. **b03** : son énoncé ressemble à `#r1`, mais la bonne réponse diffère (« vrai » / « Chez Halima, sa nourrice »).
3. **b04** (baraka) : mot nouveau ; aucun exemple tiré de la chamelle ni de l'ânesse.

## Vérification par script

Tout passe (JSON, longueurs, clés, 5-6 mauvaises réponses, faits `verifie`, ﷺ). `verser_lot.py` passe (essai hors du dépôt).

## Points pour le comité

- [ ] Fait 03 : jugement d'Ahmad 17648 (Banu Sa'd).
- [ ] Fait 08 : appui authentique pour « inviter l'enfant resté seul » (sinon, pas de situation dans ce thème).
- [ ] Retour de `#r1` qui nomme les Banu Sa'd.
- [ ] Le nom de Halima vient de la Sira (Ar-Rahiq, Ibn Hicham), pas du hadith de Muslim 162c : le comité confirme qu'on le questionne (`#r1`, b03).
