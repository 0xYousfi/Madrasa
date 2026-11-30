import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

/// Une étape du parcours d'un univers (voir `assets/curriculum.json`).
/// Une étape sans leçon ni jeu est prévue mais pas encore écrite : elle s'affiche « bientôt ».
class PathStep {
  const PathStep({required this.title, this.lessonId, this.game});

  final String title;
  final String? lessonId;
  final String? game;

  /// Clé enregistrée dans la progression, ou null si l'étape n'est pas encore écrite.
  String? get key => lessonId ?? (game != null ? 'jeu:$game' : null);

  bool get isAvailable => key != null;

  factory PathStep.fromJson(Map<String, dynamic> j) => PathStep(
        title: j['title'] as String,
        lessonId: j['lesson'] as String?,
        game: j['game'] as String?,
      );
}

enum StopState { done, current, open, locked, soon }

/// Déblocage dans l'ordre : la première étape disponible non terminée est « en cours »,
/// les suivantes sont verrouillées (sauf si le parent a tout débloqué).
/// Les étapes pas encore écrites (« bientôt ») ne bloquent pas le parcours.
List<StopState> computeStepStates(List<PathStep> steps, Set<String> done,
    {bool unlockAll = false}) {
  var currentGiven = false;
  final states = <StopState>[];
  for (final s in steps) {
    if (!s.isAvailable) {
      states.add(StopState.soon);
    } else if (done.contains(s.key)) {
      states.add(StopState.done);
    } else if (!currentGiven) {
      currentGiven = true;
      states.add(StopState.current);
    } else {
      states.add(unlockAll ? StopState.open : StopState.locked);
    }
  }
  return states;
}

/// Nombre d'étapes terminées et disponibles d'un univers.
({int done, int available}) countProgress(List<PathStep> steps, Set<String> done) {
  final available = steps.where((s) => s.isAvailable).toList();
  return (done: available.where((s) => done.contains(s.key)).length, available: available.length);
}

class CurriculumRepository {
  static Future<Map<String, List<PathStep>>>? _cache;

  static Future<Map<String, List<PathStep>>> all() => _cache ??= _load();

  static Future<Map<String, List<PathStep>>> _load() async {
    final raw = jsonDecode(await rootBundle.loadString('assets/curriculum.json'))
        as Map<String, dynamic>;
    return parseCurriculum(raw);
  }

  static Future<List<PathStep>> of(String universe) async => (await all())[universe] ?? const [];
}

Map<String, List<PathStep>> parseCurriculum(Map<String, dynamic> raw) => {
      for (final e in raw.entries)
        e.key: (e.value as List).map((s) => PathStep.fromJson(s as Map<String, dynamic>)).toList(),
    };
