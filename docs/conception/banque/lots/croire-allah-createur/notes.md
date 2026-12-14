# Banque, étape 5 : lot « Allah, mon Créateur » (`croire-allah-createur`)

*Agents Sources, Scénario et Pédagogue, 14 décembre 2026. Niveau 1 (graine). Méthode : `docs/conception/banque/methode-lot.md`.*

**Faits :** 11 (11 `verifie`, 0 `a_verifier`). **Questions :** 9 nouvelles (réserve révision, b01 à b09) ; `#q`, `#r1`, `#r2` rattachées sans changement de texte.

## Vérifications (rôle Sources)

| Référence | Vérification | Résultat |
| --- | --- | --- |
| az-Zumar 39:62 | Arabe (`versets.json`) et Hamidullah (`traduction_fr.json`) relus | « Allah est le Créateur de toute chose » : exact |
| an-Nahl 16:78 | Idem | « dénués de tout savoir », « l'ouïe, les yeux et les cœurs (l'intelligence), afin que vous soyez reconnaissants » : exact |
| al-Insan 76:1 | Idem | Le verset est une **question** (« S'est-il écoulé pour l'homme un laps de temps… ? »), au sens affirmatif |
| al-'Alaq 96:1-2 | Idem | « qui a créé l'homme » : exact (« d'une adhérence » non questionné) |
| al-Fatiha 1:2 | Idem | « Louange à Allah, Seigneur de l'Univers. » : appui du fait 07 (Al-hamdu lillah) |

Aucun hadith dans la leçon : rien à vérifier sur sunnah.com. Toutes les citations Hamidullah des `passage` sont contrôlées par le script (sous-chaînes exactes du fichier).

## Références de la leçon à corriger (`sources` du JSON)

1. **76:1** : la note dit « L'homme a connu un temps où il n'était même pas une chose dont on parle… Traduction : Hamidullah ». Ce n'est **pas** la traduction Hamidullah, c'est une paraphrase. Décision du 10 décembre (point 5) : écrire « (sens selon as-Sa'di) » et retirer « Traduction : Hamidullah », ou citer le verset mot pour mot.
2. **Ajouter al-Fatiha 1:2** comme source de « On dit : Al-hamdu lillah » (la fiche `docs/verification/croire-allah-createur.md` la cite, pas le JSON).
3. La fiche de vérification cite encore l'ancien texte (« Puis Allah t'a créé », « papa, maman ») : la leçon dit maintenant « Puis Allah t'a donné la vie », « ta famille ». À remettre à jour (rien de faux).

## Questions existantes rattachées

- `#q` (situation) → faits 09, 07.
- `#r1` → faits 06, 05. **Type corrigé : `pourquoi`** (et non `quoi`) ; la raison est dite mot pour mot dans le verset, donc permise au niveau 1.
- `#r2` (vrai-faux) → fait 03.

## Répartition (rôle Pédagogue)

| Type | Diff. 1 | Diff. 2 | Diff. 3 | Total |
| --- | --- | --- | --- | --- |
| vrai-faux | b01, b02 | b04 | b06, b09 | 5 (55 %) |
| quoi | b03 | b05 | | 2 |
| situation | | b07 | b08 | 2 |
| **Total** | 3 | 3 | 3 | 9 |

Vrai-faux : 3 « vrai » (tous sur Allah, tirés mot pour mot des versets), 2 « faux » (seulement sur l'enfant : « tu savais déjà beaucoup de choses », « on dit Bismillah pour remercier »). **Plus de 25 % de vrai-faux** : sur Allah, la seule forme sûre est l'affirmation vraie (voir refus ci-dessous). Je propose la même exception que pour les leçons de conduite.

## Ce que j'ai refusé d'écrire

| Question écartée | Raison |
| --- | --- |
| « Qui a créé le soleil / les arbres / toi ? » (choix) | Les mauvaises réponses seraient de faux créateurs : phrase d'association, même fausse. |
| « Les gens ont créé le soleil » (vrai-faux « faux ») | Phrase fausse sur la création d'Allah. |
| « D'après le Coran, pourquoi… ? » avec d'autres raisons | Les mauvaises réponses prêteraient au Coran ce qu'il ne dit pas (même problème que b10 du pilote). |
| « Que veut dire shukr ? » (fait 08, sens) | Écrite puis retirée : **répétition** avec `bon-caractere-merci#b05` (« Que veut dire « shukr » ? », réponse « Remercier »). Le fait 08 reste, sans question. |
| « Quel mot dit-on pour remercier Allah ? » (fait 07, quoi) | Répétition de `#q` (énoncé proche, même réponse « Al-hamdu lillah »). |
| « Que veut dire Al-hamdu lillah ? » | Le sens (louange) n'est pas enseigné ici ; il l'est dans `coran-al-fatiha`. |
| Mauvaises réponses « Subhan Allah », « Allahu akbar », « Masha'Allah » | À moitié vraies : on peut les dire devant un bienfait. |
| Question sur 76:1 en choix (« Avant, l'homme était… ») | Mauvaises réponses absurdes ou inventées (un ange, une étoile). |

## Doutes

1. **b05** : les mauvaises réponses (mains, dents…) sont aussi des dons d'Allah ; la question demande ceux que **la leçon cite**, et chaque retour le dit (« Allah te les a donnés aussi ! »). À regarder par l'administrateur.
2. **b08** : « Compter les étoiles », « Ranger mes cadeaux » sont de bonnes choses ; le retour le reconnaît. « Dire Bismillah avant de dormir » est aussi une bonne pratique : il est gardé parce que la question porte sur **remercier**, et le retour le dit.
3. **b07** : situation inventée (le goûter), appuyée sur 16:78 (« l'ouïe ») ; « remercier Allah pour mes oreilles » ne suppose aucun mot imposé.
4. **b02** : « C'est Allah qui t'a donné la vie » (sans accord, alors que « t'a créé » s'accorderait).

## Points pour le comité

- [ ] Simplification hamd / shukr (« Al-hamdu lillah, c'est le merci qu'on dit à Allah ») : déjà ouverte ; les faits 07, 09, 11 et b08, b09 en dépendent.
- [ ] 76:1 rendu « personne ne connaissait ton nom » (`#r2`) : déjà ouvert.
- [ ] `#r1` existante : ses mauvaises réponses (« Pour que nous soyons les plus forts », « … tous pareils ») répondent à « **D'après le Coran**, pourquoi… ? » : elles prêtent au Coran une raison qu'il ne donne pas. À réécrire (par exemple sans « D'après le Coran », ou en vrai-faux) ou à accepter explicitement.
- [ ] Exception au plafond de 25 % pour les vrai-faux « vrai » sur Allah (leçons « croire »).
- [ ] Mot « shukr » : deux leçons (celle-ci et `bon-caractere-merci`) lui donnent deux sens proches mais différents (« remercier Allah » / « remercier les gens et Allah »).

## Vérification par script

JSON valide ; phrases de 15 mots au plus (élisions comptées comme deux mots) ; ids dans l'ordre ; clés (fait principal, type) uniques, y compris avec `#q`, `#r1` (corrigée en `pourquoi`), `#r2` ; 1 bonne et 5 mauvaises réponses par question à choix ; faits cités existants et `verifie` ; citations Hamidullah présentes mot pour mot dans `traduction_fr.json` ; énoncés proches comparés à tous les lots de `lots/` et aux questions existantes ; versement testé hors dépôt (`verser_lot.py` vers un dossier temporaire) : 11 faits, 9 questions, 3 rattachées.
