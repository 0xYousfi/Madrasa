# Banque, étape 5 : lot « Adam, le premier homme » (`coran-adam`)

*Agents Sources, Scénario et Pédagogue, 14 décembre 2026. Niveau 1 (graine). Méthode : `docs/conception/banque/methode-lot.md`.*

**Faits :** 20 (19 `verifie`, 1 `a_verifier` : fait 01). **Questions :** 13 nouvelles (réserve révision, b01 à b13) ; `#q`, `#r1`, `#r2` rattachées sans changement de texte.

**Règle suivie pour Adam, prophète :** aucune mauvaise réponse, aucun « faux » ne lui prête une parole, un geste ou un défaut ; aucune description physique ; aucune question qui insiste sur la faute (le fait 10, « ils ont mangé de l'arbre », n'est jamais fait principal).

## Vérifications (rôle Sources)

| Référence | Vérification | Résultat |
| --- | --- | --- |
| al-Baqara 2:30-37 | Arabe et Hamidullah relus dans `assets/quran/cites` | Noms appris (31), « Nous n'avons de savoir que ce que Tu nous a appris » (32, « a » sic chez Hamidullah), Adam les informe (33), « Habite le Paradis toi et ton épouse… de partout à votre guise ; mais n'approchez pas de l'arbre que voici » (35), « Allah agréa son repentir car c'est Lui… l'Accueillant au repentir » (37) |
| al-A'raf 7:19-23 | Idem | « le Diable… leur chuchota » (20), « il les fit tomber par tromperie… lorsqu'ils eurent goûté de l'arbre » (22), « Ô notre Seigneur ! Nous avons fait du tort à nous-mêmes. » (23, mot pour mot) |
| as-Sa'di sur 2:35 | [quran.ksu.edu.sa, Saadi 2:35](https://quran.ksu.edu.sa/tafseer/saadi/sura2-aya35.html) (lu par l'outil de lecture) | L'arbre est une espèce dont Allah seul connaît la nature : aucune question sur le fruit (jamais de « pomme ») |

## Références de la leçon à corriger (`sources` du JSON)

1. **« Le premier homme »** (titre, 1re phrase de l'histoire) : vrai et admis de tous, mais **2:30-37 ne le dit pas mot pour mot**. Proposer une source au comité (par exemple an-Nisa' 4:1, sur la création à partir d'un seul être, numéro à confirmer ; traduction à récupérer par `tools/sources_coran.py`). En attendant, fait 01 `a_verifier`, aucune question.
2. La note de 2:30-37 dit « Allah lui apprend les noms ; les anges ne les connaissaient pas » : exact. Rien d'autre à corriger.

## Questions existantes rattachées

- `#q` (situation) → faits 17, 16.
- `#r1` (quoi) → faits 02, 03.
- `#r2` (vrai-faux) → faits 11, 13.

## Répartition (rôle Pédagogue)

| Type | Diff. 1 | Diff. 2 | Diff. 3 | Total |
| --- | --- | --- | --- | --- |
| vrai-faux | b01, b03, b06 | b02, b04, b07, b13 | b05, b10 | 9 (69 %) |
| quoi | b09 | | | 1 |
| situation | | | b11, b12 | 2 |
| sens | | b08 | | 1 |
| **Total** | 4 | 5 | 4 | 13 |

Vrai-faux : 8 « vrai », 1 « faux » (b10 : une conduite d'enfant, se cacher après une tache). Le récit d'Adam ne se questionne honnêtement qu'en « vrai » : toute question à choix sur ce qu'Allah a fait ou dit, ou sur ce qu'Adam a fait ou dit, demanderait des mauvaises réponses qui leur prêtent autre chose.

## Ce que j'ai refusé d'écrire

| Question écartée | Raison |
| --- | --- |
| « Qu'ont dit Adam et son épouse ? » (parole, choix) | Mauvaises réponses = paroles inventées prêtées à un prophète. Remplacée par le vrai-faux b05 (texte Hamidullah). |
| « Qu'ont fait Adam et son épouse après leur erreur ? » (choix) | Mauvaises réponses (« ils se sont cachés », « ils ont accusé… ») indignes d'un prophète. `#r2` le demande déjà en vrai-faux. |
| « De quel arbre / quel fruit ne devaient-ils pas manger ? » | Le Coran ne le dit pas ; les mauvaises réponses prêteraient à Allah un autre interdit. Jamais de « pomme ». |
| « Qui a soufflé la mauvaise idée ? » (qui) | Mauvaises réponses impossibles : « un ange » serait indigne des anges, « un serpent » vient de récits non sourcés. |
| « À qui Allah a-t-Il appris les noms ? » (qui) | Mauvaises réponses = autres prophètes ou anges : enseignement prêté à Allah à tort. |
| « Adam a désobéi exprès », « Adam ne s'est pas repenti » (faux) | Phrases fausses et indignes sur un prophète. |
| La prosternation des anges, le refus d'Iblis, la descente sur terre (2:34, 2:36) | Pas dans l'histoire (choix de la leçon, déjà au comité). |
| Les nudités, les feuilles du Paradis (7:20-22) | Pas enseignés ; non questionnés à cet âge. |
| « Que veut dire Astaghfirullah ? » | Le sens n'est pas expliqué dans la leçon. |
| « at-Tawwab » en « sens » | Nom du Coran : niveau 7. b07 le dit en vrai-faux avec la traduction Hamidullah. |

## Doutes

1. **Fait 04 / b02** (« Adam a dit aux anges les noms des choses ») : tiré du texte complet de 2:33, déjà cité ; il précise l'idée enseignée mais n'est pas dans l'histoire. Le comité le garde-t-il ?
2. **b05** cite 7:23 entre guillemets (Hamidullah mot pour mot, apostrophes typographiques mises droites).
3. **b03** « dans un jardin » : mot de la leçon pour al-janna ; Hamidullah dit « le Paradis » (point ouvert).
4. **b11, b12, b09** : situations d'aujourd'hui (pousser un enfant au parc, parler méchamment à Maman) appuyées sur la phrase à retenir ; elles ne comparent pas l'erreur de l'enfant à celle d'Adam (« Comme Adam » retiré de b12). b11 ajoute « sans le vouloir » pour ne pas parler de violence voulue.
5. **b13** « Astaghfirullah » : mission de la leçon, présentée comme possible, pas comme obligatoire.

## Points pour le comité

- [ ] Fait 01 « Adam est le premier homme » : quelle source citer (4:1 ? autre) ?
- [ ] Le mot « erreur » pour un prophète (leçon, `#q`, `#r2`, faits 11, 15, b05, b08) : le garder, ou dire « Adam a oublié / a désobéi » selon le Coran (Ta-Ha, numéros à vérifier par le comité ; non cités par la leçon) ?
- [ ] « Jardin » ou « Paradis » pour al-janna (déjà ouvert) ; « magnifique » (déjà ouvert).
- [ ] Le Shaytan nommé dans b04 (déjà ouvert pour la leçon).
- [ ] `#r1` existante : mauvaises réponses « À construire une maison », « À planter un jardin » = enseignements prêtés à Allah qui ne sont pas dans le texte. Sans rien d'indigne, mais contraire à la règle de la méthode : à réécrire ou à accepter.
- [ ] `#q` existante : « Que peux-tu faire, comme Adam ? » rapproche le jus renversé de la faute d'un prophète ; formulation respectueuse ?
- [ ] Exception au plafond de 25 % pour les vrai-faux sur un récit de prophète.

## Vérification par script

JSON valide ; phrases de 15 mots au plus ; ids dans l'ordre ; clés uniques avec `#q`, `#r1`, `#r2` ; 5 mauvaises réponses par question à choix ; aucun fait `a_verifier` cité ; citations Hamidullah mot pour mot ; comparaison des énoncés avec tous les lots ; versement testé hors dépôt : 20 faits, 13 questions, 3 rattachées.
