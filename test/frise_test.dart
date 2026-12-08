import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:explorateurs/models/frise.dart';
import 'package:explorateurs/models/journey.dart';
import 'package:explorateurs/models/progress.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// La frise du temps (docs/chemin.md) et les histoires de Papi (docs/histoire/famille.md).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final frise = Frise.parse(File('assets/frise.json').readAsStringSync());

  test('chaque épisode a sa leçon sur le chemin, et chaque récit suit l\'ordre du chemin', () async {
    final levels = await parsePath(File('assets/path.json').readAsStringSync());
    final lessons = [for (final l in levels) ...l.lessonIds];
    expect(frise.strands.length, 2);
    for (final s in frise.strands) {
      var last = -1;
      for (final e in s.episodes) {
        if (e.lessonId == null) continue;
        final i = lessons.indexOf(e.lessonId!);
        expect(i, greaterThanOrEqualTo(0), reason: '${e.id} : ${e.lessonId} absente du chemin');
        expect(i, greaterThan(last), reason: '${s.id} : ${e.id} arrive trop tôt sur le chemin');
        last = i;
      }
    }
  });

  test('les histoires de Papi existent', () {
    final raw = jsonDecode(File('assets/histoires_soir.json').readAsStringSync()) as Map<String, dynamic>;
    final ids = {for (final h in raw['histoires'] as List) (h as Map<String, dynamic>)['id']};
    for (final id in frise.storyIds) {
      expect(ids, contains(id));
      expect(File('medias/audio/soir/$id.mp3').existsSync(), isTrue, reason: id);
    }
  });

  test('chaque niveau ouvre un chapitre de l\'histoire', () async {
    for (final l in await parsePath(File('assets/path.json').readAsStringSync())) {
      expect(l.chapterTitle, isNotNull, reason: l.id);
      expect(l.chapterText, isNotNull, reason: l.id);
    }
  });

  test('Papi raconte les épisodes vécus, dans l\'ordre du chemin', () {
    const f = Frise([
      Strand(id: 'a', title: 'A', episodes: [
        Episode(id: 'adam', title: 'Adam', lessonId: 'l2', storyId: 'h-adam'),
        Episode(id: 'nouh', title: 'Nouh', lessonId: 'l4', storyId: 'h-nouh'),
      ]),
      Strand(id: 'b', title: 'B', episodes: [
        Episode(id: 'naissance', title: 'Naissance', lessonId: 'l3', storyId: 'h-naissance'),
        Episode(id: 'halima', title: 'Halima', lessonId: 'l5'),
      ]),
    ]);
    expect(f.papiQueue(['l1', 'l2', 'l3', 'l4', 'l5'], {'l2', 'l3', 'l5'}), ['h-adam', 'h-naissance']);
  });

  test('un épisode par soir, le même toute la soirée, sans rien répéter', () async {
    SharedPreferences.setMockInitialValues({});
    final p = ProgressStore();
    await p.load(profileId: 'a');
    final soir = DateTime(2026, 12, 7, 20);
    final q = ['h-adam', 'h-naissance'];
    expect(p.papiNext(q, soir), 'h-adam');
    expect(p.papiStory(q, soir), 'h-adam');
    expect(p.papiStory(q, soir.add(const Duration(hours: 1))), 'h-adam');
    expect(p.papiStory(q, soir.add(const Duration(days: 1))), 'h-naissance');
    expect(p.papiStory(q, soir.add(const Duration(days: 2))), isNull, reason: 'tout est raconté : histoire bonus');
    expect(p.papiStory([...q, 'h-nouh'], soir.add(const Duration(days: 3))), 'h-nouh');
    await p.load(profileId: 'b');
    expect(p.papiNext(q, soir), 'h-adam', reason: 'chaque enfant a son Papi');
  });

  test('une soirée sans histoire ne bloque pas celle débloquée ensuite', () async {
    SharedPreferences.setMockInitialValues({});
    final p = ProgressStore();
    await p.load(profileId: 'c');
    final soir = DateTime(2026, 12, 8, 18);
    // L'enfant ouvre l'histoire du soir avant d'avoir fait une leçon de la frise…
    expect(p.papiStory(const [], soir), isNull);
    // … puis fait la leçon d'Adam le même soir : Papi l'annonce et la raconte.
    expect(p.papiNext(const ['h-adam'], soir.add(const Duration(minutes: 30))), 'h-adam');
    expect(p.papiStory(const ['h-adam'], soir.add(const Duration(minutes: 40))), 'h-adam');
  });
}
