import 'dart:convert';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:explorateurs/content/contenu.dart';

/// Le pack de contenu (docs/conception/technique.md, « Le pack de contenu »).
void main() {
  final raw = File('assets/contenu.json').readAsStringSync();
  final manifeste = Manifeste.parse(raw);

  test('le manifeste se lit, avec sa version et son schéma', () {
    expect(manifeste.version, isNotEmpty);
    expect(manifeste.schema, 1);
    expect(manifeste.fichiers, isNotEmpty);
  });

  test('chaque fichier du manifeste existe, avec sa taille', () {
    for (final e in manifeste.fichiers.entries) {
      final f = File(e.key);
      expect(f.existsSync(), isTrue, reason: '${e.key} absent');
      expect(f.lengthSync(), e.value, reason: '${e.key} : relancer python3 tools/contenu.py');
    }
  });

  test('chaque fichier de contenu est dans le manifeste', () {
    for (final f in Directory('assets').listSync(recursive: true).whereType<File>()) {
      final chemin = f.path.replaceAll('\\', '/');
      if (chemin == 'assets/contenu.json' || chemin.split('/').last.startsWith('.')) continue;
      expect(manifeste.fichiers.keys, contains(chemin), reason: 'relancer python3 tools/contenu.py');
    }
  });

  test('le contenu du pack est déclaré dans l\'appli (pubspec.yaml)', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final dossiers = {for (final c in manifeste.fichiers.keys) c.substring(0, c.lastIndexOf('/') + 1)};
    for (final d in dossiers) {
      final declare = pubspec.contains('- $d\n') ||
          manifeste.fichiers.keys.where((c) => c.startsWith(d) && !c.substring(d.length).contains('/'))
              .every((c) => pubspec.contains('- $c\n'));
      expect(declare, isTrue, reason: '$d n\'est pas déclaré dans pubspec.yaml');
    }
  });

  test('un son du pack se joue depuis les fichiers embarqués', () {
    final s = const SourceEmbarquee().audio('assets/audio/chapitres/chapitre-graine.mp3') as AssetSource;
    expect(s.path, 'audio/chapitres/chapitre-graine.mp3');
  });

  test('les médias lourds ont une seule adresse de base', () {
    expect(Contenu.media('sira-khadija.mp4').toString(), '${Contenu.baseMedias}sira-khadija.mp4');
    expect(jsonDecode(raw)['note'], contains('tools/contenu.py'));
  });
}
