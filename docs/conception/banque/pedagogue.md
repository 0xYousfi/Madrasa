# La banque de questions : le regard du Pédagogue

*Agent Pédagogue, 10 décembre 2026. Proposition à valider par le porteur du projet. S'appuie sur `docs/charte-pedagogique.md`, le tableau de difficulté de `docs/conception/niveaux-6-10.md` (partie 2), `docs/format-lecon.md`, `lib/models/revision.dart`, `revision_seance.dart` et `atelier.dart`.*

**Rappel des décisions :** les agents écrivent chaque question à partir d'un fait sourcé ; l'administrateur la valide, la corrige ou la refuse ; l'appli ne fait varier que l'ordre des choix, le tirage des mauvaises réponses (déjà validées) et le moment de la révision. Trois réserves séparées : **leçon**, **atelier**, **révision**.

**Ce que j'entends par « thème » :** un sujet du chemin, c'est-à-dire une leçon et ses sources (« Isra », « Tenir sa promesse », « ال lunaire »). *À confirmer par le porteur du projet.*

## 1. Les modèles de questions

Un modèle guide l'écriture ; il ne fabrique rien. Chaque question porte : `fait` (l'identifiant du fait sourcé), `type`, `reserve`, `niveau`, `difficulte`.

| # | Type | Faits | Bonne question si… / mauvaise si… | Exemple réel | Dès le niveau |
| --- | --- | --- | --- | --- | --- |
| 1 | **Qui ?** | Personnes de l'histoire | Le nom a été entendu / un nom jamais dit | « Qui a été le premier à appeler à la prière, à Médine ? » (pratique-adhan) | 1 |
| 2 | **Quoi ?** | Objets, actions | Un détail qui porte le sens / un détail décoratif | « Que lançaient les oiseaux sur l'armée ? » (coran-al-fil) | 1 |
| 3 | **Où ? Quand ?** | Lieux, moments | Lieu vécu dans le récit / date en chiffres | « Dans quelle grotte se sont cachés le Prophète ﷺ et Abou Bakr ? » (sira-hijra) | 2 |
| 4 | **Combien ?** | Nombres qui ont un sens | Le nombre fait partie du geste / un nombre « par cœur » sans intérêt | « Combien de fois les pèlerins tournent-ils autour de la Kaaba ? » (pratique-hajj) | 2 |
| 5 | **Qu'a-t-il dit ?** | Paroles rapportées | Parole courte et sourcée / mauvaise réponse indigne placée dans la bouche d'un prophète | « Qu'a dit le Prophète ﷺ à Abou Bakr dans la grotte ? » (sira-hijra) | 1 |
| 6 | **Que fais-tu ?** (situation) | Valeurs, pratique | Une mauvaise réponse tente vraiment / la bonne saute aux yeux | « Ton cousin a cassé ta tour, et la colère monte. Que fais-tu ? » (bon-caractere-colere) | 1 |
| 7 | **Vrai ou faux** | Faits concrets | Phrase affirmative, un seul fait / négation, double négation, « faux » dit sur Allah | « Les Qouraych sont arrivés juste au-dessus de la grotte. » (sira-hijra) | 1 |
| 8 | **Que veut dire ?** | Mots arabes, mots de la religion | Le mot a été expliqué / mot jamais expliqué | « Que veut dire « al-Amin » ? » (bon-caractere-03-verite) | 1 (mots du Coran : 7) |
| 9 | **Écoute et choisis** | Sourates, lettres, appels | Sons bien distincts à l'oreille / deux sons que la voix dit pareil | « Écoute bien : de quelle sourate vient ce verset ? » (Je me souviens) | 1 |
| 10 | **Lis et choisis** | Arabe écrit | Lettres et signes déjà vus / un signe pas encore appris | « À toi de lire, sans aide : comment se lit الْبَيْت ? » (arabe-al-lunaire) | 3 |
| 11 | **L'intrus** | Familles (lettres, prières, livres) | Une seule règle de tri / deux intrus possibles | « Laquelle est l'intruse ? د ذ ح » (atelier a05) | 2 |
| 12 | **Complète la phrase** | Phrase à retenir, invocations, sens d'un verset | Le mot manquant est le mot fort / un mot outil (« le », « et ») | « Quand Allah est avec moi, je n'ai rien à … » (sira-hijra) | 2 |
| 13 | **Associe** | Paires (livre ↔ prophète, mot ↔ sens) | 3 paires, toutes vues / paires de leçons pas faites | « Quel livre Allah a-t-Il donné à Moussa ? » (croire-les-livres), à faire en paires | 4 |
| 14 | **Pourquoi ?** | Causes, raisons d'un geste | La raison est dans l'histoire / la raison est une opinion | « Pourquoi un jour pour la chamelle, et un jour pour le peuple ? » (coran-salih) | 6 (avant : seulement si la raison est dite mot pour mot) |
| 15 | **Remets dans l'ordre** | Récits, gestes (ablutions, prière) | Cartes à toucher / trois longues phrases à comparer (cas actuel) | « Remets l'histoire de Salih dans l'ordre. » (coran-salih) | 2 en images ; 3 cartes texte : 6 ; 5 cartes : 9 |
| 16 | **Relie deux leçons** | Spirale du chemin | Le lien est vrai et déjà enseigné / lien inventé | « Quel peuple vivait sur la terre avant les Thamoud ? » (coran-salih → Houd) | 8 (difficulté 4) |
| 17 | **Plusieurs bonnes réponses** | Listes (prophètes du Mi'raj) | Toutes les bonnes sont dans la source / liste ouverte | « Qui le Prophète ﷺ a-t-il rencontré dans les cieux ? » (sira-miraj, à écrire) | 8 |
| 18 | **Deux biens** (dilemme) | Choix justes, Hudaybiya | Les deux choix sont bons, l'un est meilleur selon la source / l'un est mauvais (ce n'est plus un dilemme) | À écrire (niveau 8) | 8 |
| 19 | **Explique à ton parent** | Phrase à retenir | Le parent a la réponse attendue / pas de réponse attendue | À écrire (niveau 10) | 10 |

## 2. Leçon, atelier, révision : trois réserves vraiment différentes

| | Leçon | Atelier | Révision (« Je me souviens ») |
| --- | --- | --- | --- |
| **But** | Vérifier que l'enfant a **compris** l'histoire qu'il vient d'entendre, et l'objectif unique | **S'entraîner** à un savoir-faire (lire, reconnaître, trier, associer) | **Retrouver de mémoire**, des jours après |
| **Forme** | Types 1-6 et 14 ; s'appuie sur l'histoire encore fraîche ; retour long qui renvoie à l'histoire | Types 7-13 et 15, courts et rapides ; retour bref (« Bravo ! », « Regarde ») ; 7 exercices dont 2 de rappel | Énoncé **autonome** (le personnage est nommé, aucun « il » sans contexte) ; types 1-5, 7, 8, 12, 14-17 |
| **Difficulté** | Celle du niveau (tableau, colonne « Question de la leçon ») ; jamais évidente sans l'histoire | Monte dans l'atelier ; le rappel porte sur les ateliers d'avant | Monte avec la boîte : 1 (rappel direct), 2, 3, puis 4 dès le niveau 8 |
| **Taille par thème** | 8 à 15 (question principale + petite révision de fin) | 80 à 120 (thèmes d'arabe et de vocabulaire surtout) | 100 à 150 |

**La règle de séparation :** la clé d'une question est le couple **(fait, type)**. Une clé n'existe que dans **une** réserve. La même idée peut revenir dans une autre réserve seulement sous un autre type (« Qu'a dit le Prophète ﷺ à Taïf ? » en leçon, « Vrai ou faux : plus tard, les gens de Taïf sont devenus musulmans » en révision). L'outil de l'administrateur refuse une clé déjà prise.

**À corriger dans l'existant :** aujourd'hui une leçon en boîte 0 reprend sa propre question en révision (`_question` dans `revision_seance.dart`). Avec trois réserves, la boîte 0 doit tirer une question de **difficulté 1 dans la réserve révision**. Certains doublons sont aussi à reprendre, par exemple sira-taif : la question et la révision de difficulté 2 portent sur le même fait, avec le même type.

## 3. Les mauvaises réponses

1. **Même nature** que la bonne : un lieu contre des lieux, une parole contre des paroles. Même longueur et même forme de phrase.
2. **Plausibles :** tirées du monde de l'histoire ou d'une leçon voisine (Hira contre Thawr). Jamais absurdes ni pour rire (« Dix fêtes », « Rien du tout ») : elles rendent la bonne réponse évidente.
3. **Jamais à moitié vraies.** Si un comité peut défendre la mauvaise réponse, elle sort.
4. **Jamais humiliantes**, ni pour l'enfant ni pour un peuple. Pas de « tout le monde », « jamais », « aucun ».
5. **Rien d'indigne** dans la bouche d'un prophète, d'un ange ou d'un compagnon, même comme mauvaise réponse. Aucune phrase de mécréance ou d'association, même fausse. (« Punis-les ! », dans sira-taif, est à soumettre au comité.)
6. **Situations :** la mauvaise réponse est une vraie tentation d'enfant (attendre, accuser le chat), pas une violence.
7. **Chaque mauvaise réponse a son retour validé**, qui donne une piste (« Qu'avait dit la maman à son fils ? »), jamais « Faux ! ».

**Combien en valider :** **5 ou 6 par question à choix**. L'appli en tire 2 (3 choix, niveaux 1 à 7) ou 3 (4 choix, dès le niveau 8). Chaque tirage doit rester juste : l'administrateur valide la liste entière, pas un trio. Vrai/faux : pas de distracteur, mais un retour qui explique dans les deux cas.

## 4. La répétition

- **Une fiche par thème, pas par question** (comme aujourd'hui) : boîte 0 à 4, retour après 1, 3, 7, 21 puis 60 jours. La boîte choisit la **difficulté**, le tirage choisit la **question**, toujours dans la réserve révision.
- **Une question ratée :** le thème repasse en boîte 0. Le lendemain, l'enfant voit **le même fait sous une autre forme**. La question ratée elle-même revient après 3 jours au plus tôt, avec ses choix remélangés.
- **Le mélange :** jamais deux questions du même thème dans une séance, au moins deux univers. Dès le niveau 9, une question d'un niveau d'avant à chaque séance.
- **Le quota :** 3 questions de thèmes, plus une ou deux lettres, un « J'écris » ou « Je dis », et un bonus : **6 au plus** (4 pour les 3-5 ans). La séance reste sous 5 minutes.
- **Ne pas reposer trop tôt :** l'appli garde, pour chaque enfant, la date de chaque question vue (aujourd'hui, une liste de 60 seulement, pour les ateliers). Une question ne revient pas avant **30 jours**. Un même fait ne revient pas deux séances de suite, sauf après une erreur. Si tout le reste a été vu, on prend la question vue il y a le plus longtemps.

## 5. La grille de l'administrateur

À cocher pour chaque question ; une seule case vide, et la question est corrigée ou refusée.

1. **Exact :** le fait est dans la source citée, et l'agent Sources l'a vérifié.
2. **Une seule bonne réponse**, quel que soit le tirage des mauvaises réponses (sauf type 17).
3. **Compréhensible au niveau visé :** longueur de phrase du tableau, mots connus, énoncé clair même à l'oral.
4. **Pas évidente :** il faut avoir écouté ou s'être souvenu pour répondre.
5. **Ni genre ni famille supposée :** aucun accord pour l'enfant, pas de « tes deux parents ».
6. **Rien qui fait peur ni qui humilie**, dans la question, les choix et les retours.
7. **Mauvaises réponses correctes :** plausibles, de même nature, jamais à moitié vraies, rien d'indigne (partie 3), avec un retour qui guide.
8. **Bonne réserve, bonne clé :** le couple (fait, type) n'existe nulle part ailleurs, et la difficulté va avec la réserve.

## 6. Combien, et comment mesurer la variété

- **Au départ : 200 à 300 par thème**, réparties comme dans la partie 2. Dans la réserve révision, environ un tiers par difficulté (1, 2, 3), et la difficulté 4 dès le niveau 8. Aucun type ne dépasse 25 % d'une réserve.
- **Par niveau :** les thèmes des niveaux 1 et 2 d'abord (ce sont les plus révisés), puis niveau par niveau. Un thème avec moins de 30 questions de révision validées ne doit pas bloquer le chemin (`seuil` de `revision.dart`).
- **Le calcul :** un enfant qui fait une séance par jour voit environ 1 000 questions de thèmes par an, réparties sur 30 à 100 thèmes faits, soit 10 à 35 par thème. Avec plus de 100 questions de révision par thème, il ne revoit presque jamais la même la première année.
- **Mesurer la variété réelle** (sans aucune donnée qui sorte de l'appareil, à montrer dans l'espace parents ou en test) :
  - le **taux de nouveauté** : la part des questions d'une séance jamais vues par cet enfant (cible : 80 % ou plus la première année) ;
  - le **délai de retour** d'une même question (cible : 30 jours ou plus) ;
  - la **couverture** : la part des faits d'un thème déjà vus.
- **Ce qui ne compte pas :** un autre ordre des choix ou un autre tirage de mauvaises réponses donne une **variante**, pas une question nouvelle. La variété se compte en couples (fait, type) validés.
- **La charge de l'administrateur :** 250 questions × environ 300 thèmes sur 10 niveaux = 75 000 questions à valider. Il faut un écran rapide (la grille en 8 cases, les questions groupées par fait) et un ordre de priorité par niveau.
