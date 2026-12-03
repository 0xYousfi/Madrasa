import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Le Coran du soir : petites sourates et passages en alternance, jamais ce que
/// les invocations du coucher récitent déjà.
void main() {
  final d = jsonDecode(File('assets/coran_du_soir.json').readAsStringSync()) as Map<String, dynamic>;
  final soirs = (d['soirs'] as List).cast<Map<String, dynamic>>();

  test('une petite sourate et un passage, à tour de rôle', () {
    expect(soirs.length, greaterThanOrEqualTo(14));
    for (var i = 0; i + 1 < soirs.length - 2; i++) {
      expect(soirs[i]['type'] == soirs[i + 1]['type'], isFalse, reason: 'soirs ${i + 1} et ${i + 2}');
    }
  });

  test('jamais al-Ikhlas, al-Falaq, an-Nas ni Ayat al-Kursi', () {
    for (final s in soirs) {
      expect([112, 113, 114], isNot(contains(s['sourate'])));
      if (s['sourate'] == 2) {
        expect((s['de'] as int) <= 255 && 255 <= (s['a'] as int), isFalse);
      }
    }
  });

  test('chaque soir a son texte arabe, son message et sa source', () {
    for (final s in soirs) {
      expect((s['message'] as String).trim(), isNotEmpty);
      expect((s['source'] as String), contains("as-Sa'di"));
      if (s['type'] == 'sourate') {
        expect(File('assets/quran/${s['sourate']}.json').existsSync(), isTrue, reason: '${s['sourate']}');
      } else {
        final n = (s['a'] as int) - (s['de'] as int) + 1;
        expect((s['versets'] as List).length, n, reason: '${s['sourate']}:${s['de']}');
      }
    }
  });

  test('la traduction des passages, quand elle est là, a un texte par verset', () {
    final f = File('assets/quran/traduction_fr/passages.json');
    if (!f.existsSync()) return;
    final fr = (jsonDecode(f.readAsStringSync()) as Map<String, dynamic>)['passages'] as Map<String, dynamic>;
    for (final s in soirs.where((s) => s['type'] == 'passage')) {
      final key = '${s['sourate']}:${s['de']}-${s['a']}';
      expect((fr[key] as List).length, (s['versets'] as List).length, reason: key);
    }
  });
}
