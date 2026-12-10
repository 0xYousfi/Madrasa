# Banque de questions : conception à valider

*10 décembre 2026. Rien n'est construit. Écrit par le Pédagogue, l'agent Sources, l'Enseignant d'arabe et Claude.*

## Les décisions déjà prises par le porteur du projet

- Les agents **écrivent** les questions à partir de **faits sourcés**. Les modèles de questions guident l'écriture ; ils ne fabriquent rien tout seuls.
- Un **administrateur** humain valide chaque question (valider, corriger, refuser), en consultant des personnes qualifiées. Seules les questions validées arrivent chez l'enfant.
- L'appli ne fait varier que ce qui est sans risque : l'ordre des choix, le tirage des mauvaises réponses déjà validées, le moment de la révision.
- **Trois réserves strictement séparées** : leçon, atelier, révision. Une question n'appartient qu'à une réserve.

## Les quatre parties

| Partie | Ce qu'elle décide |
| --- | --- |
| [`sources.md`](sources.md) | Le format d'un fait sourcé, le lien fait → question, le circuit de validation par lots, la traçabilité, les sujets où être prudent. |
| [`pedagogue.md`](pedagogue.md) | 19 types de questions par niveau, ce qui distingue leçon / atelier / révision, les mauvaises réponses (5 ou 6 validées par question), la répétition, la grille de 8 critères de l'administrateur, les quantités. |
| [`arabe.md`](arabe.md) | Ce qui peut rester fabriqué par le moteur d'arabe (exact par construction) et ce qui doit être écrit et validé ; 15 modèles ; la séparation par modèle ; environ 1 200 enregistrements arabes. |
| [`donnees.md`](donnees.md) | Ce qu'on stocke, la clé qui garantit la séparation, base en ligne + paquet hors ligne, la voix, ce qui change dans l'appli, l'ordre de travail. |

## Les points qui touchent l'existant

- « Je me souviens » reprend aujourd'hui la petite révision des leçons et des exercices fabriqués comme ceux des ateliers. **La réserve « révision » est donc à écrire en premier.**
- Quelques doublons dans les leçons sont à reprendre (exemple : sira-taif, question et révision sur le même fait et le même type).
- En arabe, deux exercices (« écoute et touche la lettre », « nom de la lettre ») passeraient des ateliers à la révision.

## Les décisions qui restent au porteur du projet

1. Valider ce principe et ces règles.
2. Ce qu'on appelle un « thème » (le Pédagogue propose : une leçon et ses sources).
3. Base en ligne (par exemple Supabase) ou fichiers dans le dépôt pour le pilote.
4. Qui sont les administrateurs et le comité consulté.
5. Le thème du pilote (proposé : la Sira).
