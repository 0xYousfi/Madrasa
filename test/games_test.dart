import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:explorateurs/models/game_stats.dart';
import 'package:explorateurs/models/journey.dart';
import 'package:explorateurs/models/profiles.dart';
import 'package:explorateurs/models/progress.dart';
import 'package:explorateurs/screens/games/catch_game_screen.dart';
import 'package:explorateurs/screens/games/cube_game_screen.dart';
import 'package:explorateurs/screens/games/game_common.dart';
import 'package:explorateurs/screens/games/maze_game_screen.dart';
import 'package:explorateurs/screens/games/tower_game_screen.dart';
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

  group('la difficulté par étape du chemin', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await progressStore.load(profileId: 'enfant3');
    });

    test('chaque pause-jeu a un niveau qui monte le long du chemin', () async {
      final levels = await parsePath(File('assets/path.json').readAsStringSync());
      var previous = 0;
      var count = 0;
      for (final l in levels) {
        for (final s in l.steps) {
          if (!s.isPause) continue;
          final n = GameStats.pauseLevels[s.pause];
          expect(n, isNotNull, reason: 'niveau manquant pour la pause ${s.pause}');
          expect(n! >= previous, isTrue, reason: 'la pause ${s.pause} est plus facile que la précédente');
          expect(n <= 12, isTrue);
          previous = n;
          count++;
        }
      }
      expect(count, greaterThan(10));
      expect(previous, greaterThanOrEqualTo(7));
    });

    test('une pause-jeu se joue à son niveau, un cran plus doux après 2 échecs', () {
      GameStats.pauseLevels['essai-1'] = 6;
      expect(gameStats.levelFor('paires', 'essai-1'), 6);
      gameStats.recordGame('paires', level: 6, ok: false, score: 30, lowerIsBetter: true, pause: 'essai-1');
      expect(gameStats.levelFor('paires', 'essai-1'), 6);
      gameStats.recordGame('paires', level: 6, ok: false, score: 30, lowerIsBetter: true, pause: 'essai-1');
      expect(gameStats.levelFor('paires', 'essai-1'), 5);
      gameStats.recordGame('paires', level: 5, ok: false, score: 30, lowerIsBetter: true, pause: 'essai-1');
      gameStats.recordGame('paires', level: 5, ok: false, score: 30, lowerIsBetter: true, pause: 'essai-1');
      expect(gameStats.levelFor('paires', 'essai-1'), 4);
      final r = gameStats.recordGame('paires', level: 5, ok: true, score: 14, lowerIsBetter: true, pause: 'essai-1');
      expect(r.change, 0);
      expect(gameStats.levelFor('paires', 'essai-1'), 6);
      // Gagner sur le chemin relève le niveau de la salle de jeux.
      expect(gameStats.levelOf('paires') >= 5, isTrue);
    });

    test('les quatre jeux du chemin ont 12 niveaux (jusqu\'au niveau 10 du chemin)', () {
      for (final g in ['paires', 'dattes', 'cubes', 'labyrinthe']) {
        expect(GameStats.maxOf(g), 12, reason: g);
      }
    });

    test('chaque pause-jeu reste dans la fourchette de son niveau (assets/niveaux.json)', () {
      final regles = {
        for (final n in (jsonDecode(File('assets/niveaux.json').readAsStringSync())['niveaux'] as List))
          if ((n as Map)['id'] != null) n['id'] as String: (n['jeux'] as List).cast<int>(),
      };
      final chemin = jsonDecode(File('assets/path.json').readAsStringSync()) as Map<String, dynamic>;
      for (final l in chemin['levels'] as List) {
        final id = (l as Map<String, dynamic>)['id'] as String;
        final f = regles[id];
        expect(f, isNotNull, reason: 'niveau $id absent de assets/niveaux.json');
        for (final s in l['steps'] as List) {
          final step = s as Map<String, dynamic>;
          if (step['pause'] is! String || step['niveau'] is! int) continue;
          final n = step['niveau'] as int;
          expect(n >= f![0] && n <= f[1], isTrue, reason: 'pause ${step['pause']} au niveau $n, hors de $f');
        }
      }
    });
  });

  group('les écrans', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await progressStore.load(profileId: 'enfant2');
    });

    testWidgets('la salle de jeux montre les sept jeux', (tester) async {
      tester.view.physicalSize = const Size(400, 1900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const MaterialApp(home: GamesRoomScreen()));
      for (final t in ['Les paires', 'Attrape les dattes', 'La tour de cubes', 'Le cube des formes', 'Le labyrinthe en relief', 'Les pièces de la lanterne', 'L\'écho des lettres']) {
        expect(find.text(t), findsOneWidget, reason: t);
      }
    });

    testWidgets('la tour de cubes : on répond, on passe à la suivante', (tester) async {
      tester.view.physicalSize = const Size(390, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const MaterialApp(home: TowerGameScreen()));
      expect(find.text('Combien de cubes ?'), findsOneWidget);
      await tester.drag(find.byType(CustomPaint).last, const Offset(120, 0));
      await tester.pump();
      await tester.tap(find.textContaining(RegExp(r'^\d+$')).first);
      // Si la réponse est fausse, la tour fait un tour complet avant « Suivant ».
      await tester.pump();
      await tester.pump(const Duration(seconds: 3));
      await tester.pump();
      expect(find.text('Suivant'), findsOneWidget);
      await tester.tap(find.text('Suivant'));
      await tester.pump();
      expect(find.text('Tour 2 sur 5'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('le cube des formes : le cube tourne pour montrer la réponse', (tester) async {
      tester.view.physicalSize = const Size(390, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const MaterialApp(home: CubeGameScreen()));
      await tester.pump(const Duration(seconds: 5)); // un éventuel tour de présentation
      expect(find.text('Quelle face sera devant ?'), findsOneWidget);
      await tester.tap(find.byType(InkWell).last);
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }
      expect(find.text('Suivant'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('le labyrinthe : la datte glisse', (tester) async {
      tester.view.physicalSize = const Size(390, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const MaterialApp(home: MazeGameScreen()));
      expect(find.text('Mène la datte au panier !'), findsOneWidget);
      for (final d in ['gauche', 'haut', 'droite', 'bas']) {
        if (find.text('Suivant').evaluate().isNotEmpty) break;
        await tester.tap(find.text(d));
        await tester.pump(const Duration(seconds: 2));
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('les paires : les cartes se retournent', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: MemoryGameScreen()));
      expect(find.text('Essais : 0 sur 8'), findsOneWidget);
      final cards = find.bySemanticsLabel('Carte cachée');
      expect(cards, findsNWidgets(8)); // niveau 2 pour 6-7 ans : 4 paires
      await tester.tap(cards.at(0));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.bySemanticsLabel('Carte cachée').at(0));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Essais : 1 sur 8'), findsOneWidget);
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

  group('la fin d\'une partie', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await progressStore.load(profileId: 'enfant3');
    });

    testWidgets('gagné : « Gagné ! », le détail, et l\'étoile de la pause-jeu', (tester) async {
      tester.view.physicalSize = const Size(390, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: GameEnd(
            ok: true,
            title: '14 dattes dans ton panier',
            message: 'Bravo.',
            facts: const [GameFact('Dattes attrapées', '14 / 16', good: true)],
            record: false,
            change: 0,
            level: 2,
            game: 'dattes',
            onReplay: () {},
            color: Colors.brown,
            fromPath: true,
          ),
        ),
      ));
      await tester.pump(const Duration(seconds: 3));
      await tester.pump(const Duration(seconds: 3));
      expect(find.text('Gagné !'), findsOneWidget);
      expect(find.text('14 / 16'), findsOneWidget);
      expect(find.textContaining('une étoile brille'), findsOneWidget);
      expect(find.text('Continuer mon chemin'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('perdu : « Presque ! » et un encouragement', (tester) async {
      tester.view.physicalSize = const Size(390, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: GameEnd(
            ok: false,
            title: '9 dattes dans ton panier',
            message: 'Il te manquait 4 dattes.',
            facts: const [GameFact('Dattes attrapées', '9 / 16', good: false)],
            record: false,
            change: 0,
            level: 2,
            game: 'dattes',
            onReplay: () {},
            color: Colors.brown,
          ),
        ),
      ));
      await tester.pump(const Duration(seconds: 3));
      await tester.pump(const Duration(seconds: 3));
      expect(find.text('Presque !'), findsOneWidget);
      expect(find.textContaining('Rejoue, tu vas y arriver'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    test('une pause-jeu ne compte que gagnée, et elle a alors son étoile', () {
      progressStore.markPause('graine-1', ok: false);
      expect(progressStore.done, isNot(contains('pause:graine-1')));
      expect(progressStore.pauseWon('graine-1'), isFalse);
      progressStore.markPause('graine-1', ok: true);
      expect(progressStore.done, contains('pause:graine-1'));
      expect(progressStore.pauseWon('graine-1'), isTrue);
    });
  });

  group('le labyrinthe : chaque plateau a une solution de la bonne longueur', () {
    for (var level = 1; level <= 5; level++) {
      test('niveau $level', () {
        final rnd = math.Random(level);
        const cfgs = {
          1: (n: 4, minMoves: 1, maxMoves: 2, walls: 3),
          2: (n: 5, minMoves: 2, maxMoves: 3, walls: 5),
          3: (n: 5, minMoves: 3, maxMoves: 4, walls: 7),
          4: (n: 6, minMoves: 4, maxMoves: 5, walls: 10),
          5: (n: 7, minMoves: 5, maxMoves: 7, walls: 14),
        };
        for (var k = 0; k < 10; k++) {
          final b = Board.generate(rnd, cfgs[level]!);
          final m = b.minMoves();
          expect(m, isNotNull);
          expect(m! <= cfgs[level]!.maxMoves, isTrue);
        }
      });
    }

    test('la datte s\'arrête au mur', () {
      final b = Board(4, {(2, 0)}, (0, 0), (3, 3));
      final s = b.slide((0, 0), Dir.droite);
      expect(s.end, (1, 0));
      expect(b.slide((0, 0), Dir.bas).end, (0, 3));
      expect(b.minMoves(), 2); // en bas, puis à droite (elle passe sur le panier)
    });
  });

  group('le chemin fait monter le niveau des jeux', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await progressStore.load(profileId: 'enfant3');
    });

    test('un palier toutes les 16 leçons, et au moins le niveau de la plus haute pause jouée', () {
      GameStats.pauseLevels['haut-1'] = 6;
      expect(GameStats.pathFloor(<String>{}, 8), 1);
      expect(GameStats.pathFloor({for (var i = 0; i < 16; i++) 'lecon$i'}, 8), 2);
      expect(GameStats.pathFloor({for (var i = 0; i < 16; i++) 'lecon$i', 'pause:a', 'defi:b'}, 8), 2);
      expect(GameStats.pathFloor({'lecon1', 'pause:haut-1'}, 8), 6);
      expect(GameStats.pathFloor({'pause:haut-1'}, 5), 5);
      expect(GameStats.pathFloor({for (var i = 0; i < 200; i++) 'lecon$i'}, 8), 8);
    });

    test('après 32 leçons, un jeu commence au moins au niveau 3, puis peut redescendre', () {
      for (var i = 0; i < 32; i++) {
        progressStore.markDone('lecon$i');
      }
      expect(gameStats.levelOf('cubes'), 3);
      gameStats.recordGame('cubes', level: 3, ok: false, score: 1);
      gameStats.recordGame('cubes', level: 3, ok: false, score: 1);
      expect(gameStats.levelOf('cubes'), 2);
    });
  });
}
