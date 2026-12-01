import 'package:flutter/material.dart';

import 'screens/ablutions_game_screen.dart';
import 'screens/home_screen.dart';
import 'screens/lesson_screen.dart';
import 'screens/parents_screen.dart';
import 'screens/challenge_screen.dart';
import 'screens/universe_map_screen.dart';
import 'models/progress.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await progressStore.load();
  runApp(const ExplorateursApp());
}

class ExplorateursApp extends StatelessWidget {
  const ExplorateursApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Les Explorateurs',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      initialRoute: '/',
      routes: {
        '/': (_) => const HomeScreen(),
        '/lecon': (context) => LessonScreen(
              lessonId: ModalRoute.of(context)?.settings.arguments as String? ??
                  'bon-caractere-03-verite',
            ),
        '/univers': (context) => UniverseMapScreen(
              universeId: ModalRoute.of(context)?.settings.arguments as String? ?? 'sira',
            ),
        '/bibliotheque': (_) => const LibraryScreen(),
        '/defi': (context) => ChallengeScreen(
              levelId: ModalRoute.of(context)?.settings.arguments as String? ?? 'graine',
            ),
        '/jeu': (_) => const AblutionsGameScreen(),
        '/parents': (_) => const ParentsScreen(),
      },
      // Sur un grand écran (ordinateur), on garde la largeur d'une tablette.
      builder: (context, child) {
        return ColoredBox(
          color: const Color(0xFFE6EDE8),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: child,
            ),
          ),
        );
      },
    );
  }
}
