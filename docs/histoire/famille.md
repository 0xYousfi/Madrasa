# La famille de l'enfant : la bible de l'histoire

Décidé le 4 décembre 2026 avec le porteur du projet, préparé avec les agents Scénario, Pédagogue et Réalisateur.

Le chemin raconte **l'histoire de l'enfant qui grandit, avec sa famille**. Les personnages inventés (Adam, Nour, Sami…) laissent la place à l'enfant lui-même et à une petite famille qui revient dans toutes les leçons et les histoires du soir. Moins de personnages, donc moins de distraction : l'enfant se reconnaît, et le parent aussi.

## Les personnages

| Qui | Son rôle | Où on l'entend |
| --- | --- | --- |
| **Toi**, l'enfant | Le héros. La voix lui dit « tu ». Son prénom s'affiche à l'écran (profil), jamais dit par la voix enregistrée. Dans les vidéos, la caméra voit ce qu'il voit : on ne le dessine pas (tout au plus ses mains, vues de ses yeux, quand le geste compte : se laver les mains, tracer une lettre). | Toutes les situations |
| **Maman** | Le quotidien : la maison, les repas, les questions, la tendresse. | Situations, missions |
| **Papa** | Le quotidien : la mosquée, les sorties, les responsabilités confiées. | Situations, missions |
| **Papi** | Le conteur. C'est lui qui raconte les histoires des prophètes, le soir et parfois dans les leçons. | Histoires du soir, passages « Papi raconte » |
| **Mamie** | De temps en temps : une visite, un repas, une invocation apprise. Pas de rôle fixe. | Quelques situations |

Personne d'autre ne revient. Les autres enfants (à l'école, au parc) restent **sans prénom** : « un nouveau dans ta classe », « une petite fille au parc ».

Les mots « Maman », « Papa », « Papi » et « Mamie » sont fixes : une seule voix enregistrée, pas de variantes.

## Les règles

1. **La famille reste hors champ.** Comme pour les prophètes et les compagnons : aucun visage, aucune silhouette, aucune main. On voit les objets de la famille (le tablier de Maman, les clés de Papa, le fauteuil et le livre de Papi, la théière de Mamie) et on entend ce qu'ils disent.
2. **Un parent à la fois.** Les situations mettent en scène Maman **ou** Papa, rarement les deux ensemble. Certains enfants ont perdu un parent ou vivent avec un seul : aucune leçon ne doit dépendre de la présence des deux.
3. **Les parents sont des modèles imparfaits et tendres.** Ils posent des questions, se trompent parfois, demandent pardon, rient. Jamais de parent qui gronde durement ou qui fait peur.
4. **Papi raconte, mais ne change rien.** Ce qu'il raconte des prophètes et du Prophète ﷺ suit exactement les sources : c'est le « fond ». Seules ses phrases d'accueil sont libres (« Viens t'asseoir près de moi… »). Papi ne prête jamais de pensée ni de parole au Prophète ﷺ sans texte.
5. **« Tu », sans accord.** L'enfant peut être une fille ou un garçon. On écrit avec des verbes, pas avec des adjectifs accordés : « Tu restes seul » devient « Personne ne joue avec toi » ; « Tu es content » devient « Ton cœur sourit ».
6. **Le prénom de l'enfant** apparaît à l'écran seulement. Dans le texte d'une leçon, on écrit `{enfant}`, **toujours en apostrophe suivie d'une virgule** (« {enfant}, tu dessines ta maison. ») : l'appli met le prénom du profil, ou « Toi » s'il n'y en a pas, et la phrase reste juste. La voix des vidéos dit la même phrase sans le prénom. Un test vérifie la virgule (`test/famille_test.dart`).
7. **La famille grandit avec l'enfant.** Au niveau 1, Maman et Papa font avec lui. Au niveau 3, ils lui confient des choses (un secret, une responsabilité). Au niveau 5, c'est l'enfant qui aide sa famille et les autres.
8. **Toujours la règle de trois** (voir `agents/scenario.md`) : au plus trois personnes nommées dans une histoire, en comptant la famille.

## Le fil de l'histoire, niveau par niveau

| Niveau | Ce qui se passe dans la famille | Ce que Papi raconte le soir |
| --- | --- | --- |
| 1 · La graine | Tu découvres le monde à la maison : le repas, le dessin, la toilette, dire salam. | La création, Adam, la naissance du Prophète ﷺ, Halima |
| 2 · La pousse | Tu aides à la maison, tu apprends les ablutions avec Papa, la vérité avec Maman. | Nouh, Ibrahim, l'orphelin, le berger, al-Amin |
| 3 · Le jeune arbre | On te fait confiance : un secret, l'appel à la prière, être juste entre amis. | La Kaaba, Youssouf, Khadija, la Pierre noire, Hira |
| 4 · L'arbre en fleurs | Tu apprends la patience et le pardon : le Ramadan en famille, la colère, les moqueries. | Youssouf pardonne, Ayyoub, Moussa, Taïf |
| 5 · L'arbre qui donne des fruits | Tu fais grandir le bien : les voisins, les animaux, l'aide aux pauvres avec Mamie. | La huppe de Souleymane, Younous, les oiseaux d'Issa, Souraqa, le tronc de Médine, les portes de La Mecque, Abou Bakr |

## Ce qui change pour chaque agent

- **Scénario :** la situation met en scène « tu » et un membre de la famille. Plus de prénoms inventés. Les règles ci-dessus s'ajoutent aux siennes.
- **Sources :** les paroles de Papi sur les prophètes sont du « fond » : elles se vérifient comme le reste.
- **Pédagogue :** nouveau point éliminatoire : une leçon qui suppose que l'enfant a ses deux parents à la maison, ou un adjectif accordé au masculin ou au féminin pour l'enfant.
- **Réalisateur :** la famille se montre par ses objets et sa voix. Le décor de la maison est le même d'une vidéo à l'autre (la cuisine, le salon, le fauteuil de Papi), pour que l'enfant s'y retrouve.

## Le pilote (4 décembre 2026)

Avant de tout réécrire, trois leçons du niveau 1 passent à la famille. Le fond (Coran, hadith) ne change pas ; seuls le cadre, la question et les retours changent.

| Leçon | Avant | Avec la famille |
| --- | --- | --- |
| `croire-allah-createur` | Adam dessine papa, maman, Nour et lui | Tu dessines ta maison, le soleil, un arbre. « Le soleil, les arbres, ta famille : c'est Allah qui les a créés. » Phrase à retenir : **Allah m'a donné la vie : Al-hamdu lillah !** (sans accord). |
| `pratique-invocation-repas` | Adam pioche les frites, Nour rit, papa sourit | Tu pioches les frites, même devant Papa. Papa sourit : « Je connais une histoire… » (on voit sa tasse, pas lui). |
| `coran-adam` | Nour renverse son jus et se cache | Tu renverses ton jus et tu te caches. **Le soir, Papi s'assoit près de toi et raconte** (son fauteuil, son livre, la lampe). Maman te fait un câlin dans le bon retour. |

Les trois vidéos sont refaites sans aucun personnage dessiné (`tools/videos/v_famille.py`) : la feuille et le crayon, la tasse de Papa, le fauteuil de Papi, le torchon qui efface la tache. Les autres plans sont repris tels quels.

**Points pour le comité et le porteur du projet**

- Le titre de l'étape devient « Allah, mon Créateur » (décidé le 4 décembre 2026) : l'enfant parle, sans accord.
- « Allah t'a donné la vie » remplace « Allah t'a créé » pour éviter l'accord ; le sens reste celui des versets cités (Allah est le Créateur, Il donne la vie).
- Après le test du pilote : étendre la famille aux autres leçons du niveau 1, puis aux histoires du soir racontées par Papi.

## Le niveau 1 en famille (4 décembre 2026)

Les 18 leçons de La graine sont passées à la famille : l'enfant est le héros (« tu »), avec Papa (le plus souvent), Maman, Papi qui lit le Coran et Mamie (la lettre, le gâteau). Les autres enfants n'ont plus de prénom (« un copain », « un autre enfant »). Le fond des leçons n'a pas changé.

- **Vidéos :** les 15 autres vidéos sont refaites avec `tools/videos/v_famille_auto.py` : mêmes plans, sans personnage dessiné, nouvelles voix et nouvelles questions.
- **Papi raconte :** quatre histoires du soir pour les épisodes du niveau 1 (au tout début, Adam, le bébé né un lundi, chez Halima), vérifiées dans `docs/verification/histoires-du-soir.md`.
- **Test :** `test/famille_test.dart` vérifie qu'aucune leçon du niveau 1 n'a plus d'enfant inventé.

## Le niveau 2 en famille (5 décembre 2026)

Les 18 leçons de La pousse sont passées à la famille. Plus de grand frère ni de petite sœur : l'enfant réel n'en a peut-être pas. Ils sont remplacés par un cousin, ou le gâteau gardé pour Papa. Les phrases à retenir n'ont pas d'accord non plus : « Même fâché » est devenu « Même en colère, je parle avec douceur ».

- **Vidéos :** 15 vidéos refaites (`v_famille_auto.py`, et `orphelin.py` pour l'orphelin). Exception assumée : dans « L'orphelin », **le nouveau** reste dessiné, car il est le sujet de la scène ; c'est l'enfant qui regarde (« tu ») qui n'est plus dessiné, la caméra s'approche du banc à sa place. Les mains qui comptent les piliers restent (le geste compte).
- **Sans vidéo :** `bon-caractere-03-verite`, `pratique-01-pourquoi-ablutions` et `sira-04-al-amin` n'ont que le texte, réécrit.
- **Papi raconte :** cinq histoires (le grand bateau de Nouh, Ibrahim regarde les étoiles, le petit garçon et son grand-père, le premier travail du Prophète ﷺ, celui à qui on peut tout confier).

## Le niveau 3 en famille (5 décembre 2026)

Les 21 leçons du Jeune arbre sont passées à la famille : on fait confiance à l'enfant (le porte-monnaie de Mamie, le secret d'une copine, le garage avec Papa, le Coran de Papi). Les autres enfants n'ont plus de prénom (« ta copine », « un camarade », « tes cousines »). La phrase des gestes de la prière perd ses accords : « Je me lève, je m'incline, je me prosterne : je prie comme le Prophète ﷺ ».

- **Vidéos :** les 21 vidéos refaites sans personnage (`v_famille_auto.py`).
- **Papi raconte :** cinq histoires (le puits de Zamzam et la maison d'Allah, Youssouf et la belle patience, Khadija et le voyage au Cham, le tissu qui a ramené la paix, la nuit où le Coran a commencé). Avec les niveaux 1 et 2, Papi a 14 histoires, une par épisode vécu sur le chemin.
- **Test :** `test/famille_test.dart` vérifie maintenant toutes les leçons des niveaux 1 à 3.

## Niveau 4 : L'arbre en fleurs (7 décembre 2026)

Les 24 leçons de L'arbre en fleurs sont écrites directement en famille : Maman et la nuit de fièvre, Papa et l'horloge de l'iftar, Mamie et sa surprise, Papa qui emmène à la mosquée le vendredi. Les situations sont relues pour qu'aucun accord ne trahisse le genre de l'enfant (« tu as l'impression d'être minuscule », « un copain te bouscule »).

- **Papi raconte :** six histoires (la chemise de Youssouf, Ayyoub et la pluie d'or, le petit panier sur le fleuve, Bilal et le mot Ahad, le parchemin et les termites, les raisins de 'Addas). Papi a maintenant 20 histoires.
