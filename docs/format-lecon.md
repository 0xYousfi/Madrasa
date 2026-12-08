# Format d'une leçon

Chaque leçon est un fichier `.json` dans `assets/lessons/`. L'appli affiche automatiquement toute leçon listée dans `assets/lessons/index.json` : ajouter une leçon, c'est ajouter un fichier et une ligne dans l'index, sans toucher au code.

Chaque leçon doit aussi avoir sa place sur le **chemin unique** de l'enfant, dans `assets/path.json` (voir `docs/chemin.md`). Ce fichier liste les niveaux (la graine, la pousse…) et leurs étapes dans l'ordre, chacune avec son `universe`. Une étape avec `"lesson": "<id>"` s'ouvre, une étape avec `"game"` ouvre un mini-jeu, et une étape avec seulement un `title` s'affiche « bientôt ». Le défi de fin de niveau est créé automatiquement : 8 questions au plus, tirées des leçons du niveau, au moins une par univers.

Le test `test/lessons_test.dart` vérifie chaque fichier (champs obligatoires, une seule bonne réponse, au moins une source…). Le test `test/journey_test.dart` vérifie que chaque leçon est placée une seule fois, dans le bon univers. Lancez `flutter test` après chaque nouvelle leçon.

## Structure d'une leçon

Une leçon suit toujours le même chemin : **une situation du quotidien → l'histoire qui y répond → une question → une mission dans la vraie vie**.

| Champ | Obligatoire | Description |
| --- | --- | --- |
| `id` | oui | Identifiant unique, en minuscules avec des tirets : `<univers>-<sujet>` (ex. `sira-naissance`). Le même que le nom du fichier, sans `.json`. |
| `universe` | oui | L'univers : `bon_caractere`, `sira`, `coran` (Coran et prophètes), `pratique`, `croire`, `creation` ou `arabe`. |
| `order` | oui | Position de l'étape dans son univers, en suivant le chemin (`assets/path.json`) : 1, 2, 3… |
| `age_group` | oui | Tranche d'âge : `3-5`, `6-7` ou `8-10`. |
| `title` | oui | Titre court, affiché en haut de l'écran. |
| `value.name` | oui | La valeur travaillée, par son nom (ex. `Sidq`, `Rahma`, `Amana`). |
| `value.meaning` | oui | Son sens en quelques mots simples (ex. « dire la vérité »). |
| `status` | oui | `brouillon` tant que le comité n'a pas relu, puis `validee`. |
| `validated_by` | non | Nom de la personne qui a validé (obligatoire si `status` est `validee`). |
| `situation.text` | oui | La situation du quotidien, en 1 à 3 phrases simples. |
| `situation.illustration` | oui | Nom de l'illustration (ex. `vase_casse`). Un nom inconnu affiche une illustration provisoire. |
| `situation.illustration_alt` | oui | Description de l'image pour l'accessibilité. |
| `story` | oui | L'histoire ou l'enseignement qui répond à la situation. `**mot**` met un mot en gras. |
| `sources` | oui | Au moins une source : `type` (`coran`, `hadith`, `sira`, `autre`), `reference`, et une `note` facultative. |
| `question.prompt` | oui | La question posée à l'enfant. |
| `question.choices` | oui | 2 à 4 choix. Chacun a `text`, `correct` (vrai ou faux) et `feedback`. **Exactement un** choix correct. |
| `revision` | non | Les questions de révision (« Je me souviens »), **tirées uniquement de l'histoire et des sources de la leçon**. Chacune a `type` (`choix` ou `vrai_faux`), `difficulte` (2 : un peu plus difficile que la question ; 3 : difficile) et `prompt`. Un `choix` a des `choices` comme la question ; un `vrai_faux` a `vrai` (vrai ou faux) et un `feedback` qui explique dans les deux cas. Une leçon à revoir reprend sa question ; une leçon déjà revue passe à la difficulté 2, puis 3. Voix : `tools/voix/questions.py`. |
| `mission` | oui | L'action concrète à faire dans la vraie vie. |
| `parent_tip` | oui | Une idée pour que le parent prolonge la discussion. |
| `video` | non | Vidéo de la leçon, à la place de l'illustration : `web/videos/<video>.mp4` et son image `web/videos/<video>.jpg` (voir `tools/videos/LISEZMOI.md`). |
| `surah` | non | Leçons de Coran : numéro de la sourate (ex. `112`). L'appli affiche alors la sourate en arabe, et chaque verset se touche pour l'écouter. Le texte vient de `assets/quran/<numéro>.json` (voir `docs/coran-texte-et-audio.md`). |

## Règles de contenu

- Aucun visage ni aucune description physique des prophètes, des compagnons ou des personnes pieuses.
- Phrases courtes, vocabulaire d'un enfant de l'âge visé : 15 mots maximum par phrase pour les 6-7 ans (vérifié par le test).
- Pas de sujet qui fait peur (enfer, châtiments détaillés).
- Chaque leçon cite ses sources, et reste en `brouillon` jusqu'à la relecture du comité.

## Fiches de relecture

Après avoir ajouté ou modifié une leçon, lancez `python3 tools/fiches.py` : la fiche de relecture du comité (`docs/relecture/<id>.md`) est créée ou son texte est mis à jour.

## Exemple

Voir `assets/lessons/bon-caractere-03-verite.json`.
