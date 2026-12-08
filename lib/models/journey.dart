import 'dart:convert';
import 'dart:math';

import 'curriculum.dart';
import 'game_stats.dart';
import 'progress.dart';
import '../content/contenu.dart';

/// Un niveau du chemin unique (la graine, la pousse…), terminé par un défi.
class Level {
  const Level({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.steps,
    this.chapterTitle,
    this.chapterText,
  });

  final String id;
  final String title;
  final String subtitle;

  /// Le chapitre de l'histoire de l'enfant que raconte ce niveau (docs/histoire/famille.md).
  final String? chapterTitle;
  final String? chapterText;

  /// Les étapes du niveau, le défi en dernier.
  final List<PathStep> steps;

  PathStep get challenge => steps.last;
  String get challengeKey => 'defi:$id';
  String get approvalKey => 'feu:$id';

  List<String> get lessonIds => [
        for (final s in steps)
          if (s.lessonId != null) s.lessonId!,
      ];

  /// Pour passer au niveau suivant : toutes les étapes (le défi les suit) et 75 % des missions
  /// du niveau validées par le parent (décidé le 8 décembre 2026).
  int get missionsNeeded => (lessonIds.length * 3 + 3) ~/ 4;

  int missionsValidated(Set<String> done) => lessonIds.where((id) => done.contains('mission:$id')).length;

  bool missionsOk(Set<String> done) => missionsValidated(done) >= missionsNeeded;

  factory Level.fromJson(Map<String, dynamic> j) {
    final id = j['id'] as String;
    final steps =
        (j['steps'] as List).map((s) => PathStep.fromJson(s as Map<String, dynamic>)).toList();
    final hasLesson = steps.any((s) => s.lessonId != null);
    steps.add(PathStep(
      title: j['challenge'] as String,
      // Le défi reprend les questions des leçons : sans leçon, il reste « bientôt ».
      challengeLevel: hasLesson ? id : null,
    ));
    return Level(
      id: id,
      title: j['title'] as String,
      subtitle: j['subtitle'] as String,
      steps: steps,
      chapterTitle: (j['chapter'] as Map<String, dynamic>?)?['title'] as String?,
      chapterText: (j['chapter'] as Map<String, dynamic>?)?['text'] as String?,
    );
  }
}

enum LevelStatus {
  /// Le niveau précédent n'est pas terminé.
  locked,

  /// L'enfant avance dans ce niveau.
  active,

  /// Défi réussi : il manque des missions validées par le parent (75 % du niveau).
  waitingParent,

  /// Défi réussi et missions validées (ou niveau ouvert par le parent).
  complete,
}

class LevelView {
  const LevelView(this.level, this.states, this.status, {this.behind = false});

  final Level level;
  final List<StopState> states;
  final LevelStatus status;

  /// Niveau ajouté au chemin avant celui où l'enfant est déjà arrivé (« à découvrir ») :
  /// il est ouvert, mais il ne bloque rien et ce n'est pas le niveau de l'enfant.
  final bool behind;
}

/// Calcule l'état de chaque étape du chemin.
/// Un niveau s'ouvre quand le précédent est terminé : défi réussi (donc toutes ses étapes)
/// ET 75 % de ses missions validées par le parent. Le parent peut aussi l'ouvrir lui-même.
/// [opened] : les niveaux que l'enfant a déjà ouverts une fois. Un niveau ouvert ne se
/// referme jamais, même si on ajoute plus tard un niveau avant lui (docs/conception/technique.md,
/// « Faire grandir le chemin »).
List<LevelView> computeJourney(List<Level> levels, Set<String> done,
    {bool unlockAll = false, Set<String> opened = const {}}) {
  final views = <LevelView>[];
  var previousComplete = true;
  for (var i = 0; i < levels.length; i++) {
    final level = levels[i];
    final unlocked = previousComplete || unlockAll || opened.contains(level.id);
    final states = unlocked
        ? computeStepStates(level.steps, done, unlockAll: unlockAll)
        : [for (final s in level.steps) s.isAvailable ? StopState.locked : StopState.soon];
    final LevelStatus status;
    if (!unlocked) {
      status = LevelStatus.locked;
    } else if (!level.challenge.isAvailable || !done.contains(level.challengeKey)) {
      status = LevelStatus.active;
    } else if (done.contains(level.approvalKey) || level.missionsOk(done)) {
      status = LevelStatus.complete;
    } else {
      status = LevelStatus.waitingParent;
    }
    final behind = status != LevelStatus.complete &&
        levels.skip(i + 1).any((later) => opened.contains(later.id));
    views.add(LevelView(level, states, status, behind: behind));
    previousComplete = status == LevelStatus.complete;
  }
  return views;
}

/// Le chemin d'un enfant, tel qu'il le voit. Retient au passage les niveaux qu'il a ouverts
/// lui-même (jamais ceux que le parent a débloqués pour essayer), pour qu'ils restent ouverts.
List<LevelView> journeyOf(List<Level> levels, ProgressStore store) {
  final opened = store.openedLevels;
  final mine = computeJourney(levels, store.done, opened: opened);
  store.rememberOpened([
    for (final v in mine)
      if (v.status != LevelStatus.locked) v.level.id,
  ]);
  return computeJourney(levels, store.done, unlockAll: store.unlockAll, opened: store.openedLevels);
}

/// Le niveau où en est l'enfant : le premier qu'il n'a pas terminé (défi réussi et feu vert),
/// sans compter les niveaux « à découvrir » ajoutés avant lui.
/// Même quand le parent a tout débloqué pour l'essayer, c'est bien son niveau à lui qui
/// s'affiche, pas le dernier niveau ouvert.
int currentLevelIndex(List<LevelView> views) {
  final i = views.indexWhere((v) => v.status != LevelStatus.complete && !v.behind);
  return i < 0 ? views.length - 1 : i;
}

/// Nombre de niveaux visibles sur la carte : les niveaux ouverts, pas ceux d'après.
/// Comme dans un jeu, l'enfant découvre le chemin au fur et à mesure.
int visibleLevelCount(List<LevelView> views) {
  final firstLocked = views.indexWhere((v) => v.status == LevelStatus.locked);
  return firstLocked < 0 ? views.length : firstLocked;
}

/// Les étapes d'un univers, pour la bibliothèque, avec leur état sur le chemin :
/// une étape déjà ouverte sur le chemin peut être revue.
/// Les niveaux encore fermés restent cachés, comme sur la carte.
List<(PathStep, StopState)> libraryStops(List<LevelView> views, String universe) {
  return [
    for (final v in views.take(visibleLevelCount(views)))
      for (var i = 0; i < v.level.steps.length; i++)
        if (v.level.steps[i].universe == universe)
          (
            v.level.steps[i],
            switch (v.states[i]) {
              StopState.current || StopState.open => StopState.open,
              final other => other,
            }
          ),
  ];
}

/// Choisit les questions du défi : au plus [max], au moins une par univers,
/// le reste au hasard. Elles restent dans l'ordre du chemin.
/// Un défi trop long fatigue un enfant de 6-7 ans (charte, principe 10).
List<T> pickForChallenge<T>(
  List<T> items,
  String Function(T) universeOf, {
  int max = 8,
  Random? random,
}) {
  if (items.length <= max) return List.of(items);
  final rnd = random ?? Random();
  final byUniverse = <String, List<T>>{};
  for (final item in items) {
    byUniverse.putIfAbsent(universeOf(item), () => []).add(item);
  }
  final picked = <T>[
    for (final list in byUniverse.values) list[rnd.nextInt(list.length)],
  ]..shuffle(rnd);
  if (picked.length > max) {
    picked.removeRange(max, picked.length);
  }
  final rest = items.where((i) => !picked.contains(i)).toList()..shuffle(rnd);
  picked.addAll(rest.take(max - picked.length));
  picked.sort((a, b) => items.indexOf(a).compareTo(items.indexOf(b)));
  return picked;
}

Future<List<Level>> parsePath(String json) async {
  final raw = jsonDecode(json) as Map<String, dynamic>;
  for (final l in raw['levels'] as List) {
    for (final s in (l as Map<String, dynamic>)['steps'] as List) {
      final step = s as Map<String, dynamic>;
      if (step['pause'] is String && step['niveau'] is int) {
        GameStats.pauseLevels[step['pause'] as String] = step['niveau'] as int;
      }
    }
  }
  return (raw['levels'] as List).map((l) => Level.fromJson(l as Map<String, dynamic>)).toList();
}

class JourneyRepository {
  static Future<List<Level>>? _cache;

  static Future<List<Level>> levels() =>
      _cache ??= Contenu.texte('assets/path.json').then(parsePath);

  static Future<Level?> level(String id) async {
    for (final l in await levels()) {
      if (l.id == id) return l;
    }
    return null;
  }

  /// Toutes les étapes d'un univers (hors défis), dans l'ordre du chemin.
  static Future<List<PathStep>> stepsOfUniverse(String universe) async => [
        for (final l in await levels())
          for (final s in l.steps)
            if (s.universe == universe) s,
      ];
}
