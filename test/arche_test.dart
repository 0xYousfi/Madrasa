import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:explorateurs/models/game_stats.dart';
import 'package:explorateurs/models/progress.dart';
import 'package:explorateurs/screens/games/ark_game_screen.dart';
import 'package:explorateurs/screens/games/games_room_screen.dart';

void main() {
  group('Deux par deux (docs/jeux/arche.md)', () {
    test('5 niveaux, de 2 à 6 espèces ; l\'équilibre aux niveaux 4 et 5', () {
      expect(GameStats.maxOf('arche'), 5);
      for (var l = 1; l <= 5; l++) {
        expect(arkLevels[l], isNotNull, reason: 'niveau $l');
        expect(arkSpecies(l).length, l + 1);
      }
      expect(arkLevels[3]!.balance, isFalse);
      expect(arkLevels[4]!.balance, isTrue);
    });

    test('chaque partie d\'équilibre a une solution, quel que soit l\'ordre des couples', () {
      final rnd = math.Random(7);
      for (final l in [4, 5]) {
        for (var k = 0; k < 200; k++) {
          final ordre = arkSpecies(l)..shuffle(rnd);
          var gauche = 0, droite = 0;
          for (final s in ordre) {
            // On met le couple du côté le plus léger.
            if (gauche <= droite) {
              gauche += 2 * s.poids;
            } else {
              droite += 2 * s.poids;
            }
            expect((gauche - droite).abs(), lessThanOrEqualTo(arkTolerance));
          }
        }
      }
    });

    group('l\'écran', () {
      setUp(() async {
        SharedPreferences.setMockInitialValues({});
        await progressStore.load(profileId: 'enfant2');
      });

      testWidgets('la salle de jeux montre « Deux par deux »', (tester) async {
        tester.view.physicalSize = const Size(400, 1600);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(const MaterialApp(home: GamesRoomScreen()));
        expect(find.text('Deux par deux'), findsOneWidget);
      });

      testWidgets('une partie entière : chaque animal retrouve son pareil', (tester) async {
        tester.view.physicalSize = const Size(390, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(const MaterialApp(home: ArkGameScreen()));
        expect(find.text('Deux par deux !'), findsOneWidget);
        expect(find.textContaining('un couple de chaque espèce'), findsWidgets);
        await tester.tap(find.text('C\'est parti !'));
        await tester.pump();
        final level = gameStats.levelFor('arche', null);
        for (final s in arkSpecies(level)) {
          final deux = find.bySemanticsLabel(s.nom);
          expect(deux, findsNWidgets(2), reason: s.nom);
          await tester.tap(deux.at(0));
          await tester.pump(const Duration(milliseconds: 500));
          await tester.tap(find.bySemanticsLabel(s.nom).at(1));
          await tester.pump(const Duration(milliseconds: 600));
        }
        await tester.pump(const Duration(seconds: 2));
        await tester.pump(const Duration(seconds: 3));
        expect(find.textContaining('couples dans l\'arche'), findsWidgets);
        expect(tester.takeException(), isNull);
      });

      testWidgets('un mauvais animal ne monte pas : il cherche son pareil', (tester) async {
        tester.view.physicalSize = const Size(390, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(const MaterialApp(home: ArkGameScreen()));
        await tester.tap(find.text('C\'est parti !'));
        await tester.pump();
        final level = gameStats.levelFor('arche', null);
        final sp = arkSpecies(level);
        await tester.tap(find.bySemanticsLabel(sp[0].nom).at(0));
        await tester.pump(const Duration(milliseconds: 500));
        await tester.tap(find.bySemanticsLabel(sp[1].nom).at(0));
        await tester.pump(const Duration(milliseconds: 600));
        expect(find.textContaining('Pas celui-là'), findsOneWidget);
        expect(find.textContaining('Couples dans l\'arche : 0'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    });
  });
}
