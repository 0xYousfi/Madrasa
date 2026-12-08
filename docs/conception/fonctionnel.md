# Conception fonctionnelle : la structure de l'appli

*Agent Designer fonctionnel. Version 1, 2 décembre 2026. À valider par le porteur du projet avant l'étape technique.*

## 1. Ce que fait le marché

| Appli | Ce qu'elle fait bien | Ce qu'on en retient |
| --- | --- | --- |
| Khan Academy Kids | Le parent donne son e-mail, puis crée un profil par enfant ; l'enfant choisit son animal guide. Un suivi parent volontairement léger. Gratuit, sans pub. | Le modèle à suivre : **un compte parent, des profils enfants**. |
| Thurayya (Coran pour enfants) | Plusieurs profils sous un même compte, suivi des progrès pour les parents. | Les profils multiples sont devenus la norme. |
| Rawa | Chaque bonne action fait fleurir un jardin virtuel ; deux espaces séparés, parent et enfant. | Très proche de notre arbre : l'idée plaît. |
| NoorQuest | L'enfant gagne des étoiles et débloque des morceaux de mosquée. | Construire quelque chose qui grandit motive plus qu'un score. |
| Deenee, NOOR, DeenBloom | Trophées, récompenses, points d'expérience, niveaux. | Courant, mais à doser : récompenser l'effort, pas la vitesse. |
| Hakma | Un classement entre enfants. | **À éviter** chez les 3-10 ans (voir § 5). |
| Kahf Kids | Contenus islamiques avec contrôle parental. | La porte parentale est attendue par les parents. |

**Ce que dit la recherche sur la motivation :** les effets des badges, points et classements sur la motivation intérieure sont **contrastés**. Les deux écueils relevés sont un enfant qui ne se sent pas capable, et un enfant qui ne se sent pas libre de ses choix. Laisser l'enfant choisir parmi plusieurs badges peut nourrir ce besoin d'autonomie.

**Ce que dit la loi (France) :** sous 15 ans, le consentement au traitement des données se donne **ensemble, par l'enfant et par un parent** (CNIL, recommandation 4). La CNIL demande aussi des précautions particulières, notamment d'éviter le profilage des mineurs.

## 2. Les principes retenus

1. **Le parent possède le compte, l'enfant a un profil.** L'enfant ne tape jamais d'e-mail ni de mot de passe : il touche son avatar.
2. **Une porte parentale** devant tout ce qui est réglage, donnée ou lien vers l'extérieur.
3. **Le moins de données possible** : prénom ou surnom, tranche d'âge, avatar dessiné. Pas de photo, pas de date de naissance.
4. **La motivation par ce qui grandit** (l'arbre) et par la collection (les trésors), **jamais par la peur de perdre** : pas de série perdue, pas d'arbre qui fane.
5. **Pas de classement public.** Le défi se fait contre soi-même, ou ensemble en famille.
6. **Trois touchers au plus** de l'ouverture à une leçon.

## 3. Les parcours

**Premier lancement (une seule fois, avec le parent)**
1. Écran d'accueil : l'arbre, le nom de l'appli, « Commencer ».
2. Porte parentale, puis « Créons l'espace de votre famille » : le parent choisit un **code parent** à 4 chiffres.
3. Ajouter un enfant : prénom ou surnom, tranche d'âge (3-5, 6-7, 8-10), avatar parmi des dessins.
4. Ajouter un autre enfant, ou « C'est parti ».

**Chaque jour (l'enfant seul)**
1. « Qui joue aujourd'hui ? » : les avatars des enfants. Un toucher.
2. La carte de son niveau (comme aujourd'hui), avec **son** arbre en haut.
3. Il touche l'étape suivante : la leçon.

**Fin de leçon**
1. Bonne réponse : une feuille s'envole vers l'arbre.
2. La mission du jour s'affiche, « Je l'ai faite ! » quand c'est fait.
3. Parfois, un trésor gagné (voir § 4) : une petite animation, puis retour à la carte.

**Espace parent (derrière la porte parentale)**
- Pour chaque enfant : où il en est, ses dernières leçons, les missions à valider.
- Gérer les profils : ajouter, renommer, supprimer (avec toutes ses données).
- Réglages : son, durée de jeu par jour, verrouiller le contenu de niveaux plus avancés.

## 4. Les écrans

| Écran | But | Ce qu'on y voit | Ce qu'on peut y faire |
| --- | --- | --- | --- |
| **Accueil** | Ouvrir l'appli | L'arbre, le nom, un bouton | Commencer |
| **Qui joue ?** | Choisir son profil | Les avatars et les prénoms, chacun avec son petit arbre | Toucher son avatar ; « Parents » (porte parentale) |
| **Création d'un profil** | Ajouter un enfant | Champ prénom, trois tranches d'âge, une grille d'avatars | Valider |
| **Carte du niveau** (existe) | Avancer | Le chemin, les étapes, l'arbre de l'enfant | Ouvrir une étape |
| **Leçon** (existe) | Apprendre | Vidéo, histoire, question, mission | Répondre, regarder, « Je l'ai faite » |
| **Mon arbre** | Voir ses progrès | L'arbre en grand ; une branche par univers ; feuilles, fleurs, fruits | Toucher une branche : ce qu'on a appris dans cet univers |
| **Mes trésors** | Collectionner | Les badges gagnés, et des silhouettes pour ceux à venir | Toucher un trésor : comment on l'a gagné |
| **Porte parentale** | Protéger | Une question d'adulte (« Tape le résultat de 7 × 8 »), puis le code parent | — |
| **Espace parent** (existe, à enrichir) | Suivre et régler | Un onglet par enfant | Valider des missions, gérer les profils, réglages |

## 5. La motivation

**L'arbre de l'enfant (un par profil)**
- Chaque leçon terminée ajoute **une feuille** sur la branche de son univers (Croire, Coran, Sira, Bon caractère, Pratique, Arabe…).
- Chaque **mission validée par le parent** fait éclore **une fleur** : on récompense ce qui se fait dans la vraie vie.
- Un niveau terminé fait apparaître **les fruits**, et l'arbre grandit d'une taille (graine, pousse, arbuste, arbre…), comme les niveaux du chemin.
- L'arbre ne perd jamais rien.

**Les trésors (badges)** (construits le 8 décembre 2026 : voir « Les trésors » plus bas)
- Ils récompensent un **cap** : première leçon, première mission, un univers terminé, une sourate écoutée en entier, cinq missions validées, toutes les lettres de la barque…
- Jamais la vitesse, jamais un nombre de jours d'affilée.
- Beaucoup de silhouettes visibles : l'enfant voit ce qu'il peut encore découvrir et choisit son prochain objectif.
- **Point pour le comité :** les noms et l'esprit des trésors (on apprend pour Allah, pas pour un badge). Proposition : chaque trésor rappelle une parole ou une valeur (« La graine de la sincérité »), sans promesse de récompense divine.

**Le défi**
- **Recommandé :** défi contre soi-même (« Ton arbre a 3 feuilles de plus que la semaine dernière ») et **défi en famille** (frères et sœurs remplissent ensemble un « jardin de la famille »).
- **Plus tard, si besoin :** un mode classe, où un enseignant voit sa classe, sans classement affiché aux enfants.
- **Exclu :** classement entre enfants inconnus, comparaison publique.

## 6. Le confort d'utilisation

- Chaque consigne est aussi **dite à voix haute** (les 3-5 ans ne lisent pas).
- Boutons d'au moins 64 points, couleurs contrastées, rien d'important ne dépend de la couleur seule.
- Une seule action principale par écran.
- Vidéo : un bouton pause toujours visible, et une pause en touchant l'image (corrigé le 2 décembre).
- Pas de lecture automatique de la suite, pas de pub, aucun achat accessible sans la porte parentale.

## 7. Les décisions

**Tranchées par le porteur du projet le 2 décembre 2026 : les quatre recommandations sont retenues** (A1 profils sur l'appareil, B défi contre soi-même et en famille, C trésors après l'arbre, D un seul parcours avec la tranche d'âge enregistrée).


| Décision | Options | Recommandation |
| --- | --- | --- |
| **A. Le compte pour le prototype** | 1. Profils sur l'appareil seulement (pas d'inscription, rien ne quitte le téléphone). 2. Compte parent en ligne dès maintenant (e-mail, synchronisation entre appareils). | **1** pour le prototype : rapide, aucune donnée en ligne, rien à déclarer. Le compte en ligne vient à l'étape suivante, en reprenant les profils existants. |
| **B. Le défi** | Contre soi-même et en famille / classement entre enfants | **Contre soi-même et en famille.** |
| **C. Les trésors** | Dans le prototype / après | **Après** l'arbre par profil, une fois les noms validés par le comité. |
| **D. Les tranches d'âge** | Un seul parcours pour tous / un parcours adapté par tranche | Un seul parcours au début, avec la tranche d'âge enregistrée pour plus tard. |

## 8. La suite

1. ~~Le porteur du projet tranche les décisions A à D.~~ Fait.
2. Maquettes des écrans nouveaux : Qui joue ?, Création d'un profil, Porte parentale, Mon arbre (canevas Design du 2 décembre), à valider.
3. L'agent Architecte technique écrit `docs/conception/technique.md` et découpe la construction en petites étapes.

## Sources

- Applis : fiches App Store et Google Play de Deenee, Hakma, Rawa, Thurayya, NOOR, DeenBloom, NoorQuest ; comparatif Kahf Kids 2026 ; Common Sense Media sur Khan Academy Kids.
- Motivation : méta-analyse sur la gamification et la motivation intrinsèque (Educational Technology Research and Development, 2023) ; Hadi Mogavi et al., *When Gamification Spoils Your Learning* (2022).
- Loi : CNIL, recommandations 4 et 8 sur les droits numériques des mineurs.

## Animations, deuxième vague (3 décembre 2026)

Demandé par le porteur du projet : « carte qui vit », animations dans la leçon, « Mon arbre », et plus de choses dans le ciel. L'appli sera surtout utilisée sur téléphone.

**Avis du Designer fonctionnel.** Chaque animation doit avoir un sens pour l'enfant : lui dire l'heure, lui montrer son progrès, ou fêter un effort. Rien ne le retient sur l'écran.
- **Le ciel suit l'heure du téléphone.** L'aube est rose, le jour bleu, et le soleil avance d'est en ouest. Le soir est orangé. La nuit, on voit le croissant de lune (hilal) et des étoiles. L'enfant relie le ciel de l'appli au vrai ciel, et donc au rythme de la journée.
- **Une récompense dans le ciel après une leçon.** Le jour, un arc-en-ciel apparaît pendant 7 s ; la nuit, une étoile filante passe.
- **Des choses du ciel, peu à la fois, lentes :**
  - trois nuages ;
  - des oiseaux en V, deux passages par minute ;
  - le jour, trois graines de pissenlit qui s'envolent (le rappel de la graine qui deviendra arbre) ;
  - la nuit, une étoile filante par minute.
- **La carte garde la trace de ce qui a été fait.** Le buisson de chaque étape finie fleurit (au moment de la marche de l'avatar), et deux papillons volettent près des dernières étapes finies (des lucioles la nuit).
- **Dans la leçon :**
  - bonne réponse : des étoiles jaillissent et le téléphone vibre un peu ;
  - réponse à revoir : un léger balancement, jamais punitif ;
  - fin de leçon : une feuille pousse, en moins de 2 s, et un toucher ferme la fête.
- **Mon arbre :** l'arbre se balance au vent, et les feuilles gagnées depuis la dernière visite poussent sous les yeux de l'enfant.
- **Écarté :** les animations qui bouclent sans fin, les sons à chaque animation, et tout ce qui couvre le chemin ou les boutons.

## Les jeux de l'esprit (3 décembre 2026)

Demandé par le porteur du projet : « approfondir les connaissances de l'enfant, son intelligence, ses réflexes et sa concentration ». Un agent dédié, le **Concepteur de jeux** (`agents/concepteur-jeux.md`), écrit le programme (`docs/jeux/programme.md`).

- **Fait :** la salle de jeux, ouverte depuis la Bibliothèque (« Les jeux de l'esprit »), avec deux jeux : **Les paires** (mémoire) et **Attrape les dattes** (contrôle de soi). Chaque jeu a 5 niveaux ; la difficulté s'adapte à l'enfant (3 réussites → niveau au-dessus, 2 échecs → niveau en dessous), en partant de son âge. Record personnel, jamais de classement.
- **À décider :** une pause-jeu sur le chemin toutes les 3 ou 4 leçons ; l'ordre des prochains jeux ; la courbe par compétence dans l'espace parents.

## Le petit bilan du soir (3 décembre 2026)

Avant, le petit bilan montrait chaque soir les trois mêmes questions écrites : rien pour le petit qui ne lit pas, aucun lien avec sa journée, rien qui reste. Il a maintenant quatre moments, tous lus par la voix (bouton haut-parleur) :

| Moment | Ce que fait l'enfant | Ce qui en reste |
| --- | --- | --- |
| **Ma journée** | Retrouve la leçon du jour (ou une des 3 derniers jours dont la mission attend) et sa mission ; répond « Oui, je l'ai faite ! » ou « Demain, inch'Allah ». | « Oui » = la mission passe en attente du parent, comme depuis la leçon. Sans leçon : « Raconte ta journée ». |
| **Mon cœur ce soir** | Touche un des quatre visages (content, fatigué, triste, fâché) ; une phrase invite à en parler. | Rien n'est enregistré (moins de données possible). |
| **On en parle** | Une question pour parler avec le parent, différente chaque soir (dix questions). | — |
| **Mon intention pour demain** | Choisit une bonne action parmi trois (neuf à tour de rôle). | Le lendemain, un bandeau sur le chemin : « Ma bonne intention d'aujourd'hui », avec « C'est fait ! ». Sans reproche : s'il n'est pas touché, il disparaît le jour suivant. |

Sources de l'intention : les actes ne valent que par les intentions (Bukhari et Muslim, 'Umar) ; la bonne intention est écrite même sans être faite (Bukhari et Muslim, Ibn 'Abbas). Le reste est du cadre. Stockage : une clé par profil (`p.<id>.intention`), effacée avec le profil.

**Ce qui change, et quand** (par enfant, clé `p.<id>.veillee`) :

- **Le Coran du soir** et **l'histoire du soir** avancent d'un cran à chaque nouveau soir où l'enfant les ouvre : rien n'est sauté s'il ne les ouvre pas pendant quelques jours. Le Coran alterne petite sourate et versets d'une grande sourate.
- **Le petit bilan** ne change (question et intentions proposées) que s'il a été **terminé** : mon cœur, « On en a parlé », mon intention. Trois points dorés montrent où en est l'enfant. « Ma journée » ne bloque pas : certains soirs, il n'y a pas de leçon.

## La bibliothèque : revoir, pas avancer (3 décembre 2026)

Problème : l'étape en cours du chemin était aussi ouverte dans la bibliothèque. La faire là-bas faisait avancer le chemin sans que l'enfant le voie, et revoir une leçon le renvoyait sur l'accueil.

Règle retenue : **on n'avance que sur le chemin ; la bibliothèque sert à revoir.**

| Étape dans la bibliothèque | Étiquette | Au toucher |
| --- | --- | --- |
| Terminée | « Revoir » | La leçon s'ouvre en mode revoir (« J'ai revu ! » ramène à la bibliothèque) ; une pause-jeu se rejoue sans compter ; le jeu des ablutions se refait sans compter. Rien ne change sur le chemin. |
| En cours (ou ouverte) | « Sur ton chemin » | « Cette étape t'attend sur ton chemin : on y va ! », puis l'accueil s'ouvre sur l'étape. |
| Pas encore atteinte | — | « Cette étape s'ouvrira quand tu l'atteindras sur ton chemin. » |

Le défi d'un niveau ne se revoit pas depuis la bibliothèque.

## L'histoire de la famille dans l'appli (4 décembre 2026)

Voir `docs/histoire/famille.md` et `docs/chemin.md`.

- **Le chapitre du niveau.** Sur la carte, la carte de progression commence par « Chapitre N · titre » et une phrase qui relie l'histoire et la vie de l'enfant (`chapter` dans `assets/path.json`).
- **« Ce soir, Papi raconte… ».** Sous la progression, un bandeau annonce l'histoire que Papi racontera, quand l'enfant a vécu un nouvel épisode de la frise. Le toucher ouvre la veillée directement sur l'histoire.
- **La veillée.** Les soirs d'histoire, Papi raconte d'abord les épisodes vécus, dans l'ordre du chemin, un par soir, sans répéter. Quand il a tout raconté, l'appli lit une histoire « bonus » (les histoires du soir sans épisode). Chaque profil a son propre Papi.
- **La frise du temps** (bibliothèque) : les deux récits, les prophètes et la vie du Prophète ﷺ. Un épisode s'allume quand sa leçon est faite (on peut la revoir), le suivant s'annonce, les autres restent « à découvrir ». Au bout : « Aujourd'hui, c'est toi, avec ta famille ». Données : `assets/frise.json`.
- **Le prénom.** `{enfant}` dans une leçon devient le prénom du profil (ou « Toi »). Plus de prénom inventé dans l'appli ; « Papa » et « Maman » prennent une majuscule.
- **Espace parents.** Une carte « L'histoire de votre famille » explique tout cela au parent.

## « Je me souviens » : la révision (8 décembre 2026)

Décidé avec le porteur du projet : une **bulle**, pas une étape de plus sur le chemin.

- **Où :** sur « Mon chemin », sous le bandeau de Papi : « Je me souviens : 3 questions de tes leçons ». Elle apparaît quand des leçons reviennent (au plus une séance proposée par jour), ou quand le chemin attend.
- **Quoi :** 3 questions de leçons déjà faites, tout en voix (la question et les réponses sont lues dès qu'elles s'affichent, le retour après chaque réponse, un encouragement). Pas de note.
- **Quand une leçon revient (répétition espacée) :** le lendemain du jour où elle a été faite ; puis une bonne réponse l'espace (3, 7, 21, 60 jours), une erreur la fait revenir le lendemain.
- **Le contrôle :** après **3 nouvelles leçons sans révision**, la leçon suivante attend une séance (la bulle devient « Pour continuer ton chemin »). Une séance débloque, même avec des erreurs. Jamais bloqués : les jeux, la veillée, la bibliothèque, une leçon déjà faite. Un enfant qui avait déjà avancé n'est pas bloqué d'un coup : ses leçons comptent comme connues.
- **Espace parents :** « Révisions cette semaine : N ».
- Code : `lib/models/revision.dart`, `lib/screens/revision_screen.dart` ; tests : `test/revision_test.dart`.

## La sauvegarde (8 décembre 2026)

Décidé avec le porteur du projet : **une sauvegarde par code, sans serveur ni compte**, pour commencer.

- **Où :** espace parents, carte « Sauvegarde » (en bas, car elle concerne tous les enfants de l'appareil).
- **Créer :** « Créer un code de sauvegarde » copie un texte (il commence par `EXPLO1:`) que le parent garde où il veut : ses notes, un e-mail à lui-même. Il contient tout ce que l'appli retient : profils, code parent, progression, missions, révisions, veillée, jeux, temps d'écran.
- **Restaurer :** « Restaurer », coller le code, confirmer : tout ce qui est sur l'appareil est remplacé, et l'appli repart de « Qui joue ? ».
- **Rappel doux :** la carte dit quand le dernier code a été créé, en orange s'il n'y en a pas, ou s'il a plus de 30 jours.
- **Plus tard :** un compte parent en ligne (synchronisation entre appareils) demandera un serveur et une déclaration CNIL.
- Code : `lib/models/sauvegarde.dart`, `lib/screens/parents/sauvegarde.dart` ; tests : `test/sauvegarde_test.dart`.

**Plus riche et plus difficile (8 décembre 2026).** Chaque leçon a 2 questions de révision en plus (210 en tout), tirées seulement de son histoire : une de difficulté 2 (un détail), une de difficulté 3 (souvent « vrai ou faux », sur un piège). Une leçon à revoir reprend sa question ; une leçon déjà revue passe à la difficulté 2, puis 3. Les réponses sont toujours mélangées. Chaque séance finit par un **bonus**, à tour de rôle :
- **« Écoute et retrouve »** : un verset récité d'une sourate apprise ; de quelle sourate vient-il ? (3 sourates proposées ; quand l'enfant en connaît 6, le verset peut venir du milieu de la sourate.)
- **« Remets dans l'ordre »** : 3 moments vécus d'un même récit de la frise (4 quand l'enfant en a vécu 6), à toucher du premier au dernier.
Tout est en voix : les questions, les réponses, « Vrai » et « Faux », les noms des sourates, les moments de la frise.

## Les trésors (8 décembre 2026)

Décidé avec le porteur du projet : **36 trésors**, chacun avec un **nom arabe et sa traduction française** (`assets/tresors.json`, à valider par le comité). Ils ne récompensent jamais la vitesse, et rien ne se perd : les jours et les révisions se comptent **au total**, jamais en série.

- **Cinq familles :**
  - *Découvrir l'appli* (10) : chaque trésor fait découvrir un coin de l'appli (la veillée, Papi, la halte du soir وَقْفَةُ الْمَسَاءِ, la frise, revoir une leçon, l'arbre, le coin des jeux رُكْنُ الْأَلْعَابِ, « Je me souviens », une sourate écoutée en entier) ; « J'y vais » y emmène.
  - *Les actes, dans la vraie vie* (8) : les missions validées par le parent (1, 5, 20, 50 : jusqu'à رَوْضَةُ الْخَيْرِ, le jardin fleuri du bien), le bon caractère, la pratique, l'intention choisie 5 fois, 7 veillées finies par l'invocation du coucher.
  - *Apprendre* (10) : les cinq chapitres (dont الْفَسِيلَةُ, le jeune arbre), toutes les lettres, 5 sourates, les deux récits de la frise vécus en entier, 5 leçons bien ancrées par la révision.
  - *Les rendez-vous* (5) : venir 3, 10, 30 et 100 jours (pas forcément de suite), 20 révisions (الْقَلِيلُ الدَّائِمُ, peu mais toujours).
  - *Les jeux de l'esprit* (3) : une pause-jeu gagnée, toutes les pauses d'un chapitre, le niveau 5 dans un jeu.
- **Écran « Mes trésors »** (`/tresors`) : les trésors trouvés en couleur, les autres en ombre. Toucher un trésor : son nom, comment le trouver, la voix, « J'y vais » ou « Mon préféré ». On y va depuis l'accueil (le bouton doré, qui montre le trésor préféré) et depuis l'arbre.
- **Annonce :** un trésor trouvé est annoncé sur l'accueil, un à la fois, avec la voix (« Tu as trouvé un trésor : … »), jamais pendant une leçon.
- **Rétroactif :** un enfant qui avait déjà avancé reçoit les trésors qu'il mérite.
- **Espace parents :** la carte « Ses trésors » (combien, et les 3 derniers).
- **Voix :** `tools/voix/questions.py` (`questions/tresor-<id>.mp3` et `tresor-<id>-comment.mp3`, servies par R2).
- Code : `lib/models/tresors.dart` (règles, enregistrement par profil), `lib/widgets/tresors_ui.dart` (icônes, annonce, écrans ouverts qui comptent), `lib/screens/tresors_screen.dart` ; tests : `test/tresors_test.dart`.
- **Point pour le comité :** les noms arabes, et l'esprit (on apprend pour Allah, pas pour un trésor : aucune promesse de récompense divine).

## Les ateliers d'arabe (9 décembre 2026)

Avec l'agent Enseignant d'arabe (`agents/enseignant-arabe.md`, programme : `docs/arabe/programme.md`).

- **Sur le chemin :** après chaque leçon d'arabe, un **atelier** (icône abc) : 7 exercices courts, tout en voix, sur les lettres déjà vues. Réussi avec 5 bonnes réponses ; sinon « Presque ! On recommence ? », avec d'autres exercices. Jamais de note.
- **Les exercices :** écouter et toucher la lettre, écouter et toucher la syllabe, les lettres jumelles, lire une syllabe, quel mot commence par…, où est la lettre dans le mot, l'ordre de l'alphabet, le sens d'un mot, lire un mot.
- **L'alphabet plus vite :** les leçons d'arabe sont déplacées plus tôt (les voyelles au niveau 1, l'alphabet fini au niveau 3). Une leçon ou un atelier ajouté derrière un enfant qui a déjà avancé reste ouvert, sans le bloquer.
- **La révision lettre par lettre :** chaque lettre a sa fiche ; une erreur la fait revenir le lendemain. « Je me souviens » a un troisième bonus, à tour de rôle : « Écoute et touche la lettre ».
- Code : `lib/models/atelier.dart`, `lib/screens/atelier_screen.dart`, `lib/widgets/question_choix.dart` (la question à choix, commune avec « Je me souviens ») ; contenu : `assets/arabe/` ; voix : `tools/voix/arabe.py` ; tests : `test/atelier_test.dart`.

