import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Les petites voix (tools/voix/questions.py) : chaque leçon a la voix de sa question et
/// des retours de ses réponses (medias/audio/questions, servies par R2) ; chaque chapitre a
/// la sienne (assets/audio/chapitres, dans l'appli).
void main() {
  test('chaque leçon a la voix de sa question et de chaque retour', () {
    final manquants = <String>[];
    for (final f in Directory('assets/lessons').listSync().whereType<File>()) {
      if (!f.path.endsWith('.json') || f.path.endsWith('index.json')) continue;
      final d = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
      final id = d['id'] as String;
      final choices = (d['question'] as Map<String, dynamic>)['choices'] as List;
      final revision = (d['revision'] as List?) ?? const [];
      final rev = [
        for (final (k, r) in revision.indexed)
          if ((r as Map<String, dynamic>)['type'] == 'vrai_faux') ...['$id-v${k + 1}-q', '$id-v${k + 1}-r']
          else if (r['type'] == 'ordre') ...[
            '$id-v${k + 1}-q',
            '$id-v${k + 1}-r',
            for (var e = 1; e <= (r['etapes'] as List).length; e++) '$id-v${k + 1}-e$e',
          ]
          else ...[
            '$id-v${k + 1}-q',
            for (var i = 1; i <= (r['choices'] as List).length; i++) '$id-v${k + 1}-r$i',
          ],
      ];
      for (final nom in ['$id-q', for (var i = 1; i <= choices.length; i++) '$id-r$i', ...rev]) {
        if (!File('medias/audio/questions/$nom.mp3').existsSync()) manquants.add(nom);
      }
    }
    expect(manquants, isEmpty, reason: 'relancer : python3 tools/voix/questions.py voix.onnx');
  });

  test('les voix communes de la révision sont là', () {
    for (final n in ['vrai', 'faux', 'ecoute-q', 'ordre-q', 'ordre-pas-encore', 'sourate-112', 'sourate-112-c-etait']) {
      expect(File('medias/audio/questions/$n.mp3').existsSync(), isTrue, reason: n);
    }
  });

  test('les encouragements et les chapitres ont leur voix', () {
    for (var i = 1; i <= 6; i++) {
      expect(File('medias/audio/questions/bravo-$i.mp3').existsSync(), isTrue, reason: 'bravo-$i');
    }
    final path = jsonDecode(File('assets/path.json').readAsStringSync()) as Map<String, dynamic>;
    for (final l in path['levels'] as List) {
      final id = (l as Map<String, dynamic>)['id'];
      expect(File('assets/audio/chapitres/chapitre-$id.mp3').existsSync(), isTrue, reason: id as String);
    }
  });

  test('les voix des chapitres sont dans l\'appli, les sons lourds en ligne (medias/audio)', () {
    final pub = File('pubspec.yaml').readAsStringSync();
    expect(pub, contains('assets/audio/chapitres/'));
    expect(pub, isNot(contains('assets/audio/questions/')));
    expect(pub, isNot(contains('assets/audio/soir/')));
    expect(File('.github/workflows/r2.yml').readAsStringSync(), contains('medias/audio'));
  });
}
