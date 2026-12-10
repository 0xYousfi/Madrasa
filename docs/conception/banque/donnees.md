# Banque de questions : données, base, voix et livraison

*Partie technique de la conception (10 décembre 2026). Rien n'est construit : à valider par le porteur du projet.*

## 1. Ce qu'on stocke

Trois objets, reliés entre eux :

| Objet | Ce qu'il contient | Qui le valide |
| --- | --- | --- |
| **Fait** | Un énoncé court et sa source exacte (voir `sources.md`). | Sources, puis le comité |
| **Question** | Le texte, la bonne réponse, 5 ou 6 mauvaises réponses validées (l'appli en tire 2 ou 3), les retours, le type (voir `pedagogue.md`), la **réserve** (leçon, atelier ou révision), le niveau minimal, le thème, les faits qui la justifient. | Pédagogue, puis l'administrateur |
| **Validation** | Qui a fait quoi, quand, sur quelle version (proposée, vérifiée, validée, refusée, à revoir). | Écrite automatiquement |

Chaque question a un identifiant qui ne change jamais : la révision de l'enfant s'appuie dessus.

## 2. La séparation des réserves, garantie par la machine

- Une question porte **une seule** réserve. L'appli ne pioche que dans la bonne.
- Une **clé** est calculée pour chaque question : le couple (fait, type), comme le propose le Pédagogue. En arabe, la séparation se fait par modèle d'exercice : chaque modèle n'a qu'une réserve (voir `arabe.md`). Une clé n'existe que dans une seule réserve. L'export vers l'appli refuse tout doublon, et un test le vérifie à chaque envoi.
- Conséquence importante pour aujourd'hui : « Je me souviens » réutilise les petites questions de fin de leçon et des exercices fabriqués comme ceux des ateliers. Avec la règle validée, **la révision doit avoir ses propres questions**. C'est la première réserve à écrire.

## 3. Où vivent les données

**Proposition : une base en ligne pour le travail, un paquet hors ligne pour l'enfant.**

- **La base** (par exemple Supabase, une base PostgreSQL hébergée) garde les faits, les questions, les statuts et l'historique. L'écran d'administration lit et écrit dedans. Seuls les validateurs y ont accès, avec un compte chacun.
- **Le paquet** : à chaque publication, un outil exporte **seulement les questions validées**, par réserve et par thème, en fichiers JSON, et les dépose sur R2 (là où sont déjà les vidéos). L'appli télécharge le paquet de son niveau, le garde sur le téléphone et fonctionne **sans connexion**.
- **Les données de l'enfant restent sur le téléphone**, comme aujourd'hui (progression, révision). Rien sur un enfant ne part en ligne à cette étape. Une synchronisation entre appareils serait une décision séparée (données de mineurs : consentement du parent, RGPD).
- Avantages : on ajoute des questions **sans publier une nouvelle version** de l'appli ; une question retirée disparaît au paquet suivant ; l'appli reste rapide et hors ligne.

**Alternative plus simple pour le pilote** : les questions restent des fichiers JSON dans le dépôt, avec un champ `statut`, et l'écran d'administration est une page privée qui les modifie par l'intermédiaire de GitHub. Pas de base à créer, mais moins confortable au-delà de quelques milliers de questions.

## 4. La voix

- **Français** : chaque question validée reçoit sa voix au moment de l'export (la même voix de synthèse qu'aujourd'hui), question, choix et retours. Ordre de grandeur : 50 000 questions × 6 fichiers × 20 Ko ≈ 6 Go sur R2, téléchargés **par thème** quand l'enfant y arrive.
- **Arabe** : les mots, lettres et syllabes viennent des **enregistrements humains**, par nom de fichier (comme les « enreg » actuels). Une question d'arabe dont un morceau n'est pas encore enregistré reste en « à revoir » (voir `arabe.md`).
- **Coran** : toujours la récitation humaine, jamais la synthèse.
- L'administrateur **écoute** la question dans l'écran d'administration avant de la valider.

## 5. Ce qui change dans l'appli

1. Un petit module « banque » : télécharge, vérifie et garde les paquets ; donne à chaque écran les questions de **sa** réserve.
2. Les leçons gardent leur question principale ; leur petite révision devient la réserve « leçon ».
3. Les ateliers piochent dans la réserve « atelier ». Les exercices fabriqués par le moteur d'arabe restent possibles là où ils sont exacts par construction (voir `arabe.md`).
4. « Je me souviens » pioche **uniquement** dans la réserve « révision », avec les boîtes de répétition (voir `pedagogue.md`).
5. Un test refuse toute question vue dans deux réserves.

## 6. Ordre de travail proposé

1. Valider cette conception.
2. Maquette de l'écran d'administration dans le canevas, à valider.
3. Pilote sur un thème (par exemple la Sira) : 150 faits, 200 à 300 questions réparties dans les trois réserves, validation réelle par l'administrateur, mesure du temps passé.
4. Ensuite seulement : la base en ligne (création du compte par toi ; les clés seulement dans les secrets GitHub), l'export, et le module dans l'appli.

## 7. Décisions qui te reviennent

- Base en ligne (Supabase ou équivalent) ou fichiers dans le dépôt pour le pilote.
- Qui sont les administrateurs, et qui forme le comité consulté.
- Le thème du pilote.
