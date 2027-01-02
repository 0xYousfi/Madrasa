import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:explorateurs/models/arabe.dart';
import 'package:explorateurs/models/game_stats.dart';
import 'package:explorateurs/models/progress.dart';
import 'package:explorateurs/screens/games/echo_game_screen.dart';

/// L'écho des lettres (docs/jeux/echo.md).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('12 niveaux qui montent : plus de lettres, des échos plus longs, moins d\'aide', () {
    expect(niveauxEcho.keys, List.generate(12, (i) => i + 1));
    expect(GameStats.maxOf('echo'), 12);
    for (var n = 2; n <= 12; n++) {
      expect(niveauxEcho[n]!.cases, greaterThanOrEqualTo(niveauxEcho[n - 1]!.cases));
    }
    expect(niveauxEcho[1]!.lumiere, isTrue);
    expect(niveauxEcho[12]!.lumiere, isFalse);
  });

  test('jamais deux syllabes que la voix dit pareil ; chaque son existe', () async {
    final a = await Arabe.load();
    final rnd = math.Random(1);
    for (final n in niveauxEcho.values) {
      for (var k = 0; k < 20; k++) {
        final cases = tirerCases(a.lettres, n, rnd);
        expect(cases.length, n.cases);
        final entendus = cases.map((c) => '${c.lettre.oreille}-${c.voyelle}').toSet();
        expect(entendus.length, cases.length);
        for (final c in cases) {
          expect(c.son, matches(RegExp(r'^arabe/syl-[a-z]+-[aiu]\.mp3$')));
        }
      }
    }
  });

  testWidgets('la voix dit l\'écho, puis l\'enfant touche', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await progressStore.load(profileId: 'enfant1');
    final a = (await tester.runAsync(() => Arabe.load()))!;
    EchoGameScreen.sons = false;
    addTearDown(() => EchoGameScreen.sons = true);
    await tester.pumpWidget(MaterialApp(home: EchoGameScreen(lettres: a.lettres)));
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    // En cas d'échec, on voit ce que l'écran montrait.
    debugPrint('Textes : ${tester.widgetList<Text>(find.byType(Text)).map((t) => t.data).join(' | ')}');
    expect(find.text('À toi : touche les lettres dans le même ordre.'), findsOneWidget);
    await tester.tap(find.descendant(of: find.byType(Wrap), matching: find.byType(GestureDetector)).first);
    await tester.pump(const Duration(seconds: 3));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
  });
}
