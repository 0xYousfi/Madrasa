import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'profiles.dart';
import 'progress.dart';

/// Les jeux de l'esprit (docs/jeux/programme.md) : pour chaque enfant et chaque jeu,
/// le niveau, les records et l'historique des parties. Enregistré avec la progression
/// du profil (clé « p.<profil>.jeux »).
class GameStats extends ChangeNotifier {
  static const base = 'jeux';

  /// Niveau de départ selon l'âge du profil.
  static int startLevel(AgeBand age) => switch (age) {
        AgeBand.petits => 1,
        AgeBand.moyens => 2,
        AgeBand.grands => 3,
      };

  /// La règle commune : 3 parties réussies de suite → niveau au-dessus ;
  /// 2 parties ratées de suite → niveau en dessous.
  static ({int level, int okStreak, int koStreak}) next(
      {required int level, required int okStreak, required int koStreak, required bool ok, required int maxLevel}) {
    var oks = ok ? okStreak + 1 : 0;
    var kos = ok ? 0 : koStreak + 1;
    var l = level;
    if (oks >= 3 && l < maxLevel) {
      l++;
      oks = 0;
    } else if (kos >= 2 && l > 1) {
      l--;
      kos = 0;
    }
    return (level: l, okStreak: oks, koStreak: kos);
  }

  Map<String, dynamic> _all() {
    final prefs = progressStore.prefs;
    final raw = prefs?.getString(ProgressStore.keyFor(progressStore.profileId, base));
    if (raw == null) return {};
    try {
      return (jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return {};
    }
  }

  void _save(Map<String, dynamic> all) {
    progressStore.prefs?.setString(ProgressStore.keyFor(progressStore.profileId, base), jsonEncode(all));
    notifyListeners();
  }

  AgeBand get _age => profileStore.active?.age ?? AgeBand.moyens;

  /// Nombre de niveaux de chaque jeu (docs/jeux/programme.md, « La difficulté par étape »).
  static const maxLevels = {'paires': 12, 'dattes': 12, 'cubes': 12, 'labyrinthe': 12, 'cube': 5, 'lanterne': 12, 'echo': 12};
  static int maxOf(String game) => maxLevels[game] ?? 5;

  /// Le niveau de chaque pause-jeu du chemin (champ « niveau » de assets/path.json),
  /// enregistré quand le chemin est lu.
  static final pauseLevels = <String, int>{};

  /// Le plancher donné par le chemin : le niveau de la plus haute pause-jeu déjà jouée,
  /// et au moins un palier toutes les 16 leçons faites.
  /// Plus l'enfant avance sur le chemin, plus les jeux de la salle commencent haut.
  static int pathFloor(Set<String> done, int maxLevel) {
    final lessons = done.where((k) => !k.contains(':')).length;
    var floor = 1 + lessons ~/ 16;
    for (final k in done) {
      if (!k.startsWith('pause:')) continue;
      final l = pauseLevels[k.substring(6)];
      if (l != null && l > floor) floor = l;
    }
    return floor.clamp(1, maxLevel);
  }

  /// Le niveau d'une partie : celui de la pause-jeu si elle vient du chemin (un cran plus
  /// doux tous les 2 échecs de suite à cette pause, pour ne jamais bloquer l'enfant),
  /// sinon le niveau adaptatif de l'enfant.
  int levelFor(String game, String? pause) {
    final base = pause == null ? null : pauseLevels[pause];
    if (base == null) return levelOf(game);
    final g = _all()[game] as Map<String, dynamic>?;
    final ko = ((g?['pauses'] as Map<String, dynamic>?)?[pause] as int?) ?? 0;
    return (base - ko ~/ 2).clamp(1, maxOf(game));
  }

  /// Le niveau actuel de l'enfant à ce jeu : son niveau adaptatif, relevé une fois
  /// à chaque nouveau palier du chemin (ensuite, il peut redescendre s'il peine).
  /// Le plus haut niveau atteint dans un jeu de la salle de jeux (pour les trésors).
  int niveauAtteint(String game) => ((_all()[game] as Map<String, dynamic>?)?['level'] as int?) ?? 0;

  int levelOf(String game, {int? maxLevel}) {
    final max = maxLevel ?? maxOf(game);
    final all = _all();
    final g = Map<String, dynamic>.from((all[game] as Map<String, dynamic>?) ?? {});
    var l = (g['level'] as int?) ?? startLevel(_age);
    final floor = pathFloor(progressStore.done, max);
    if (floor > ((g['floor'] as int?) ?? 0)) {
      l = math.max(l, floor);
      g
        ..['level'] = l
        ..['floor'] = floor;
      all[game] = g;
      // Enregistré sans prévenir les écrans : on est peut-être en train de les dessiner.
      progressStore.prefs?.setString(ProgressStore.keyFor(progressStore.profileId, base), jsonEncode(all));
    }
    return l.clamp(1, max);
  }

  /// Le record à ce niveau (null : jamais joué).
  int? recordOf(String game, int level) {
    final g = _all()[game] as Map<String, dynamic>?;
    return (g?['best'] as Map<String, dynamic>?)?['$level'] as int?;
  }

  /// Victoires de suite au niveau actuel (3 font passer au niveau suivant).
  int streakOf(String game) => ((_all()[game] as Map<String, dynamic>?)?['ok'] as int?) ?? 0;

  /// Nombre de parties jouées à ce jeu.
  int playedOf(String game) => ((_all()[game] as Map<String, dynamic>?)?['hist'] as List?)?.length ?? 0;

  /// Enregistre une partie. [lowerIsBetter] : le record est le plus petit score (les essais
  /// aux paires), sinon le plus grand (les dattes). Renvoie le nouveau niveau, si c'est un
  /// record, et le changement de niveau (-1, 0 ou +1).
  /// Une partie de pause-jeu ([pause]) garde le niveau fixé par le chemin : elle ne change
  /// pas le niveau adaptatif, sauf pour le relever quand l'enfant gagne à un niveau plus haut.
  ({int level, bool record, int change}) recordGame(String game,
      {required int level,
      required bool ok,
      required int score,
      bool lowerIsBetter = false,
      int? maxLevel,
      String? pause}) {
    final max = maxLevel ?? maxOf(game);
    final all = _all();
    final g = Map<String, dynamic>.from((all[game] as Map<String, dynamic>?) ?? {});
    final best = Map<String, dynamic>.from((g['best'] as Map<String, dynamic>?) ?? {});
    final old = best['$level'] as int?;
    final isRecord = old == null || (lowerIsBetter ? score < old : score > old);
    if (isRecord) best['$level'] = score;
    final n = next(
        level: level,
        okStreak: (g['ok'] as int?) ?? 0,
        koStreak: (g['ko'] as int?) ?? 0,
        ok: ok,
        maxLevel: max);
    final now = DateTime.now();
    final day = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final hist = [...((g['hist'] as List?) ?? const []), [day, level, ok ? 1 : 0, score]];
    if (pause != null) {
      final pauses = Map<String, dynamic>.from((g['pauses'] as Map<String, dynamic>?) ?? {});
      pauses[pause] = ok ? 0 : ((pauses[pause] as int?) ?? 0) + 1;
      g['pauses'] = pauses;
      if (ok && level > ((g['level'] as int?) ?? 0)) g['level'] = level;
    } else {
      g
        ..['level'] = n.level
        ..['ok'] = n.okStreak
        ..['ko'] = n.koStreak;
    }
    g
      ..['best'] = best
      ..['hist'] = hist.length > 60 ? hist.sublist(hist.length - 60) : hist;
    all[game] = g;
    _save(all);
    if (pause != null) return (level: level, record: isRecord && old != null, change: 0);
    return (level: n.level, record: isRecord && old != null, change: n.level - level);
  }
}

final gameStats = GameStats();
