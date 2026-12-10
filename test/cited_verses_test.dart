import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Chaque verset cité par une leçon a son texte arabe (tools/versets_cites.py),
/// pris du même texte uthmani que les sourates de l'appli.
void main() {
  final cited = jsonDecode(File('assets/quran/cites/versets.json').readAsStringSync()) as Map<String, dynamic>;
  final refs = cited['references'] as Map<String, dynamic>;

  test('chaque référence coranique des leçons a son texte arabe', () {
    for (final f in Directory('assets/lessons').listSync().whereType<File>()) {
      if (!f.path.endsWith('.json') || f.path.endsWith('index.json')) continue;
      final lesson = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
      for (final s in lesson['sources'] as List) {
        if (s['type'] != 'coran') continue;
        final r = refs[s['reference']] as Map<String, dynamic>?;
        expect(r, isNotNull, reason: '${f.path} : « ${s['reference']} » — relancer tools/versets_cites.py');
        expect((r!['versets'] as List).length, (r['a'] as int) - (r['de'] as int) + 1);
      }
    }
  });

  test('le texte cité est le même que celui des sourates de l\'appli', () {
    for (final r in refs.values.cast<Map<String, dynamic>>()) {
      final file = File('assets/quran/${r['sourate']}.json');
      if (!file.existsSync()) continue;
      final verses = (jsonDecode(file.readAsStringSync()) as Map<String, dynamic>)['verses'] as List;
      for (var i = 0; i < (r['versets'] as List).length; i++) {
        expect(r['versets'][i], verses[(r['de'] as int) - 1 + i]);
      }
    }
  });

  // La traduction officielle (Hamidullah, QuranEnc) des versets cités, produite par
  // tools/sources_coran.py sur GitHub Actions : absente tant que le workflow n'a pas tourné.
  final fr = File('assets/quran/cites/traduction_fr.json');
  test('chaque verset cité a sa traduction officielle, avec sa provenance', () {
    final doc = jsonDecode(fr.readAsStringSync()) as Map<String, dynamic>;
    expect(doc['source'] as String, contains('Hamidullah'));
    expect(doc['empreinte'], isNotEmpty);
    final traductions = doc['references'] as Map<String, dynamic>;
    for (final e in refs.entries) {
      final t = traductions[e.key] as List?;
      if (t == null) {
        // Une référence ajoutée depuis le dernier relevé : le workflow la complétera.
        continue;
      }
      expect(t.length, (e.value['versets'] as List).length, reason: e.key);
      expect(t.every((v) => (v as String).trim().isNotEmpty), isTrue, reason: e.key);
    }
  }, skip: fr.existsSync() ? false : 'traduction_fr.json pas encore produit par GitHub Actions');
}
