import 'journey.dart';

/// Ce que montre l'arbre d'un enfant, calculé à partir de sa progression.
/// - une feuille par leçon terminée, sur la branche de son univers ;
/// - une fleur par mission validée par le parent (clés « mission:… ») ;
/// - un fruit par univers dont toutes les leçons écrites sont terminées.
/// L'arbre ne perd jamais rien : il ne dépend que de ce qui est fait.
class TreeStats {
  const TreeStats({
    required this.leaves,
    required this.flowers,
    required this.fruits,
    required this.byUniverse,
  });

  final int leaves;
  final int flowers;
  final int fruits;

  /// Univers → nombre de leçons terminées (dans l'ordre du chemin).
  final Map<String, int> byUniverse;

  static const empty = TreeStats(leaves: 0, flowers: 0, fruits: 0, byUniverse: {});

  /// Taille de l'arbre, de 0 (graine) à 4 (arbre qui donne des fruits).
  int get stage => switch (leaves) {
        0 => 0,
        < 6 => 1,
        < 15 => 2,
        < 40 => 3,
        _ => 4,
      };

  static const stageNames = ['Une graine', 'Une pousse', 'Un arbuste', 'Un jeune arbre', 'Un grand arbre'];

  String get stageName => stageNames[stage];

  factory TreeStats.of(List<Level> levels, Set<String> done) {
    final byUniverse = <String, int>{};
    final total = <String, int>{};
    for (final l in levels) {
      for (final s in l.steps) {
        final u = s.universe;
        final id = s.lessonId;
        if (u == null || id == null) continue;
        total[u] = (total[u] ?? 0) + 1;
        byUniverse.putIfAbsent(u, () => 0);
        if (done.contains(id)) byUniverse[u] = byUniverse[u]! + 1;
      }
    }
    final leaves = byUniverse.values.fold<int>(0, (a, b) => a + b);
    final fruits = total.entries.where((e) => e.value > 0 && byUniverse[e.key] == e.value).length;
    final flowers = done.where((k) => k.startsWith('mission:')).length;
    return TreeStats(leaves: leaves, flowers: flowers, fruits: fruits, byUniverse: byUniverse);
  }
}
