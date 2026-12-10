import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:explorateurs/main.dart' show appRoutes;
import 'package:explorateurs/models/game_stats.dart';
import 'package:explorateurs/models/progress.dart';
import 'package:explorateurs/models/screen_time.dart';
import 'package:explorateurs/screens/games/catch_game_screen.dart';
import 'package:explorateurs/screens/games/maze_game_screen.dart';
import 'package:explorateurs/screens/games/memory_game_screen.dart';
import 'package:explorateurs/screens/profiles_screen.dart';
import 'package:explorateurs/widgets/three_d.dart';

// Corrections de la recette du 10 décembre 2026 (étape 1, lot « code »).
void main() {
  group('les paires', () {
    test('tous les dessins d\'une partie sont différents, aux 12 niveaux', () {
      for (final e in memoryLevels.entries) {
        final d = memoryDesigns(e.value.pairs, close: e.value.close);
        expect(d.length, e.value.pairs);
        expect(d.toSet().length, e.value.pairs, reason: 'niveau ${e.key}');
      }
      // Au-delà du programme aussi : 12 paires en mode normal, 16 en couleurs proches.
      expect(memoryDesigns(12, close: false).toSet().length, 12);
      expect(memoryDesigns(16, close: true).toSet().length, 16);
    });

    testWidgets('une partie finie ne se compte qu\'une fois, même si l\'enfant touche encore', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.runAsync(() => progressStore.load(profileId: 'paires-une-fois'));
      await tester.pumpWidget(const MaterialApp(home: MemoryGameScreen()));
      final avant = gameStats.playedOf('paires');
      // L'enfant touche sans réfléchir les deux premières cartes cachées, encore et encore,
      // y compris pendant les 700 ms qui précèdent l'écran de fin.
      for (var i = 0; i < 40; i++) {
        final cachees = find.bySemanticsLabel('Carte cachée');
        if (cachees.evaluate().length < 2) break;
        await tester.tap(cachees.at(0), warnIfMissed: false);
        await tester.pump(const Duration(milliseconds: 100));
        final encore = find.bySemanticsLabel('Carte cachée');
        if (encore.evaluate().isEmpty) break;
        await tester.tap(encore.at(0), warnIfMissed: false);
        await tester.pump(const Duration(milliseconds: 950));
      }
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      expect(gameStats.playedOf('paires') - avant, 1);
      expect(find.text('Essais : 9 sur 8'), findsNothing);
    });
  });

  group('attrape les dattes', () {
    test('l\'objectif est 80 % des dattes du niveau', () {
      expect(catchGoal(1), (dates: 13, goal: 11));
      expect(catchGoal(12), (dates: 6, goal: 5));
      for (var l = 1; l <= 12; l++) {
        final g = catchGoal(l);
        expect(g.goal, (g.dates * 0.8).ceil(), reason: 'niveau $l');
        expect(g.goal <= g.dates, isTrue);
      }
    });

    testWidgets('l\'accueil annonce l\'objectif réel, pas « 8 sur 10 »', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.runAsync(() => progressStore.load(profileId: 'dattes-objectif'));
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const MaterialApp(home: CatchGameScreen()));
      final g = catchGoal(gameStats.levelFor('dattes', null));
      expect(find.textContaining('attrape au moins ${g.goal} dattes sur ${g.dates}.'), findsOneWidget);
      expect(find.textContaining('8 sur 10'), findsNothing);
    });
  });

  group('le labyrinthe tient dans l\'écran, perspective comprise', () {
    // Téléphone 390×844 : environ 390×500 pour le plateau. iPad : l'appli garde 520 de large.
    const ecrans = [Size(390, 500), Size(390, 380), Size(520, 800), Size(520, 600)];
    for (final taille in ecrans) {
      test('${taille.width.round()}×${taille.height.round()}', () {
        for (final n in [4, 5, 6, 7, 8, 9, 10]) {
          final cam = boardCamera(n, taille);
          final half = n / 2 + 0.15;
          // Tous les coins (sol et haut des blocs), à plat et pendant la glissade.
          for (final (tx, ty) in const [(0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)]) {
            for (final lean in const [0.0, 0.02, 0.04, 0.06, 0.08]) {
              for (final x in [-half, half]) {
                for (final y in const [0.0, 0.7]) {
                  for (final z in [-half, half]) {
                    final o = cam.project(V3(x, y, z).rotY(-tx * lean).rotX(-0.95 + ty * lean));
                    expect(o.dx >= 0 && o.dx <= taille.width, isTrue, reason: 'n=$n : x=${o.dx}');
                    expect(o.dy >= 0 && o.dy <= taille.height, isTrue, reason: 'n=$n : y=${o.dy}');
                  }
                }
              }
            }
          }
        }
        // Le plateau reste grand : la largeur est presque toute utilisée.
        final cam = boardCamera(8, taille);
        final gauche = cam.project(V3(-4.15, 0, -4.15).rotX(-0.95)).dx;
        expect(gauche, lessThan(taille.width * 0.12));
      });
    }
  });

  group('le web au rechargement', () {
    for (final adresse in ['/lecon', '/atelier', '/defi']) {
      testWidgets('$adresse sans argument revient à la carte', (tester) async {
        await tester.pumpWidget(MaterialApp(
          initialRoute: adresse,
          routes: {
            ...appRoutes(),
            '/': (_) => const Text('Qui joue ?'),
            '/carte': (_) => const Text('La carte'),
          },
        ));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.text('La carte'), findsOneWidget);
      });
    }

    testWidgets('le temps d\'écran continue après un rechargement de #/carte', (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      screenTime.useProfile('recharge-carte');
      await tester.pumpWidget(MaterialApp(
        initialRoute: '/carte',
        routes: {
          '/': (_) => const ProfilesScreen(),
          '/carte': (_) => const Text('La carte'),
        },
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final avant = screenTime.usedMinutes;
      screenTime.addSeconds(60);
      expect(screenTime.usedMinutes, avant + 1, reason: '« Qui joue ? » est dessous : l\'enfant joue toujours');
      // Sur « Qui joue ? » au-dessus, personne ne joue.
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(const MaterialApp(home: ProfilesScreen()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      screenTime.addSeconds(600);
      expect(screenTime.usedMinutes, 0);
    });
  });
}
