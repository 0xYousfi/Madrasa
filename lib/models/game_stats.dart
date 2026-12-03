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

  /// Le plancher donné par le chemin : un palier toutes les 8 leçons faites.
  /// Plus l'enfant avance sur le chemin, plus les jeux commencent haut.
  static int pathFloor(Set<String> done, int maxLevel) {
    final lessons = done.where((k) => !k.contains(':')).length;
    return (1 + lessons ~/ 8).clamp(1, maxLevel);
  }

  /// Le niveau actuel de l'enfant à ce jeu : son niveau adaptatif, relevé une fois
  /// à chaque nouveau palier du chemin (ensuite, il peut redescendre s'il peine).
  int levelOf(String game, {int maxLevel = 5}) {
    final all = _all();
    final g = Map<String, dynamic>.from((all[game] as Map<String, dynamic>?) ?? {});
    var l = (g['level'] as int?) ?? startLevel(_age);
    final floor = pathFloor(progressStore.done, maxLevel);
    if (floor > ((g['floor'] as int?) ?? 0)) {
      l = math.max(l, floor);
      g
        ..['level'] = l
        ..['floor'] = floor;
      all[game] = g;
      // Enregistré sans prévenir les écrans : on est peut-être en train de les dessiner.
      progressStore.prefs?.setString(ProgressStore.keyFor(progressStore.profileId, base), jsonEncode(all));
    }
    return l.clamp(1, maxLevel);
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
  ({int level, bool record, int change}) recordGame(String game,
      {required int level, required bool ok, required int score, bool lowerIsBetter = false, int maxLevel = 5}) {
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
        maxLevel: maxLevel);
    final now = DateTime.now();
    final day = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final hist = [...((g['hist'] as List?) ?? const []), [day, level, ok ? 1 : 0, score]];
    g
      ..['level'] = n.level
      ..['ok'] = n.okStreak
      ..['ko'] = n.koStreak
      ..['best'] = best
      ..['hist'] = hist.length > 60 ? hist.sublist(hist.length - 60) : hist;
    all[game] = g;
    _save(all);
    return (level: n.level, record: isRecord && old != null, change: n.level - level);
  }
}

final gameStats = GameStats();
