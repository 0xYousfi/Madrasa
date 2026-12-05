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

  // Les leçons déjà passées à la famille (docs/histoire/famille.md) : celles des niveaux 1 à 3.
  // Les niveaux 4 et 5 s'écriront directement en famille.
  final path = jsonDecode(File('assets/path.json').readAsStringSync()) as Map<String, dynamic>;
  final enFamille = {
    for (final level in (path['levels'] as List).take(3))
      for (final step in (level as Map<String, dynamic>)['steps'] as List)
        if ((step as Map<String, dynamic>)['lesson'] != null) step['lesson'] as String,
  };
  const inventes = [
    'Adam', 'Nour', 'Sami', 'Lina', 'Inès', 'Yanis', 'Rayan', 'Ayoub', 'Yasmine', 'Elias', 'Ilyes', 'Léo',
    'Maya', 'Hamza', 'Sofia', 'Théo',
  ];

  test('les leçons en famille n\'ont plus d\'enfant inventé', () {
    for (final id in enFamille) {
      final d = jsonDecode(File('assets/lessons/$id.json').readAsStringSync()) as Map<String, dynamic>;
      final cadre = [
        (d['situation'] as Map<String, dynamic>)['text'],
        jsonEncode(d['question']),
        d['mission'],
      ].join(' ');
      final situation = (d['situation'] as Map<String, dynamic>)['text'] as String;
      for (final n in inventes) {
        // « Adam », le prophète, peut être nommé dans la question et les retours : on ne
        // cherche l'enfant inventé « Adam » que dans la situation.
        // (« Adam, Nouh, Ibrahim… » : la liste des prophètes n'est pas un enfant.)
        final texte = n == 'Adam' ? situation : cadre;
        final motif = n == 'Adam' ? r'\bAdam\b(?!, Nouh)' : '\\b$n\\b';
        expect(RegExp(motif).hasMatch(texte), isFalse, reason: '$id : $n');
      }
    }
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
