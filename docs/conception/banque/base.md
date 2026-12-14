# La base de la banque (Supabase) : ce qui est construit

*Étape 2, validée le 10 décembre 2026. Fichier : `supabase/migrations/0001_banque.sql`, appliqué par `.github/workflows/banque.yml`.*

## Les tiroirs

| Tiroir | Contenu |
| --- | --- |
| `lecons` | Les leçons du chemin (id de l'appli, titre, univers, niveau, place). |
| `faits` | Un fait sourcé : énoncé, type de source, référence, passage, ce que la source ne dit pas, niveau minimal, statut (`propose`, `verifie`, `valide_comite`, `a_verifier`, `refuse`), version. |
| `questions` | Une question : réserve (`lecon`, `revision`, `atelier`), type (19 types du Pédagogue), difficulté 1-4, énoncé, affichage, vrai/faux, étapes (ordre), retour, fait principal, clé, statut (`proposee`, `verifiee`, `a_valider`, `validee`, `refusee`, `a_revoir`), quasi-doublon repéré, version. |
| `reponses` | Les réponses d'une question à choix : 1 bonne, 2 à 6 mauvaises, chacune avec son retour. |
| `question_faits` | Les faits qui justifient chaque question. |
| `avis` | Les avis et signalements des relecteurs. |
| `historique` | Qui a fait quoi, quand (écrit par la base). |
| `personnes` | Les comptes et leur rôle (`administrateur`, `relecteur`). |

## Les règles tenues par la base

1. Pas de question « à valider » ou « validée » sans fait sourcé.
2. Une question a une seule réserve ; une leçon a une seule question « leçon ».
3. La clé (fait principal + type) est unique dans toute la banque : jamais deux fois la même chose.
4. Une **répétition** = un énoncé proche (≥ 0,45) **et** une bonne réponse proche (≥ 0,5), toutes réserves confondues (`plus_proche()`, migration 0003, étape 4 du 14 décembre 2026). Elle est repérée (`proche_de`) au passage « à valider » et bloquée tant que l'administrateur n'a pas tranché (`doublon_accepte`) ; la vue `doublons_possibles` les liste. Comparer l'énoncé seul repérait surtout des questions sur le même modèle (« Comment dit-on « un » / « dix » ? »), qui ne se répètent pas. Le niveau bloquant reste la clé fait + forme (règle 3), dès que les vrais faits existent (étape 5).
5. Un fait corrigé, à vérifier ou refusé renvoie ses questions « à revoir » ; un texte de question modifié repasse « à valider ».

Une question validée doit avoir exactement une bonne réponse et au moins une mauvaise (sauf vrai/faux et ordre) ; les nouvelles questions visent 5 ou 6 mauvaises réponses validées.

## Étape 3 : l'existant versé (10 décembre 2026)

`tools/banque/verser_existant.py` écrit `supabase/donnees/0001_existant.sql` : 125 leçons et 18 ateliers, 125 questions « leçon », 284 « révision », 87 « atelier », toutes **validées** (décision du porteur du projet ; on revoit ensuite). Chaque question a un **fait provisoire** (`cree_par = 'versement'`) en attendant les vrais faits de l'étape 5. Le type de chaque question est deviné d'après son énoncé (à corriger au besoin dans l'admin). Pendant le versement, un quasi-doublon est noté mais ne bloque pas (`0002_versement.sql`).

## Sécurité

Sans compte : aucun accès. Avec un compte absent de `personnes` : rien de visible. Relecteur : lit et donne son avis. Administrateur : écrit. Les agents et GitHub passent par la connexion de la base (secret `SUPABASE_DB_URL`). L'appli des enfants ne se connecte jamais à la base.

`supabase/tests/regles.sql` vérifie chaque règle sur la vraie base, dans une transaction annulée.
