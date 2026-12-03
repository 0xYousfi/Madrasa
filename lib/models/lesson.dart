import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

/// Une source citée par une leçon (Coran, hadith, Sira…).
class LessonSource {
  const LessonSource({required this.type, required this.reference, this.note});

  final String type;
  final String reference;
  final String? note;

  factory LessonSource.fromJson(Map<String, dynamic> j) => LessonSource(
        type: j['type'] as String,
        reference: j['reference'] as String,
        note: j['note'] as String?,
      );
}

/// La valeur travaillée par la leçon (ex. Sidq : dire la vérité).
class LessonValue {
  const LessonValue({required this.name, required this.meaning});

  final String name;
  final String meaning;

  factory LessonValue.fromJson(Map<String, dynamic> j) =>
      LessonValue(name: j['name'] as String, meaning: j['meaning'] as String);
}

/// Un choix de réponse à la question de la leçon.
class LessonChoice {
  const LessonChoice({required this.text, required this.correct, required this.feedback});

  final String text;
  final bool correct;
  final String feedback;

  factory LessonChoice.fromJson(Map<String, dynamic> j) => LessonChoice(
        text: j['text'] as String,
        correct: j['correct'] as bool,
        feedback: j['feedback'] as String,
      );
}

/// Une leçon, lue depuis un fichier de `assets/lessons/` (voir docs/format-lecon.md).
class Lesson {
  const Lesson({
    required this.id,
    required this.universe,
    required this.order,
    required this.ageGroup,
    required this.title,
    required this.value,
    required this.status,
    required this.validatedBy,
    required this.situation,
    required this.illustration,
    required this.illustrationAlt,
    required this.story,
    required this.sources,
    required this.question,
    required this.choices,
    required this.mission,
    required this.parentTip,
    this.surah,
    this.video,
  });

  final String id;
  final String universe;
  final int order;
  final String ageGroup;
  final String title;
  final LessonValue value;
  final String status;
  final String? validatedBy;
  final String situation;
  final String illustration;
  final String illustrationAlt;
  final String story;
  final List<LessonSource> sources;
  final String question;
  final List<LessonChoice> choices;
  final String mission;
  final String parentTip;

  /// Numéro de la sourate à afficher et à écouter (leçons de Coran), sinon null.
  final int? surah;

  /// Vidéo de la leçon (`web/videos/<video>.mp4` et `.jpg`), à la place de l'illustration.
  final String? video;

  bool get isValidated => status == 'validee';

  factory Lesson.fromJson(Map<String, dynamic> j) {
    final situation = j['situation'] as Map<String, dynamic>;
    final question = j['question'] as Map<String, dynamic>;
    return Lesson(
      id: j['id'] as String,
      universe: j['universe'] as String,
      order: j['order'] as int,
      ageGroup: j['age_group'] as String,
      title: j['title'] as String,
      value: LessonValue.fromJson(j['value'] as Map<String, dynamic>),
      status: j['status'] as String,
      validatedBy: j['validated_by'] as String?,
      situation: situation['text'] as String,
      illustration: situation['illustration'] as String,
      illustrationAlt: situation['illustration_alt'] as String,
      story: j['story'] as String,
      sources: (j['sources'] as List)
          .map((s) => LessonSource.fromJson(s as Map<String, dynamic>))
          .toList(),
      question: question['prompt'] as String,
      choices: (question['choices'] as List)
          .map((c) => LessonChoice.fromJson(c as Map<String, dynamic>))
          .toList(),
      mission: j['mission'] as String,
      parentTip: j['parent_tip'] as String,
      surah: j['surah'] as int?,
      video: j['video'] as String?,
    );
  }
}

/// Charge les leçons listées dans `assets/lessons/index.json`.
class LessonRepository {
  static Future<List<Lesson>>? _cache;

  static Future<List<Lesson>> all() => _cache ??= _load();

  /// Toutes les leçons, chargées en même temps (et non l'une après l'autre) :
  /// sur le web, chaque fichier est une requête au serveur.
  static Future<List<Lesson>> _load() async {
    final index = jsonDecode(await rootBundle.loadString('assets/lessons/index.json')) as List;
    final raws = await Future.wait([for (final file in index) rootBundle.loadString('assets/lessons/$file')]);
    final lessons = [for (final raw in raws) Lesson.fromJson(jsonDecode(raw) as Map<String, dynamic>)];
    lessons.sort((a, b) {
      final byUniverse = a.universe.compareTo(b.universe);
      return byUniverse != 0 ? byUniverse : a.order.compareTo(b.order);
    });
    return lessons;
  }

  /// Une leçon : si toutes ne sont pas encore chargées, on lit directement son fichier
  /// (une seule requête), pendant que les autres se chargent derrière.
  static Future<Lesson?> byId(String id) async {
    if (_cache == null) {
      all();
      try {
        return Lesson.fromJson(jsonDecode(await rootBundle.loadString('assets/lessons/$id.json')) as Map<String, dynamic>);
      } catch (_) {
        // Fichier introuvable : on cherche dans la liste complète.
      }
    }
    for (final l in await all()) {
      if (l.id == id) return l;
    }
    return null;
  }

  static Future<List<Lesson>> ofUniverse(String universe) async {
    return (await all()).where((l) => l.universe == universe).toList();
  }
}
