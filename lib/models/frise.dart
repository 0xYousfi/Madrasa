import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

/// Un épisode de la frise du temps (un prophète, un moment de la vie du Prophète ﷺ).
class Episode {
  const Episode({required this.id, required this.title, this.lessonId, this.storyId});

  final String id;
  final String title;

  /// La leçon du chemin qui fait vivre cet épisode : il s'allume quand elle est faite.
  final String? lessonId;

  /// L'histoire du soir que Papi raconte pour cet épisode (assets/histoires_soir.json).
  final String? storyId;

  bool isLived(Set<String> done) => lessonId != null && done.contains(lessonId);

  factory Episode.fromJson(Map<String, dynamic> j) => Episode(
        id: j['id'] as String,
        title: j['titre'] as String,
        lessonId: j['lecon'] as String?,
        storyId: j['histoire'] as String?,
      );
}

/// Un des deux récits de la frise : les prophètes, la vie du Prophète ﷺ.
class Strand {
  const Strand({required this.id, required this.title, required this.episodes});

  final String id;
  final String title;
  final List<Episode> episodes;

  factory Strand.fromJson(Map<String, dynamic> j) => Strand(
        id: j['id'] as String,
        title: j['titre'] as String,
        episodes: [for (final e in j['episodes'] as List) Episode.fromJson(e as Map<String, dynamic>)],
      );
}

/// La frise du temps : deux récits, chacun dans l'ordre du temps (docs/chemin.md).
class Frise {
  const Frise(this.strands);

  final List<Strand> strands;

  factory Frise.parse(String json) {
    final raw = jsonDecode(json) as Map<String, dynamic>;
    return Frise([for (final s in raw['recits'] as List) Strand.fromJson(s as Map<String, dynamic>)]);
  }

  /// Le titre de chaque histoire du soir, par identifiant.
  static Future<Map<String, String>> storyTitles() async {
    final raw = jsonDecode(await rootBundle.loadString('assets/histoires_soir.json')) as Map<String, dynamic>;
    return {
      for (final h in raw['histoires'] as List) (h as Map<String, dynamic>)['id'] as String: h['titre'] as String,
    };
  }

  static Future<Frise>? _cache;
  static Future<Frise> load() => _cache ??= rootBundle.loadString('assets/frise.json').then(Frise.parse);

  /// Les histoires que Papi peut raconter : celles des épisodes déjà vécus sur le chemin,
  /// dans l'ordre où l'enfant les a rencontrés ([pathLessons] : les leçons dans l'ordre du chemin).
  List<String> papiQueue(List<String> pathLessons, Set<String> done) {
    final lived = [
      for (final s in strands)
        for (final e in s.episodes)
          if (e.storyId != null && e.isLived(done)) e,
    ];
    int pos(Episode e) {
      final i = pathLessons.indexOf(e.lessonId!);
      return i < 0 ? 1 << 30 : i;
    }

    lived.sort((a, b) => pos(a).compareTo(pos(b)));
    return [for (final e in lived) e.storyId!];
  }

  /// Toutes les histoires rattachées à un épisode (les autres sont des histoires « bonus »).
  Set<String> get storyIds => {
        for (final s in strands)
          for (final e in s.episodes)
            if (e.storyId != null) e.storyId!,
      };
}

