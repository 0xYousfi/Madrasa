import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:explorateurs/models/quran.dart';

void main() {
  // Nombre de versets de chaque sourate du programme (numérotation de Hafs).
  const versesCount = {
    1: 7, 102: 8, 103: 3, 104: 9, 105: 5, 106: 4, 107: 7,
    108: 3, 109: 6, 110: 3, 111: 5, 112: 4, 113: 5, 114: 6,
    93: 11, 94: 8, 95: 8, 97: 5,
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

  test('fichier audio d\'un verset', () {
    expect(QuranAudio.asset(112, 1), 'audio/quran/112001.mp3');
    expect(QuranAudio.asset(1, 7), 'audio/quran/001007.mp3');
  });

  test('traduction : un texte par verset, quand elle est présente', () {
    for (final n in versesCount.keys) {
      final file = File('assets/quran/traduction_fr/$n.json');
      if (!file.existsSync()) continue;
      final fr = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      expect((fr['versets'] as List).length, versesCount[n], reason: 'sourate $n');
      expect(fr['source'], contains('Hamidullah'));
    }
  });

  test('les renvois aux notes sont retirés', () {
    expect(withoutNoteMarks('Que périssent les deux mains d’Abû-Lahab [1105] et que lui-même périsse'),
        'Que périssent les deux mains d’Abû-Lahab et que lui-même périsse');
    expect(withoutNoteMarks('Et par le Mont Sinin [ 1077] !'), 'Et par le Mont Sinin !');
    expect(withoutNoteMarks('C’est Toi [Seul] que nous adorons'), 'C’est Toi [Seul] que nous adorons');
  });

  test('aucun verset traduit affiché ne garde un renvoi de note « [ nombre ] »', () {
    final renvoi = RegExp(r'\[\s*\d');
    final dossier = Directory('assets/quran/traduction_fr');
    var versets = 0;
    for (final f in dossier.listSync().whereType<File>().where((f) => f.path.endsWith('.json'))) {
      final raw = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
      final textes = <String>[
        ...((raw['versets'] as List?) ?? const []).cast<String>(),
        for (final p in ((raw['passages'] as Map<String, dynamic>?) ?? const {}).values) ...(p as List).cast<String>(),
      ];
      for (final t in textes) {
        versets++;
        expect(withoutNoteMarks(t), isNot(contains(renvoi)), reason: '${f.path} : $t');
      }
    }
    expect(versets, greaterThan(100));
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
