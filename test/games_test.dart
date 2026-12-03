import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:explorateurs/models/game_stats.dart';
import 'package:explorateurs/models/profiles.dart';
import 'package:explorateurs/models/progress.dart';
import 'package:explorateurs/screens/games/catch_game_screen.dart';
import 'package:explorateurs/screens/games/games_room_screen.dart';
import 'package:explorateurs/screens/games/memory_game_screen.dart';

/// Les jeux de l'esprit : la difficulté qui s'adapte, les records, et les deux premiers jeux.
void main() {
  group('la règle commune de difficulté', () {
    test('3 réussites de suite : niveau au-dessus', () {
      var s = (level: 2, okStreak: 0, koStreak: 0);
      for (var i = 0; i < 2; i++) {
        s = GameStats.next(level: s.level, okStreak: s.okStreak, koStreak: s.koStreak, ok: true, maxLevel: 5);
        expect(s.level, 2);
      }
      s = GameStats.next(level: s.level, okStreak: s.okStreak, koStreak: s.koStreak, ok: true, maxLevel: 5);
      expect(s.level, 3);
      expect(s.okStreak, 0);
    });

    test('2 échecs de suite : niveau en dessous, jamais sous 1 ni au-dessus du maximum', () {
      var s = GameStats.next(level: 2, okStreak: 0, koStreak: 0, ok: false, maxLevel: 5);
      expect(s.level, 2);
      s = GameStats.next(level: s.level, okStreak: s.okStreak, koStreak: s.koStreak, ok: false, maxLevel: 5);
      expect(s.level, 1);
      s = GameStats.next(level: 1, okStreak: 0, koStreak: 1, ok: false, maxLevel: 5);
      expect(s.level, 1);
      s = GameStats.next(level: 5, okStreak: 2, koStreak: 0, ok: true, maxLevel: 5);
      expect(s.level, 5);
    });

    test('une réussite efface les échecs', () {
      var s = GameStats.next(level: 3, okStreak: 0, koStreak: 1, ok: true, maxLevel: 5);
      expect(s.koStreak, 0);
      s = GameStats.next(level: s.level, okStreak: s.okStreak, koStreak: s.koStreak, ok: false, maxLevel: 5);
      expect(s.level, 3);
    });

    test('niveau de départ selon l\'âge', () {
      expect(GameStats.startLevel(AgeBand.petits), 1);
      expect(GameStats.startLevel(AgeBand.moyens), 2);
      expect(GameStats.startLevel(AgeBand.grands), 3);
    });
  });

  group('records et niveaux enregistrés par enfant', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await progressStore.load(profileId: 'enfant1');
    });

    test('le record des paires est le plus petit nombre d\'essais', () {
      final l = gameStats.levelOf('paires');
      var r = gameStats.recordGame('paires', level: l, ok: true, score: 9, lowerIsBetter: true);
      expect(r.record, isFalse); // première partie : pas encore de « nouveau record »
      expect(gameStats.recordOf('paires', l), 9);
      r = gameStats.recordGame('paires', level: l, ok: true, score: 7, lowerIsBetter: true);
      expect(r.record, isTrue);
      r = gameStats.recordGame('paires', level: l, ok: true, score: 8, lowerIsBetter: true);
      expect(r.record, isFalse);
      expect(r.change, 1); // trois réussites de suite
      expect(gameStats.levelOf('paires'), l + 1);
    });

    test('les jeux d\'un enfant sont effacés avec son profil', () async {
      gameStats.recordGame('dattes', level: 2, ok: true, score: 12);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getKeys().any((k) => k.contains('jeux')), isTrue);
      ProgressStore.deleteProfileData(prefs, 'enfant1');
      expect(prefs.getKeys().any((k) => k.contains('jeux')), isFalse);
    });
  });

  group('les écrans', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await progressStore.load(profileId: 'enfant2');
    });

    testWidgets('la salle de jeux montre les deux jeux', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: GamesRoomScreen()));
      expect(find.text('Les paires'), findsOneWidget);
      expect(find.text('Attrape les dattes'), findsOneWidget);
    });

    testWidgets('les paires : les cartes se retournent', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: MemoryGameScreen()));
      expect(find.text('Essais : 0'), findsOneWidget);
      final cards = find.bySemanticsLabel('Carte cachée');
      expect(cards, findsNWidgets(8)); // niveau 2 pour 6-7 ans : 4 paires
      await tester.tap(cards.at(0));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.bySemanticsLabel('Carte cachée').at(0));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Essais : 1'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
    });

    testWidgets('attrape les dattes : une partie entière', (tester) async {
      tester.view.physicalSize = const Size(390, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const MaterialApp(home: CatchGameScreen()));
      await tester.tap(find.text('C\'est parti !'));
      await tester.pump();
      for (var i = 0; i < 90; i++) {
        await tester.pump(const Duration(seconds: 1));
        if (find.textContaining('dans ton panier').evaluate().isNotEmpty) break;
      }
      expect(find.textContaining('dans ton panier'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
