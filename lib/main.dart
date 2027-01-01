import 'package:flutter/material.dart';

import 'app_state.dart';
import 'screens/frise_screen.dart';
import 'screens/ablutions_game_screen.dart';
import 'screens/add_profile_screen.dart';
import 'screens/atelier_screen.dart';
import 'screens/bedtime_screen.dart';
import 'screens/home_screen.dart';
import 'screens/lesson_screen.dart';
import 'screens/papi_screen.dart';
import 'screens/parents_screen.dart';
import 'screens/challenge_screen.dart';
import 'screens/games/catch_game_screen.dart';
import 'screens/games/cube_game_screen.dart';
import 'screens/games/echo_game_screen.dart';
import 'screens/games/games_room_screen.dart';
import 'screens/games/maze_game_screen.dart';
import 'screens/games/lanterne_game_screen.dart';
import 'screens/games/memory_game_screen.dart';
import 'screens/games/tower_game_screen.dart';
import 'screens/profiles_screen.dart';
import 'screens/revision_screen.dart';
import 'screens/tresors_screen.dart';
import 'screens/tree_screen.dart';
import 'screens/universe_map_screen.dart';
import 'models/journey.dart';
import 'models/lesson.dart';
import 'models/profiles.dart';
import 'models/progress.dart';
import 'models/screen_time.dart';
import 'models/tresors.dart';
import 'widgets/journey_map.dart';
import 'widgets/screen_time_pause.dart';
import 'widgets/tresors_ui.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await profileStore.load();
  await progressStore.load(profileId: profileStore.active?.id);
  await screenTime.load();
  // Sur le web, un rechargement rouvre la page en cours (#/carte…) sans repasser par
  // « Qui joue ? » : l'enfant actif reprend tout de suite son temps d'écran du jour.
  // Si l'appli s'ouvre sur « Qui joue ? », cet écran remet « personne » (profiles_screen.dart).
  screenTime.useProfile(profileStore.active?.id);
  appState.childName = profileStore.active?.name ?? '';
  screenTime.start();
  // Les trésors se gagnent en avançant (models/tresors.dart).
  tresors.brancher();
  // Préchargement, sans attendre : les leçons et le chemin sont prêts quand l'enfant touche une étape.
  LessonRepository.all();
  JourneyRepository.levels();
  runApp(const ExplorateursApp());
}

final _navigatorKey = GlobalKey<NavigatorState>();

class ExplorateursApp extends StatelessWidget {
  const ExplorateursApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
      navigatorObservers: [TresorsObserver()],
      title: 'Les Explorateurs',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      initialRoute: '/',
      routes: appRoutes(),
      // Sur un grand écran (ordinateur), on garde la largeur d'une tablette.
      builder: (context, child) {
        return ColoredBox(
          color: const Color(0xFFE6EDE8),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              // La pause du temps d'écran se pose au-dessus de tous les écrans.
              // Les trésors trouvés s'annoncent au-dessus de tous les écrans (widgets/tresors_ui.dart).
              child: TresorAnnonceur(
                navigatorKey: _navigatorKey,
                child: ListenableBuilder(
                listenable: screenTime,
                builder: (context, _) => Stack(
                  children: [
                    if (child != null) child,
                    if (screenTime.limitReached)
                      Positioned.fill(child: ScreenTimePause(navigatorKey: _navigatorKey)),
                  ],
                ),
              ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Les écrans de l'appli, par adresse.
/// Sur le web, l'adresse (#/lecon…) survit au rechargement, mais pas l'argument : sans lui,
/// /lecon, /atelier et /defi reviennent à la carte au lieu d'ouvrir une autre leçon.
Map<String, WidgetBuilder> appRoutes() => {
      '/': (_) => const ProfilesScreen(),
      '/carte': (_) => const HomeScreen(),
      '/arbre': (_) => const TreeScreen(),
      '/soir': (_) => const BedtimeScreen(),
      '/profil/nouveau': (_) => const AddProfileScreen(),
      '/lecon': (context) {
        final a = ModalRoute.of(context)?.settings.arguments;
        if (a is Review) return LessonScreen(lessonId: a.id, review: true, porte: false);
        if (a is String) return LessonScreen(lessonId: a, review: false, porte: true);
        return const RetourCarte();
      },
      '/univers': (context) => UniverseMapScreen(
            universeId: ModalRoute.of(context)?.settings.arguments as String? ?? 'sira',
          ),
      '/bibliotheque': (_) => const LibraryScreen(),
      '/frise': (_) => const FriseScreen(),
      '/papi': (_) => const PapiScreen(),
      '/revision': (_) => const RevisionScreen(),
      '/tresors': (_) => const TresorsScreen(),
      '/atelier': (context) {
        final a = ModalRoute.of(context)?.settings.arguments;
        return a is String ? AtelierScreen(atelierId: a) : const RetourCarte();
      },
      '/defi': (context) {
        final a = ModalRoute.of(context)?.settings.arguments;
        return a is String ? ChallengeScreen(levelId: a) : const RetourCarte();
      },
      '/jeu': (_) => const AblutionsGameScreen(),
      '/parents': (_) => const ParentsScreen(),
      '/jeux': (_) => const GamesRoomScreen(),
      '/jeux/paires': (_) => const MemoryGameScreen(),
      '/jeux/lanterne': (_) => const LanterneGameScreen(),
      '/jeux/echo': (_) => const EchoGameScreen(),
      '/jeux/dattes': (_) => const CatchGameScreen(),
      '/jeux/cubes': (_) => const TowerGameScreen(),
      '/jeux/cube': (_) => const CubeGameScreen(),
      '/jeux/labyrinthe': (_) => const MazeGameScreen(),
    };

/// Une page rechargée sans son argument : on remplace tout de suite l'écran par la carte.
class RetourCarte extends StatefulWidget {
  const RetourCarte({super.key});

  @override
  State<RetourCarte> createState() => _RetourCarteState();
}

class _RetourCarteState extends State<RetourCarte> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pushReplacementNamed('/carte');
    });
  }

  @override
  Widget build(BuildContext context) => const Scaffold(body: SizedBox.shrink());
}
