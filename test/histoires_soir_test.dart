import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Les histoires du soir : chacune a sa voix, ses sources, et reste courte.
void main() {
  final data = jsonDecode(File('assets/histoires_soir.json').readAsStringSync()) as Map<String, dynamic>;
  final histoires = (data['histoires'] as List).cast<Map<String, dynamic>>();

  test('chaque histoire a sa voix, ses sources, et moins de 260 mots', () {
    expect(histoires, isNotEmpty);
    for (final h in histoires) {
      expect(File('assets/audio/soir/${h['id']}.mp3').existsSync(), isTrue, reason: '${h['id']} : voix manquante');
      expect(h['sources'] as List, isNotEmpty, reason: h['id'] as String);
      final mots = (h['paragraphes'] as List).join(' ').split(RegExp(r'\s+')).length;
      expect(mots, lessThan(260), reason: '${h['id']} : $mots mots');
    }
  });

  // Les histoires de Papi racontent plus longuement un épisode déjà vécu sur le chemin
  // (docs/histoire/famille.md), mais sous un titre à elles.
  test('aucune histoire du soir ne rejoue une leçon', () {
    final lecons = {
      for (final f in Directory('assets/lessons').listSync().whereType<File>())
        if (!f.path.endsWith('index.json')) (jsonDecode(f.readAsStringSync()) as Map<String, dynamic>)['title'] as String,
    };
    for (final h in histoires) {
      expect(lecons.contains(h['titre']), isFalse, reason: h['titre'] as String);
    }
  });
}
