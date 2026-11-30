import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:explorateurs/models/curriculum.dart';

void main() {
  final curriculum = parseCurriculum(
      jsonDecode(File('assets/curriculum.json').readAsStringSync()) as Map<String, dynamic>);
  final index = (jsonDecode(File('assets/lessons/index.json').readAsStringSync()) as List)
      .map((f) => (f as String).replaceAll('.json', ''))
      .toSet();

  group('Programme (assets/curriculum.json)', () {
    test('les cinq univers sont présents', () {
      expect(curriculum.keys.toSet(),
          {'bon_caractere', 'sira', 'coran', 'pratique', 'arabe'});
    });

    test('chaque leçon du programme existe', () {
      for (final steps in curriculum.values) {
        for (final s in steps.where((s) => s.lessonId != null)) {
          expect(index, contains(s.lessonId), reason: 'Leçon introuvable : ${s.lessonId}');
        }
      }
    });

    test('chaque leçon écrite a sa place, une seule fois, dans le programme', () {
      final placed = [
        for (final steps in curriculum.values)
          for (final s in steps)
            if (s.lessonId != null) s.lessonId!,
      ];
      expect(placed.toSet().length, placed.length);
      expect(placed.toSet(), index);
    });

    test('chaque leçon est dans le bon univers', () {
      for (final e in curriculum.entries) {
        for (final s in e.value.where((s) => s.lessonId != null)) {
          final raw = jsonDecode(File('assets/lessons/${s.lessonId}.json').readAsStringSync())
              as Map<String, dynamic>;
          expect(raw['universe'], e.key, reason: s.lessonId);
        }
      }
    });
  });

  group('Déblocage dans l\'ordre', () {
    const steps = [
      PathStep(title: 'A', lessonId: 'a'),
      PathStep(title: 'B (bientôt)'),
      PathStep(title: 'C', lessonId: 'c'),
      PathStep(title: 'D', game: 'd'),
    ];

    test('au départ : la première étape est en cours, les autres verrouillées', () {
      expect(computeStepStates(steps, {}),
          [StepState.current, StepState.soon, StepState.locked, StepState.locked]);
    });

    test('une étape « bientôt » ne bloque pas la suite', () {
      expect(computeStepStates(steps, {'a'}),
          [StepState.done, StepState.soon, StepState.current, StepState.locked]);
    });

    test('le parent peut tout débloquer', () {
      expect(computeStepStates(steps, {}, unlockAll: true),
          [StepState.current, StepState.soon, StepState.open, StepState.open]);
    });

    test('compte des étapes', () {
      final p = countProgress(steps, {'a', 'jeu:d'});
      expect(p.done, 2);
      expect(p.available, 3);
    });
  });
}
