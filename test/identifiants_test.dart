import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Règles de l'Architecte (agents/architecte.md) : les identifiants publiés sont éternels,
/// et les fichiers restent dans leur budget de taille.
Set<String> identifiantsDuContenu() {
  final path = jsonDecode(File('assets/path.json').readAsStringSync()) as Map<String, dynamic>;
  final frise = jsonDecode(File('assets/frise.json').readAsStringSync()) as Map<String, dynamic>;
  final soir = jsonDecode(File('assets/histoires_soir.json').readAsStringSync()) as Map<String, dynamic>;
  return {
    for (final l in path['levels'] as List) ...[
      'niveau:${l['id']}',
      for (final s in l['steps'] as List) ...[
        if (s['lesson'] != null) 'lecon:${s['lesson']}',
        if (s['pause'] != null) 'pause:${s['pause']}',
      ],
    ],
    for (final r in frise['recits'] as List)
      for (final e in r['episodes'] as List) 'episode:${e['id']}',
    for (final h in soir['histoires'] as List) 'histoire:${h['id']}',
  };
}

void main() {
  final publies = {
    for (final l in File('test/identifiants_publies.txt').readAsLinesSync())
      if (l.trim().isNotEmpty && !l.startsWith('#')) l.trim(),
  };
  final contenu = identifiantsDuContenu();

  test('aucun identifiant publié ne disparaît (la progression des enfants en dépend)', () {
    for (final id in publies) {
      expect(contenu, contains(id), reason: '$id a disparu ou changé de nom');
    }
  });

  test('tout nouvel identifiant est ajouté à la liste des identifiants publiés', () {
    for (final id in contenu) {
      expect(publies, contains(id), reason: 'ajoute « $id » à test/identifiants_publies.txt');
    }
  });

  test('chaque identifiant n\'est utilisé qu\'une fois sur le chemin', () {
    final path = jsonDecode(File('assets/path.json').readAsStringSync()) as Map<String, dynamic>;
    final vus = <String>[];
    for (final l in path['levels'] as List) {
      vus.add('niveau:${l['id']}');
      for (final s in l['steps'] as List) {
        if (s['lesson'] != null) vus.add('lecon:${s['lesson']}');
        if (s['pause'] != null) vus.add('pause:${s['pause']}');
      }
    }
    expect(vus.length, vus.toSet().length);
  });

  group('Budgets de taille', () {
    int taille(String dossier, String ext) => Directory(dossier)
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith(ext))
        .fold(0, (m, f) => f.lengthSync() > m ? f.lengthSync() : m);

    test('une vidéo pèse au plus 4 Mo', () {
      expect(taille('web/videos', '.mp4'), lessThanOrEqualTo(4 * 1024 * 1024));
    });

    test('une histoire du soir pèse au plus 1 Mo', () {
      expect(taille('assets/audio/soir', '.mp3'), lessThanOrEqualTo(1024 * 1024));
    });

    test('le contenu embarqué dans l\'appli pèse au plus 40 Mo', () {
      final total = Directory('assets')
          .listSync(recursive: true)
          .whereType<File>()
          .fold<int>(0, (s, f) => s + f.lengthSync());
      expect(total, lessThanOrEqualTo(40 * 1024 * 1024));
    });

    test('aucun fichier de code ne dépasse 400 lignes (sauf ceux à découper, listés)', () {
      // À découper : la liste ne doit que rétrécir (agents/architecte.md, règle 3).
      const aDecouper = {'lib/screens/bedtime_screen.dart', 'lib/widgets/journey_map.dart',
          'lib/screens/parents_screen.dart', 'lib/screens/games/catch_game_screen.dart',
          'lib/screens/games/cube_game_screen.dart', 'lib/screens/home_screen.dart',
          'lib/screens/universe_map_screen.dart', 'lib/screens/games/maze_game_screen.dart'};
      for (final f in Directory('lib').listSync(recursive: true).whereType<File>()) {
        if (!f.path.endsWith('.dart') || aDecouper.contains(f.path)) continue;
        expect(f.readAsLinesSync().length, lessThanOrEqualTo(400), reason: f.path);
      }
    });
  });
}
