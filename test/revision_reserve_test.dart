import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:explorateurs/models/lesson.dart';
import 'package:explorateurs/models/revision_seance.dart';

/// « Je me souviens » tire ses questions de la réserve « révision » de la leçon, jamais de la
/// question de la leçon ; la difficulté suit la boîte (0 → 1, 1 → 2, ensuite 3, ou la plus proche).
void main() {
  final lecons = [
    for (final f in Directory('assets/lessons').listSync().whereType<File>())
      if (f.path.endsWith('.json') && !f.path.endsWith('index.json'))
        Lesson.fromJson(jsonDecode(f.readAsStringSync()) as Map<String, dynamic>),
  ];

  test('la difficulté voulue suit la boîte', () {
    expect(SeanceRevision.difficultePour(0), 1);
    expect(SeanceRevision.difficultePour(1), 2);
    expect(SeanceRevision.difficultePour(2), 3);
    expect(SeanceRevision.difficultePour(5), 3);
  });

  test('chaque leçon a des questions de révision pour chaque boîte, à la difficulté la plus proche', () {
    for (final l in lecons) {
      for (final boite in [0, 1, 2, 4]) {
        final c = SeanceRevision.candidates(l, boite);
        expect(c, isNotEmpty, reason: '${l.id} boîte $boite');
        final voulue = SeanceRevision.difficultePour(boite);
        final ecart = (c.first.difficulte - voulue).abs();
        for (final q in l.revision) {
          expect((q.difficulte - voulue).abs(), greaterThanOrEqualTo(ecart), reason: l.id);
        }
      }
    }
  });

  test('les choix de la leçon sont mélangés mais gardent leur place pour les voix', () {
    for (final l in lecons) {
      expect([for (final c in l.choices) c.rang]..sort(), List.generate(l.choices.length, (i) => i), reason: l.id);
    }
  });
}
