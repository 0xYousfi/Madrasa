# Banque, étape 5 : lot « Allah est Unique » (`croire-allah-unique`)

*Agents Sources, Scénario et Pédagogue, 14 décembre 2026. Niveau 1 (graine). Méthode : `docs/conception/banque/methode-lot.md`.*

**Faits :** 14 (13 `verifie`, 1 `a_verifier` : fait 13). **Questions :** 12 nouvelles (réserve révision, b01 à b12) ; `#q`, `#r1`, `#r2` rattachées sans changement de texte.

## Vérifications (rôle Sources)

| Référence | Vérification | Résultat |
| --- | --- | --- |
| al-An'am 6:74-79 | Arabe et Hamidullah relus dans `assets/quran/cites` | Étoile (76), « Je n'aime pas les choses qui disparaissent » (76, mot pour mot), lune (77), soleil (78), « Je tourne mon visage exclusivement vers Celui qui a créé… les cieux et la Terre » (79) : exact |
| al-Baqara 2:255 | Idem | « le Vivant, Celui qui subsiste par Lui-même », « Ni somnolence ni sommeil ne Le saisissent » : exact |
| al-Ikhlas 112:1-4 | Idem | « Il est Allah, Unique », « Et nul n'est égal à Lui » : exact |
| ash-Shura 42:11 | Idem | « Il n'y a rien qui Lui ressemble » : exact |
| as-Sa'di sur 6:76 | [quran.ksu.edu.sa, Saadi 6:76](https://quran.ksu.edu.sa/tafseer/saadi/sura6-aya76.html) (lu par l'outil de lecture) | « هذا ربي » dit « على وجه التنزل مع الخصم » (en se mettant au niveau de l'adversaire) : confirme le choix de la leçon de ne pas raconter ces phrases. Le mot « munazara » n'y est pas ; 6:83 (« l'argument… contre son peuple ») est cité par la fiche de vérification, pas par le JSON |
| as-Sa'di sur 112:2 | [quran.ksu.edu.sa, Saadi 112:2](https://quran.ksu.edu.sa/tafseer/saadi/sura112-aya2.html) | as-Samad = « المقصود في جميع الحوائج » (celui vers qui l'on se tourne pour tous les besoins) ; toutes les créatures ont besoin de Lui. **Ne dit pas mot pour mot « Il n'a besoin de personne »** → fait 13 `a_verifier` |

## Références de la leçon à corriger (`sources` du JSON)

1. **Ajouter al-An'am 6:83** si on garde « Ibrahim voulait leur montrer la vérité » (la fiche de vérification s'y appuie ; le JSON ne le cite pas). Cette intention n'est pas devenue un fait.
2. **al-Ikhlas** : la note dit « Il n'a besoin de personne (as-Samad) ». Hamidullah : « Le Seul à être imploré pour ce que nous désirons » ; as-Sa'di : celui vers qui l'on se tourne pour tous les besoins. La phrase de l'histoire est vraie (c'est le sens d'al-Ghani) mais n'est pas la traduction d'as-Samad : au comité de choisir (garder avec une autre source, ou dire « Tout le monde a besoin d'Allah »).
3. La fiche de vérification cite encore « je n'aime pas ceux qui disparaissent » : la leçon dit maintenant le texte Hamidullah (« les choses qui disparaissent »). Fiche à mettre à jour.

## Questions existantes rattachées

- `#q` (quoi) → faits 07, 03, 05, 06.
- `#r1` (quoi) → fait 02.
- `#r2` (vrai-faux) → fait 08.

## Répartition (rôle Pédagogue)

| Type | Diff. 1 | Diff. 2 | Diff. 3 | Total |
| --- | --- | --- | --- | --- |
| vrai-faux | b01, b02, b03 | b04, b10 | b07, b11, b12 | 8 (66 %) |
| quoi | b05 | b06 | | 2 |
| qui | | | b08 | 1 |
| sens | | b09 | | 1 |
| **Total** | 4 | 4 | 4 | 12 |

Vrai-faux : 5 « vrai » (4 sur Allah, mot pour mot du Coran ; 1 sur le peuple d'Ibrahim), 3 « faux » (seulement des détails neutres du récit : l'étoile restée, « en plein jour », le soleil qui n'aurait pas disparu). **Aucune phrase fausse sur Allah.** Le plafond de 25 % est dépassé pour la même raison que dans `croire-allah-createur`.

## Ce que j'ai refusé d'écrire

| Question écartée | Raison |
| --- | --- |
| « Qui ne disparaît jamais ? » (Allah / le soleil / la lune…) | Les mauvaises réponses donneraient à une créature un attribut d'Allah. |
| « Vers qui Ibrahim s'est-il tourné ? » (choix) | Mauvaises réponses « vers le soleil, la lune » : adoration fausse prêtée à un prophète. |
| « Qu'a dit Ibrahim quand l'étoile a disparu ? » (parole, choix) | Mauvaises réponses = paroles inventées prêtées à un prophète. Remplacée par « Qui a dit… ? » (b08), avec des mauvaises réponses qui ne sont pas des prophètes. |
| « Qu'adorait le peuple d'Ibrahim ? » (choix) | Les mauvaises réponses toucheraient à l'adoration (« Allah seul » serait faux et troublant). |
| Toute phrase « Voilà mon Seigneur » | Choix de la leçon (déjà au comité) ; as-Sa'di l'explique comme une manière de parler à l'adversaire. |
| « Allah a des enfants », « quelque chose ressemble à Allah » (vrai-faux « faux ») | Phrases fausses sur Allah : interdites, même pour les dire fausses. |
| Questions sur la sourate al-Ikhlas elle-même | Leçon `coran-al-ikhlas`. |
| Fait 13 (« Il n'a besoin de personne ») | `a_verifier` : aucune question. |
| Ordre étoile → lune → soleil en « ordre » | Type « ordre » en cartes texte : niveau 6. Remplacé par b05 (après l'étoile) et b06 (en dernier). |

## Doutes

1. **b04** « Allah n'a jamais sommeil » : précision tirée du texte complet de 2:255 (déjà cité pour « Il ne disparaît jamais »). Le comité dit-il de la garder au niveau 1 ?
2. **b08** : mauvaises réponses « Papa, sur le balcon » (personnage de la situation), « Maman, à la fenêtre », « Papi, le conteur », « Un enfant de ta classe », « Le peuple d'Ibrahim ». Elles prêtent la phrase à des personnes qui ne sont pas des prophètes ; « le peuple d'Ibrahim » reçoit une phrase de tawhid qu'il n'a pas dite : sans gravité, mais à regarder.
3. **b10** « Le peuple d'Ibrahim adorait plusieurs dieux » : mot de la leçon ; le verset dit « des idoles comme divinités ».
4. **b03 / b04** : énoncés courts et proches dans la forme (« Allah ne disparaît jamais » / « Allah n'a jamais sommeil »), faits différents ; la base pourra les signaler comme quasi-doublons.
5. **b09** (« tawhid ») : la leçon `coran-al-ikhlas` a aussi la valeur « Tawhid », avec un autre sens (« aimer la sourate qui décrit Allah »). Risque de répétition si son lot pose la même question.

## Points pour le comité

- [ ] Fait 13 : « Il n'a besoin de personne » pour as-Samad (voir ci-dessus).
- [ ] Fait 10 / b04 : garder la précision « ni somnolence ni sommeil » au niveau 1 ?
- [ ] Fait 09 : « Il ne disparaît jamais » appuyé sur 2:255 (déjà ouvert).
- [ ] Raccourci du récit sans « Voilà mon Seigneur » (déjà ouvert) : toutes les questions de ce lot le respectent.
- [ ] Exception au plafond de 25 % pour les vrai-faux « vrai » sur Allah.
- [ ] Deux sens de la valeur « Tawhid » sur le chemin (cette leçon et `coran-al-ikhlas`).

## Vérification par script

JSON valide ; phrases de 15 mots au plus ; ids dans l'ordre ; clés (fait principal, type) uniques avec `#q`, `#r1`, `#r2` ; 5 mauvaises réponses par question à choix ; aucun fait `a_verifier` cité ; citations Hamidullah présentes mot pour mot dans `traduction_fr.json` ; comparaison des énoncés avec tous les lots et les questions existantes ; versement testé hors dépôt : 14 faits, 12 questions, 3 rattachées.
