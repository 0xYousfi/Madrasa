import 'package:flutter/material.dart';

import 'screens/ablutions_game_screen.dart';
import 'screens/home_screen.dart';
import 'screens/lesson_screen.dart';
import 'screens/parents_screen.dart';
import 'theme.dart';

void main() {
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
