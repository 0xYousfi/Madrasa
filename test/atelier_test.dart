import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:explorateurs/models/atelier.dart';
import 'package:explorateurs/models/progress.dart';
import 'package:explorateurs/models/revision.dart';
import 'package:explorateurs/models/trace_score.dart';
import 'dart:ui' show Offset;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Les ateliers d'arabe (docs/arabe/programme.md) : le contenu, les voix, les exercices.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => SharedPreferences.setMockInitialValues({}));

  final arabe = Arabe.parse(
    File('assets/arabe/lettres.json').readAsStringSync(),
    File('assets/arabe/ateliers.json').readAsStringSync(),
  );

  test('les 28 lettres, chacune avec sa leçon et ses trois syllabes', () {
    expect(arabe.lettres.length, 28);
    for (final l in arabe.lettres) {
      expect(File('assets/lessons/${l.lecon}.json').existsSync(), isTrue, reason: l.id);
      expect(l.syllabes.keys.toSet(), {'a', 'i', 'u'}, reason: l.id);
    }
  });

  test('chaque atelier est sur le chemin, une fois, et chaque atelier du chemin existe', () {
    final path = jsonDecode(File('assets/path.json').readAsStringSync()) as Map<String, dynamic>;
    final surLeChemin = [
      for (final l in path['levels'] as List)
        for (final s in (l as Map)['steps'] as List)
          if ((s as Map)['atelier'] != null) s['atelier'] as String,
    ];
    expect(surLeChemin.toSet().length, surLeChemin.length);
    expect(surLeChemin.toSet(), {for (final a in arabe.ateliers) a.id});
    for (final a in arabe.ateliers) {
      for (final n in a.nouvelles) {
        expect(arabe.lettre(n), isNotNull, reason: '${a.id} : $n');
      }
    }
  });

  test('les ateliers suivent les leçons : une lettre n\'est travaillée qu\'après sa leçon', () {
    final path = jsonDecode(File('assets/path.json').readAsStringSync()) as Map<String, dynamic>;
    final vues = <String>{};
    for (final l in path['levels'] as List) {
      for (final s in (l as Map)['steps'] as List) {
        if ((s as Map)['lesson'] != null) vues.add(s['lesson'] as String);
        final id = s['atelier'] as String?;
        if (id == null) continue;
        for (final lettre in arabe.connuesA(arabe.atelier(id)!)) {
          expect(vues, contains(lettre.lecon), reason: '$id : ${lettre.lettre} avant sa leçon');
        }
      }
    }
  });

  test('chaque son a sa voix (provisoire) : lettres, syllabes, mots, consignes', () {
    for (final l in arabe.lettres) {
      expect(File('medias/audio/${l.voixNom}').existsSync(), isTrue, reason: l.voixNom);
      for (final v in ['a', 'i', 'u']) {
        expect(File('medias/audio/${l.son(v)}').existsSync(), isTrue, reason: l.son(v));
      }
    }
    for (final m in arabe.mots) {
      expect(File('medias/audio/${m.voix}').existsSync(), isTrue, reason: m.voix);
      expect(File('medias/audio/${m.voixSens}').existsSync(), isTrue, reason: m.voixSens);
    }
    final code = File('lib/models/atelier.dart').readAsStringSync() +
        File('lib/screens/atelier_screen.dart').readAsStringSync() +
        File('lib/widgets/tracage.dart').readAsStringSync();
    for (final m in RegExp(r"questions/atelier-[a-z-]+\.mp3").allMatches(code)) {
      expect(File('medias/audio/${m.group(0)}').existsSync(), isTrue, reason: m.group(0));
    }
  });

  test('chaque atelier donne 7 exercices, une seule bonne réponse, sans piège à l\'oreille', () async {
    await progressStore.load(profileId: 'at1');
    for (final def in arabe.ateliers) {
      for (var graine = 0; graine < 5; graine++) {
        final ex = Exercices(arabe, arabe.connuesA(def),
            focus: [for (final n in def.nouvelles) arabe.lettre(n)!], voyelles: def.voyelles, hasard: Random(graine));
        final serie = ex.serie(def, arabe.exercices);
        expect(serie.length, arabe.exercices, reason: def.id);
        for (final q in serie) {
          expect(q.choix.where((c) => c.juste).length, 1, reason: '${def.id} : ${q.prompt}');
          expect(q.choix.map((c) => c.texte).toSet().length, q.choix.length, reason: '${def.id} : ${q.prompt}');
          if (q.prompt.startsWith('Écoute, et touche la bonne lettre')) {
            final lettres = [for (final c in q.choix) arabe.lettres.firstWhere((l) => l.lettre == c.texte)];
            expect(lettres.map((l) => l.oreille).toSet().length, lettres.length, reason: def.id);
          }
        }
      }
    }
  });

  test('une lettre ratée revient le lendemain, une lettre sue s\'espace', () async {
    await progressStore.load(profileId: 'at2');
    final jour = DateTime(2026, 12, 9, 17);
    revisions.repondreLettre('ba', juste: false, now: jour);
    revisions.repondreLettre('ta', juste: true, now: jour);
    final demain = jour.add(const Duration(days: 1));
    expect(revisions.lettresDues(demain), ['ba']);
    expect(revisions.boiteLettre('ta'), 1);
    expect(revisions.lettresDues(jour.add(const Duration(days: 3))), containsAll(['ba', 'ta']));
  });

  group('« Je trace » : le tracé suit-il la lettre ?', () {
    // Une lettre « alif » : un trait vertical au milieu d'une grille de 20 × 20 cases de 10 px.
    const n = 20;
    final encre = [for (var y = 0; y < n; y++) for (var x = 0; x < n; x++) x == 10 && y >= 3 && y <= 16];
    ScoreTrace score(List<List<Offset>> traits) =>
        scoreTrace(encre: encre, colonnes: n, lignes: n, cote: 10, traits: traits, rayon: 9);

    test('un trait qui suit la lettre est réussi', () {
      expect(score([[const Offset(105, 30), const Offset(105, 165)]]).reussi, isTrue);
    });

    test('un trait un peu à côté reste juste (un gros doigt d\'enfant)', () {
      expect(score([[const Offset(113, 35), const Offset(112, 160)]]).reussi, isTrue);
    });

    test('la moitié de la lettre ne suffit pas', () {
      expect(score([[const Offset(105, 30), const Offset(105, 90)]]).reussi, isFalse);
    });

    test('gribouiller partout ne marche pas', () {
      final zigzag = [for (var y = 0; y < 20; y++) Offset(y.isEven ? 5 : 195, y * 10.0)];
      expect(score([zigzag]).reussi, isFalse);
    });
  });
}
