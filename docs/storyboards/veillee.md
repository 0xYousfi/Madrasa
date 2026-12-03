# Storyboard : La veillée des Explorateurs (Histoire du soir)

**Durée :** 3 à 5 minutes · **Couleurs :** nuit (`#16213E`), lanterne (`#F4E3A1`)

**Intention de mise en scène :** Un rituel, pas un contenu de plus. Le même décor chaque soir (un campement de nuit, une tente, une lanterne, la lune), la même fin chaque soir (l'invocation du coucher, puis « Bonne nuit »). Entre les deux, une veillée différente chaque soir, à tour de rôle. Pas de question, pas de nouvelle étape, pas de lecture automatique de la suite. L'écran se termine presque noir, puis l'appli revient seule à la carte au bout de 12 secondes.

## Les veillées (à tour de rôle, une par soir)

| Veillée | Ce qu'on y fait | Contenu |
| --- | --- | --- |
| L'histoire du soir | Une histoire écrite pour la nuit, lue par la voix, une différente à chaque fois | `assets/histoires_soir.json` (5 histoires, brouillon) |
| Le Coran du soir | Une petite sourate ou quelques versets d'une grande sourate, à tour de rôle, avec la récitation, la traduction officielle et le message | `assets/coran_du_soir.json` (22 soirs, brouillon) ; vérification : `docs/verification/coran-du-soir.md` |
| Le petit bilan | Trois questions à vivre avec le parent, l'écran posé | Cadre (sans source) |
| Les invocations du coucher | Les trois dernières sourates dans les mains ; Ayat al-Kursi | À vérifier (voir `docs/verification/veillee.md`) |

« Les étoiles » a été retirée par le porteur du projet (3 décembre 2026), ainsi que « L'histoire racontée », qui rejouait une leçon déjà apprise ; elle est remplacée par « L'histoire du soir » (`docs/histoires-du-soir/propositions.md`).

## La fin, chaque soir

1. « Avant de dormir » : *Bismika Allahumma amoutou wa ahya*, avec son sens en français.
2. Le bouton « Bonne nuit » : écran presque noir, la lune, « Bonne nuit, [prénom] ! ».

## Points à vérifier
- [ ] **Agent Sources, puis comité :** les trois invocations et leurs hadiths (`docs/verification/veillee.md`).
- [ ] **Comité :** le sens en français de l'invocation du coucher.
- [ ] **Voix :** *Bismika Allahumma amoutou wa ahya* à enregistrer (`bismika_allahumma`).
- [ ] **Audio :** la récitation d'Ayat al-Kursi (2:255) n'est pas encore dans l'appli ; seul le texte s'affiche.
