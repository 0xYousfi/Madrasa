# Les Explorateurs

Application éducative pour les enfants de 6-7 ans : les bonnes bases humaines et religieuses de l'islam, à travers des situations concrètes du quotidien.

Cette première version reprend la maquette : 4 écrans reliés entre eux.

| Écran | Fichier | Ce qu'il fait |
| --- | --- | --- |
| Accueil de l'enfant | `lib/screens/home_screen.dart` | Arbre des bonnes actions, mission du jour, 5 univers |
| Leçon « Dire la vérité » | `lib/screens/lesson_screen.dart` | Scène sans visage, lien avec al-Amin, question à deux choix |
| Mini-jeu des ablutions | `lib/screens/ablutions_game_screen.dart` | Toucher les 7 étapes dans le bon ordre |
| Espace parents | `lib/screens/parents_screen.dart` | Valider la mission, progression, source de la leçon |

## Règles de contenu

- Aucun visage des prophètes, des compagnons ni des personnes pieuses.
- Chaque leçon cite sa source et est validée par le comité avant publication.
- L'ordre des ablutions du mini-jeu est une version simplifiée, à faire valider.

## Technique

- Flutter (un seul code pour iOS, Android et le web).
- La version web est construite et publiée automatiquement à chaque modification de la branche `main` (voir `.github/workflows/web.yml`).

Pour lancer l'appli sur un ordinateur avec Flutter installé :

```
flutter create --project-name explorateurs --platforms=web,android,ios .
flutter pub get
flutter run -d chrome
```
