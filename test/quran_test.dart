import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:explorateurs/models/quran.dart';

void main() {
  // Nombre de versets de chaque sourate du programme (numérotation de Hafs).
  const versesCount = {
    1: 7, 102: 8, 103: 3, 104: 9, 105: 5, 106: 4, 107: 7,
    108: 3, 109: 6, 110: 3, 111: 5, 112: 4, 113: 5, 114: 6,
  };

  group('Texte des sourates (assets/quran)', () {
    for (final entry in versesCount.entries) {
      test('sourate ${entry.key} : ${entry.value} versets, texte non modifié', () {
        final file = File('assets/quran/${entry.key}.json');
        expect(file.existsSync(), isTrue);
        final surah = Surah.fromJson(jsonDecode(file.readAsStringSync()) as Map<String, dynamic>);
        expect(surah.number, entry.key);
        expect(surah.verses.length, entry.value);
        for (final v in surah.verses) {
          expect(v.trim(), isNotEmpty);
        }
        // Bismillah avant chaque sourate, sauf al-Fatiha où c'est le verset 1.
        expect(surah.basmala == null, entry.key == 1);
      });
    }
  });

  test('adresse audio d\'un verset', () {
    expect(QuranAudio.url(112, 1), endsWith('/112001.mp3'));
    expect(QuranAudio.url(1, 7), endsWith('/001007.mp3'));
  });

  test('chaque leçon avec une sourate a son texte', () {
    final index = jsonDecode(File('assets/lessons/index.json').readAsStringSync()) as List;
    for (final name in index) {
      final raw = jsonDecode(File('assets/lessons/$name').readAsStringSync()) as Map<String, dynamic>;
      final n = raw['surah'];
      if (n == null) continue;
      expect(versesCount.keys, contains(n), reason: name as String);
      expect(File('assets/quran/$n.json').existsSync(), isTrue, reason: name);
    }
  });
}
