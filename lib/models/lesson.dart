import 'dart:convert';
import 'dart:math' as math;

import 'pause_question.dart';
import 'profiles.dart';
import '../content/contenu.dart';

/// Remplace `{enfant}` par le prénom de l'enfant actif, ou par « toi ».
///
/// Les leçons l'écrivent seulement en apostrophe, devant « tu »
/// (« {enfant}, tu dessines… ») : la phrase reste juste avec « Toi, tu… ».
/// Voir docs/histoire/famille.md.
String forChild(String text, [String? name]) {
  if (!text.contains('{enfant}')) return text;
  final n = (name ?? profileStore.active?.name ?? '').trim();
  return text.replaceAllMapped(RegExp(r'\{enfant\}'), (m) {
    if (n.isNotEmpty) return n;
    final before = text.substring(0, m.start).trimRight();
    final starts = before.isEmpty || RegExp(r'[.!?…«]$').hasMatch(before);
    return starts ? 'Toi' : 'toi';
  });
}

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
  const LessonChoice({required this.rawText, required this.correct, required this.rawFeedback, this.rang = 0});

  /// Place du choix dans le fichier (0, 1…) : les voix s'appellent <leçon>-c<rang + 1>,
  /// même quand l'appli mélange l'ordre d'affichage.
  final int rang;
  final String rawText;
  final bool correct;
  final String rawFeedback;

  String get text => forChild(rawText);
  String get feedback => forChild(rawFeedback);

  factory LessonChoice.fromJson(Map<String, dynamic> j, [int rang = 0]) => LessonChoice(
        rang: rang,
        rawText: j['text'] as String,
        correct: j['correct'] as bool,
        rawFeedback: j['feedback'] as String,
      );
}

/// Une question de révision d'une leçon : « choix » (comme la question de la leçon),
/// « vrai_faux » (une phrase : vraie ou fausse ?) ou « ordre » (des cartes à toucher
/// dans l'ordre). [rang] : 1, 2… (voix : <leçon>-v<rang>-…).
class RevisionQuestion {
  const RevisionQuestion({
    required this.rang,
    required this.type,
    required this.difficulte,
    required this.rawPrompt,
    this.choices = const [],
    this.vrai,
    this.rawFeedback,
    this.rawEtapes = const [],
  });

  final int rang;
  final String type;

  /// 1 : facile ; 2 : un peu plus difficile que la leçon ; 3 : difficile (revient quand la leçon est bien sue).
  final int difficulte;
  final String rawPrompt;
  String get prompt => forChild(rawPrompt);
  final List<LessonChoice> choices;

  /// Pour « vrai_faux » : la phrase est-elle vraie ?
  final bool? vrai;
  final String? rawFeedback;
  String get feedback => forChild(rawFeedback ?? '');

  bool get vraiFaux => type == 'vrai_faux';

  /// Pour « ordre » : les étapes, écrites dans le bon ordre (l'appli les mélange).
  final List<String> rawEtapes;
  List<String> get etapes => [for (final e in rawEtapes) forChild(e)];
  bool get ordre => type == 'ordre';

  factory RevisionQuestion.fromJson(Map<String, dynamic> j, int rang) => RevisionQuestion(
        rang: rang,
        type: j['type'] as String,
        difficulte: (j['difficulte'] as int?) ?? 2,
        rawPrompt: j['prompt'] as String,
        choices: [
          for (final (i, c) in ((j['choices'] as List?) ?? const []).indexed)
            LessonChoice.fromJson(c as Map<String, dynamic>, i),
        ],
        vrai: j['vrai'] as bool?,
        rawFeedback: j['feedback'] as String?,
        rawEtapes: [for (final e in (j['etapes'] as List?) ?? const []) e as String],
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
    required this.rawSituation,
    required this.illustration,
    required this.illustrationAlt,
    required this.rawStory,
    required this.sources,
    required this.rawQuestion,
    required this.choices,
    required this.rawMission,
    required this.rawParentTip,
    this.surah,
    this.video,
    this.pauseQuestion,
    this.pauseJeu,
    this.jeu,
    this.revision = const [],
  });

  final String id;
  final String universe;
  final int order;
  final String ageGroup;
  final String title;
  final LessonValue value;
  final String status;
  final String? validatedBy;
  final String rawSituation;
  String get situation => forChild(rawSituation);
  final String illustration;
  final String illustrationAlt;
  final String rawStory;
  String get story => forChild(rawStory);
  final List<LessonSource> sources;
  final String rawQuestion;
  String get question => forChild(rawQuestion);
  final List<LessonChoice> choices;
  final String rawMission;
  String get mission => forChild(rawMission);
  final String rawParentTip;
  String get parentTip => forChild(rawParentTip);

  /// Numéro de la sourate à afficher et à écouter (leçons de Coran), sinon null.
  final int? surah;

  /// Vidéo de la leçon (`web/videos/<video>.mp4` et `.jpg`), à la place de l'illustration.
  final String? video;

  /// La question posée au milieu de la vidéo (récits), sinon null.
  final PauseQuestion? pauseQuestion;

  /// Le jeu qui remplace la question au milieu de la vidéo (récits choisis), sinon null.
  final PauseJeu? pauseJeu;

  /// Le moment de jeu de la leçon, entre la vidéo et la question (« arche » : Deux par deux), sinon null.
  final String? jeu;

  /// Les questions de révision, plus difficiles que la question de la leçon
  /// (« Je me souviens », models/revision_questions.dart). Format : docs/format-lecon.md.
  final List<RevisionQuestion> revision;

  bool get isValidated => status == 'validee';

  static final _hasard = math.Random();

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
      rawSituation: situation['text'] as String,
      illustration: situation['illustration'] as String,
      illustrationAlt: situation['illustration_alt'] as String,
      rawStory: j['story'] as String,
      sources: (j['sources'] as List)
          .map((s) => LessonSource.fromJson(s as Map<String, dynamic>))
          .toList(),
      rawQuestion: question['prompt'] as String,
      // Mélangés : la bonne réponse n'est pas toujours à la même place.
      choices: [
        for (final (i, c) in (question['choices'] as List).indexed)
          LessonChoice.fromJson(c as Map<String, dynamic>, i),
      ]..shuffle(_hasard),
      rawMission: j['mission'] as String,
      rawParentTip: j['parent_tip'] as String,
      surah: j['surah'] as int?,
      video: j['video'] as String?,
      pauseQuestion: j['pause_question'] == null
          ? null
          : PauseQuestion.fromJson(j['pause_question'] as Map<String, dynamic>),
      pauseJeu: j['pause_jeu'] == null ? null : PauseJeu.fromJson(j['pause_jeu'] as Map<String, dynamic>),
      jeu: j['jeu'] as String?,
      revision: [
        for (final (i, r) in ((j['revision'] as List?) ?? const []).indexed)
          RevisionQuestion.fromJson(r as Map<String, dynamic>, i + 1),
      ],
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
    final index = jsonDecode(await Contenu.texte('assets/lessons/index.json')) as List;
    final raws = await Future.wait([for (final file in index) Contenu.texte('assets/lessons/$file')]);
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
        return Lesson.fromJson(jsonDecode(await Contenu.texte('assets/lessons/$id.json')) as Map<String, dynamic>);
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
