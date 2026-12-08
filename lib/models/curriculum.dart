/// Une étape du chemin (voir `assets/path.json`).
/// Une étape sans leçon, jeu ni défi est prévue mais pas encore écrite : elle s'affiche « bientôt ».
class PathStep {
  const PathStep({
    required this.title,
    this.universe,
    this.lessonId,
    this.game,
    this.pause,
    this.atelier,
    this.challengeLevel,
  });

  final String title;

  /// Univers de l'étape (sa couleur), null pour un défi.
  final String? universe;
  final String? lessonId;
  final String? game;

  /// Pause-jeu sur le chemin (un jeu de l'esprit) : son identifiant, unique sur le chemin.
  final String? pause;

  bool get isPause => pause != null;

  /// Atelier d'arabe (assets/arabe/ateliers.json) : des exercices courts, avec la voix.
  final String? atelier;

  bool get isAtelier => atelier != null;

  /// Pour un défi de fin de niveau : l'identifiant du niveau.
  final String? challengeLevel;

  bool get isChallenge => challengeLevel != null;

  /// Clé enregistrée dans la progression, ou null si l'étape n'est pas encore écrite.
  String? get key =>
      lessonId ??
      (atelier != null ? 'atelier:$atelier' : null) ??
      (pause != null
          ? 'pause:$pause'
          : (game != null ? 'jeu:$game' : (challengeLevel != null ? 'defi:$challengeLevel' : null)));

  bool get isAvailable => key != null;

  factory PathStep.fromJson(Map<String, dynamic> j) => PathStep(
        title: j['title'] as String,
        universe: j['universe'] as String?,
        lessonId: j['lesson'] as String?,
        game: j['game'] as String?,
        pause: j['pause'] as String?,
        atelier: j['atelier'] as String?,
      );
}

enum StopState { done, current, open, locked, soon }

/// Déblocage dans l'ordre : la première étape disponible non terminée est « en cours »,
/// les suivantes sont verrouillées (sauf si le parent a tout débloqué).
/// Les étapes pas encore écrites (« bientôt ») ne bloquent pas le chemin.
List<StopState> computeStepStates(List<PathStep> steps, Set<String> done,
    {bool unlockAll = false}) {
  var currentGiven = false;
  final states = <StopState>[];
  // Une étape (leçon ou pause-jeu) ajoutée sur un bout de chemin déjà parcouru ne bloque pas
  // l'enfant : elle reste ouverte, et l'enfant continue là où il en était
  // (docs/conception/technique.md, « Faire grandir le chemin »).
  final lastDone = steps.lastIndexWhere((s) => !s.isPause && s.isAvailable && done.contains(s.key));
  for (var i = 0; i < steps.length; i++) {
    final s = steps[i];
    if (!s.isAvailable) {
      states.add(StopState.soon);
    } else if (done.contains(s.key)) {
      states.add(StopState.done);
    } else if (i < lastDone) {
      states.add(StopState.open);
    } else if (!currentGiven) {
      currentGiven = true;
      states.add(StopState.current);
    } else {
      states.add(unlockAll ? StopState.open : StopState.locked);
    }
  }
  return states;
}

/// Nombre d'étapes terminées et disponibles.
({int done, int available}) countProgress(List<PathStep> steps, Set<String> done) {
  final available = steps.where((s) => s.isAvailable).toList();
  return (done: available.where((s) => done.contains(s.key)).length, available: available.length);
}
