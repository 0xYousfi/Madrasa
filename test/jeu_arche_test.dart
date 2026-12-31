import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:explorateurs/models/lesson.dart';
import 'package:explorateurs/models/profiles.dart';
import 'package:explorateurs/models/progress.dart';
import 'package:explorateurs/widgets/jeu_arche/jeu_arche.dart';

/// « Deux par deux », joué dans la vidéo de Nouh (docs/jeux/arche.md).
void main() {
  test('le nombre de couples et le temps selon l\'âge', () {
    expect(coupleArche(AgeBand.petits), 2);
    expect(coupleArche(AgeBand.moyens), 3);
    expect(coupleArche(AgeBand.grands), 4);
    expect(tempsArche(AgeBand.petits), greaterThan(tempsArche(AgeBand.grands)));
  });

  test('la vidéo de Nouh s\'arrête sur le jeu, à la place de la question', () {
    final j = jsonDecode(File('assets/lessons/coran-nouh-arche.json').readAsStringSync()) as Map<String, dynamic>;
    final l = Lesson.fromJson(j);
    expect(l.pauseJeu?.jeu, 'arche');
    expect(l.pauseJeu!.t, greaterThan(0));
    // La vidéo tourne en boucle sous le jeu (la pluie continue) : la boucle commence juste après l'arrêt.
    expect(l.pauseJeu!.boucle, isNotNull);
    expect(l.pauseJeu!.boucle!.$1, greaterThanOrEqualTo(l.pauseJeu!.t));
    expect(l.pauseJeu!.boucle!.$2 - l.pauseJeu!.boucle!.$1, greaterThan(3));
    expect(l.pauseQuestion, isNull);
    expect(File('web/videos/${l.video}.mp4').existsSync(), isTrue);
  });

  test('les planches, le décor et les sons sont embarqués ; les voix existent', () {
    final meta = jsonDecode(File('assets/jeux/arche.json').readAsStringSync()) as Map<String, dynamic>;
    for (final e in (meta['animaux'] as Map<String, dynamic>).entries) {
      for (final m in ['marche', 'attend', 'joie']) {
        expect(File('assets/jeux/arche/${e.key}-$m.webp').existsSync(), isTrue, reason: '${e.key} $m');
      }
    }
    expect(File('assets/jeux/arche/decor.jpg').existsSync(), isTrue);
    for (final s in ['pop', 'toc', 'carillon', 'ding', 'sabots']) {
      expect(File('assets/jeux/arche/sons/$s.mp3').existsSync(), isTrue, reason: s);
    }
    for (final v in ['entree', 'aide1', 'aide2', 'pas-celui', 'non2', 'non3', 'oui1', 'oui2', 'oui3', 'encore', 'fin2',
      'suite', 'tous', 'autre-mouton', 'autre-girafe']) {
      expect(File('medias/audio/jeux/arche/$v.mp3').existsSync(), isTrue, reason: v);
    }
  });

  testWidgets('le jeu se joue dans un cadre, sans écran ni bouton à part', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await progressStore.load(profileId: 'enfant2');
    tester.view.physicalSize = const Size(390, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var fini = false;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Center(child: SizedBox(width: 360, height: 360, child: JeuArche(onFini: () => fini = true))),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 800));
    expect(find.textContaining('un couple de chaque espèce'), findsOneWidget);
    expect(find.text('C\'est parti !'), findsNothing);
    // Les animaux entrent dans le pré, puis on touche un peu partout.
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    for (final f in [0.2, 0.5, 0.8]) {
      await tester.tapAt(Offset(15 + 360 * f, 220 + 360 * 0.9));
      await tester.pump(const Duration(milliseconds: 200));
    }
    // Le bouton discret « passer » : la vidéo reprend.
    await tester.tap(find.byIcon(Icons.skip_next_rounded));
    await tester.pump();
    expect(fini, isTrue);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 6));
    expect(tester.takeException(), isNull);
  });
}
