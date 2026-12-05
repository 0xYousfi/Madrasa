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

  // Les leçons déjà passées à la famille (docs/histoire/famille.md) : la liste grandit
  // série après série, jusqu'à ce que toutes les leçons y soient.
  const enFamille = {
    'croire-allah-createur', 'pratique-invocation-repas', 'coran-adam', 'pratique-bismillah',
    'arabe-01-lettre-alif', 'bon-caractere-salam', 'coran-al-fatiha', 'sira-naissance', 'arabe-02-lettre-ba',
    'pratique-proprete', 'bon-caractere-merci', 'croire-allah-unique', 'coran-al-ikhlas',
    'bon-caractere-partager', 'arabe-lettre-ta', 'creation-soleil-lune', 'sira-chez-halima', 'arabe-lettre-tha',
    'coran-an-nas', 'bon-caractere-03-verite', 'sira-01-orphelin', 'arabe-lettres-jim-ha-kha',
    'croire-allah-entend-voit', 'pratique-01-pourquoi-ablutions', 'croire-les-anges',
    'bon-caractere-aider-maison', 'pratique-invocations-coucher-reveil', 'coran-nouh-arche', 'coran-al-falaq',
    'bon-caractere-respecter-parents', 'sira-jeune-berger', 'pratique-cinq-piliers', 'arabe-lettres-dal-dhal',
    'coran-ibrahim-pere', 'sira-04-al-amin', 'creation-eau-vie',
  };
  const inventes = ['Adam', 'Nour', 'Sami', 'Lina', 'Inès', 'Yanis', 'Rayan', 'Ayoub', 'Yasmine', 'Elias', 'Ilyes', 'Léo'];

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
        final texte = n == 'Adam' ? situation : cadre;
        expect(RegExp('\\b$n\\b').hasMatch(texte), isFalse, reason: '$id : $n');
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
