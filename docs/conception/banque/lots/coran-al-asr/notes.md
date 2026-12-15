# Banque, étape 5 : lot « Al-'Asr » (`coran-al-asr`)

*Rôles Sources, Scénario et Pédagogue, 15 décembre 2026. Niveau 3 (jeune arbre). Fichiers : `faits.json` (15 faits, tous `verifie`), `questions.json` (10 questions de révision, b01 à b10 ; `#q`, `#r1`, `#r2` rattachées).*

## Ce qui a été vérifié

| Référence | Vérification | Résultat |
| --- | --- | --- |
| Al-'Asr (103), versets 1-3 | Arabe (`assets/quran/103.json`) et Hamidullah (`cites/traduction_fr.json`) copiés par script | 1 : « Par le Temps ! » ; 2 : « L’homme est certes, en perdition, » ; 3 : « sauf ceux qui croient et accomplissent les bonnes œuvres, s’enjoignent mutuellement la vérité et s’enjoignent mutuellement l’endurance. » |
| As-Sa'di sur 103:1 | [quran.com](https://quran.com/en/103:1/tafsirs/ar-tafseer-al-saddi) : « أقسم تعالى بالعصر، الذي هو الليل والنهار، محل أفعال العباد وأعمالهم » | Appuie « Allah jure par le temps » et « al-'Asr : le temps » |
| As-Sa'di sur 103:2 | [quran.com](https://quran.com/en/103:2/tafsirs/ar-tafseer-al-saddi) : « أن كل إنسان خاسر … قد يكون خسارًا مطلقًا … واستحق الجحيم » | La perte totale (la Géhenne) n'est **jamais** questionnée ; la leçon dit « perdant » |
| As-Sa'di sur 103:3 | [quran.com](https://quran.com/en/103:3/tafsirs/ar-tafseer-al-saddi) : « إلا من اتصف بأربع صفات » ; « التواصي بالحق … أي: يوصي بعضهم بعضًا بذلك » ; « والتواصي بالصبر » | Appuie « quatre choses » et « se conseiller » pour « s'enjoindre » |

## Références de la leçon à corriger

Aucune correction de numéro. Deux remarques :
1. Hamidullah dit « l'endurance », la leçon « la patience » (as-Sa'di : الصبر) : paraphrase sans guillemets, conforme.
2. Phrase de l'histoire « une minute passée ne revient jamais » : du narrateur (cadre), jamais présentée comme le sens du verset ; b07 la questionne comme morale de la leçon.

## Questions existantes à réécrire

Aucune. `#q` → faits 05, 06, 07 (`qui`) ; `#r1` → faits 02, 03 (`sens`) ; `#r2` → fait 07 (`vrai-faux`) : conformes. `#q` n'a pas d'énoncé autonome (« Qui ne perd pas son temps ? »), ce qui suffit en leçon.

## Choix faits pour les faits

- 15 faits : trois versets ; al-'Asr = le temps ; le serment ; l'homme en perdition (fait 04, **sensible**, aucune question) ; les quatre qualités (05 : croire et faire le bien ; 06 : la vérité ; 07 : la patience) ; « quatre choses » et « s'enjoindre = se conseiller » (as-Sa'di) ; six faits de conduite (le temps précieux, l'après-tablette, la bonne action avant le coucher, le bilan du soir, conseiller la vérité, conseiller la patience).
- Les conduites « conseiller la vérité / la patience » font vivre le verset 3 ; aucune ne dit de gronder ou de dénoncer.
- **Non retenus** : le partage d'as-Sa'di (« les deux premières qualités perfectionnent soi-même, les deux dernières les autres ») : juste, mais absent de la leçon ; la parole d'ash-Shafi'i (déjà retirée de la leçon).

## Questions (10)

| Type | Diff. 1 | Diff. 2 | Diff. 3 | Total |
| --- | --- | --- | --- | --- |
| vrai-faux | b02, b09 | b03 | b07 | 4 (40 %) |
| situation | b04, b06 | b05 | b08 | 4 (40 %) |
| combien | | b01 | | 1 |
| sens | | | b10 | 1 |
| **Total** | **4** | **3** | **3** | **10** |

- Vrai/faux : 3 « vrai » ; 1 « faux » (b07, une minute qu'on « récupère » : rien sur Allah ni le Coran).
- b01 demande « dans la leçon » combien de choses : comme la réécriture acceptée de `bon-caractere-respecter-parents#r1`, les mauvaises réponses (un, deux, trois…) ne prêtent rien au Coran.

## Ce que j'ai refusé d'écrire

| Question écartée | Raison |
| --- | --- |
| « Par quoi Allah jure-t-Il au début d'al-'Asr ? » (choix) | Mauvaises réponses = serments faux prêtés à Allah dans cette sourate ; et même réponse que `#r1` (« le temps »). Remplacée par le vrai/faux b02. |
| « Que se conseillent ceux qui ne sont pas perdants ? » (choix) | Mauvaises réponses = contenu faux prêté au Coran. |
| « Laquelle n'est pas une des quatre choses ? » (intrus) | Seulement 4 éléments : impossible d'avoir 5 mauvaises réponses. |
| Vrai/faux « croire et faire le bien fait partie des quatre choses » | Répétition de b03 (même forme, même réponse) ; le fait 05 reste pour `#q`. |
| « Combien de versets a al-'Asr ? » | Même réponse (« trois ») et même énoncé que `coran-al-kawthar#b01`. |
| Mauvaise réponse « l'après-midi » au sens d'al-'Asr | À moitié vraie (sens du mot, nom de la prière). |
| Tout sur la perdition | Peur (as-Sa'di évoque la Géhenne). |

## Questions dont je doute

1. **b10** (« que veut dire s'enjoindre ? ») : mot difficile ; il est dans la traduction Hamidullah, que l'enfant entend à l'écran. Difficulté 3.
2. **b05** : « Ouvre le four toi-même » : le retour signale la chaleur sans faire peur.
3. **b06** : la bonne réponse donne un exemple (« comme aider à mettre la table ») : c'est la seule qui remplit le temps de bien.

## Vérification par script

`/tmp/l3work/verifier.py` : tout passe ; aucune répétition avec la banque, les autres lots (niveaux 1 à 3), le pilote, les révisions des leçons ni les réécritures proposées. `verser_lot.py` passe (essai hors du dépôt).

## Points pour le comité

- [ ] « L'homme est perdant » pour « en perdition » (déjà ouvert dans la fiche de vérification).
- [ ] « Une minute passée ne revient jamais » questionnée comme morale de la leçon (b07).
- [ ] Traductions de sens d'as-Sa'di écrites par l'agent ; exception aux 25 %.
