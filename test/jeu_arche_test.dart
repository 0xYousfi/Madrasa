import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:explorateurs/models/lesson.dart';
import 'package:explorateurs/models/profiles.dart';
import 'package:explorateurs/models/progress.dart';
import 'package:explorateurs/widgets/jeu_arche/jeu_arche.dart';

/// « Deux par deux », le moment de jeu de la leçon de Nouh (docs/jeux/arche.md).
void main() {
  test('le nombre de couples selon l\'âge', () {
    expect(coupleArche(AgeBand.petits), 2);
    expect(coupleArche(AgeBand.moyens), 3);
    expect(coupleArche(AgeBand.grands), 4);
  });

  test('la vidéo de Nouh s\'arrête sur le jeu, à la place de la question', () {
    final j = jsonDecode(File('assets/lessons/coran-nouh-arche.json').readAsStringSync()) as Map<String, dynamic>;
    final l = Lesson.fromJson(j);
    expect(l.pauseJeu?.jeu, 'arche');
    expect(l.pauseJeu!.t, greaterThan(0));
    expect(l.pauseQuestion, isNull);
    expect(l.jeu, isNull, reason: 'plus de moment de jeu séparé après la vidéo');
    expect(File('web/videos/${l.video}.mp4').existsSync(), isTrue);
  });

  test('les planches d\'images : chaque animal a ses 3 mouvements, embarqués', () {
    final meta = jsonDecode(File('assets/jeux/arche.json').readAsStringSync()) as Map<String, dynamic>;
    final animaux = meta['animaux'] as Map<String, dynamic>;
    expect(animaux, isNotEmpty);
    for (final e in animaux.entries) {
      for (final m in ['marche', 'attend', 'joie']) {
        expect(File('assets/jeux/arche/${e.key}-$m.webp').existsSync(), isTrue, reason: '${e.key} $m');
      }
    }
    expect(File('assets/jeux/arche/decor.jpg').existsSync(), isTrue);
  });

  testWidgets('le jeu s\'ouvre sur le verset, puis se joue sans erreur', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await progressStore.load(profileId: 'enfant2');
    tester.view.physicalSize = const Size(390, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var fini = false;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: JeuArche(color: const Color(0xFF1F4E8C), onFini: () => fini = true),
        ),
      ),
    ));
    expect(find.textContaining('un couple de chaque espèce'), findsOneWidget);
    await tester.tap(find.text('C\'est parti !'));
    await tester.pump();
    expect(find.text('Touche un animal : il va à l\'arche.'), findsOneWidget);
    // Des touchers dans le pré : un animal part vers l'arche, ou rien ne se passe.
    final scene = tester.getRect(find.descendant(of: find.byType(AspectRatio), matching: find.byType(CustomPaint)).first);
    for (final f in [0.2, 0.5, 0.8]) {
      await tester.tapAt(Offset(scene.left + scene.width * f, scene.top + scene.height * 0.88));
      await tester.pump(const Duration(milliseconds: 300));
    }
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(fini, isFalse);
    expect(tester.takeException(), isNull);
  });
}
