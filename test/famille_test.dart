import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:explorateurs/models/lesson.dart';

/// La famille de l'enfant (docs/histoire/famille.md) : `{enfant}` devient son prénom.
void main() {
  group('forChild', () {
    test('met le prénom de l\'enfant', () {
      expect(forChild('{enfant}, tu dessines ta maison.', 'Yanis'), 'Yanis, tu dessines ta maison.');
      expect(forChild('Au dîner, {enfant}, tu manges.', 'Lina'), 'Au dîner, Lina, tu manges.');
    });

    test('sans prénom, la phrase reste juste avec « toi »', () {
      expect(forChild('{enfant}, tu dessines.', ''), 'Toi, tu dessines.');
      expect(forChild('Bravo ! {enfant}, tu as gagné.', ' '), 'Bravo ! Toi, tu as gagné.');
      expect(forChild('Au dîner, {enfant}, tu manges.', ''), 'Au dîner, toi, tu manges.');
    });

    test('un texte sans {enfant} ne change pas', () {
      expect(forChild('Papa sourit.', 'Yanis'), 'Papa sourit.');
    });
  });

  test('{enfant} est toujours en apostrophe, suivi d\'une virgule', () {
    final index = jsonDecode(File('assets/lessons/index.json').readAsStringSync()) as List;
    for (final file in index) {
      final raw = File('assets/lessons/$file').readAsStringSync();
      for (final m in RegExp(r'\{enfant\}(.)').allMatches(raw)) {
        expect(m.group(1), ',', reason: '$file : « {enfant} » doit être suivi d\'une virgule');
      }
      expect(RegExp(r'\{(?!enfant\})[a-z]+\}').hasMatch(raw), isFalse, reason: '$file : marque inconnue');
    }
  });
}
