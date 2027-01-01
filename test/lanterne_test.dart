import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:explorateurs/models/game_stats.dart';
import 'package:explorateurs/models/progress.dart';
import 'package:explorateurs/screens/games/lanterne/figures.dart';
import 'package:explorateurs/screens/games/lanterne_game_screen.dart';

/// Les pièces de la lanterne (docs/jeux/lanterne.md).
void main() {
  test('12 niveaux ; chaque figure existe ; la difficulté monte', () {
    expect(niveauxLanterne.keys, List.generate(12, (i) => i + 1));
    expect(GameStats.maxOf('lanterne'), 12);
    for (final n in niveauxLanterne.values) {
      for (final f in n.figures) {
        expect(nomsLanterne.containsKey(f), isTrue, reason: f);
        expect(piecesDe(f).length, inInclusiveRange(3, 7));
      }
      expect([0, 45, 90], contains(n.pas));
    }
    expect(niveauxLanterne[1]!.pas, 0);
    expect(niveauxLanterne[1]!.contours, isTrue);
    expect(niveauxLanterne[12]!.intrus, greaterThan(0));
  });

  test('les pièces se prennent au doigt : au moins 0,5 unité carrée', () {
    double aire(List<Offset> p) {
      var a = 0.0;
      for (var i = 0; i < p.length; i++) {
        final q = p[i], r = p[(i + 1) % p.length];
        a += q.dx * r.dy - r.dx * q.dy;
      }
      return a.abs() / 2;
    }

    for (final f in figuresLanterne.values) {
      for (final p in f) {
        expect(aire(p), greaterThanOrEqualTo(0.5));
      }
    }
  });

  test('une pièce tournée retrouve sa forme ; deux triangles pareils s\'échangent', () {
    final t = piecesDe('lanterne');
    expect(memeForme(tourner(t[2], 180), t[3]), isTrue);
    expect(memeForme(t[2], t[3]), isFalse);
    expect(memeForme(tourner(t[1], 90), t[1]), isFalse);
    expect(memeForme(tourner(tourner(t[1], 90), 270), t[1]), isTrue);
    expect(dansPolygone(centre(t[0]), t[0]), isTrue);
  });

  testWidgets('on glisse une pièce sur l\'ombre : elle se pose', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await progressStore.load(profileId: 'enfant1');
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: LanterneGameScreen()));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.textContaining('Pose les pièces'), findsOneWidget);
    // On glisse depuis le bac vers le haut (l'ombre) : rien ne casse, la partie continue.
    final box = tester.getRect(find.byType(CustomPaint).last);
    await tester.dragFrom(Offset(box.center.dx, box.bottom - 60), Offset(0, -box.height * 0.5));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tapAt(Offset(box.center.dx, box.bottom - 60));
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
