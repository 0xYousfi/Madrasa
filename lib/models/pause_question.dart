import 'lesson.dart';

/// La question posée au milieu d'une vidéo de récit (décisions des 21 et 28 décembre 2026) :
/// la vidéo s'arrête à [t], l'image figée [image] (web/videos/) se pose dessus, puis la question
/// et deux réponses s'écrivent sur l'image. La suite du récit donne toujours la réponse :
/// pas de point, pas de deuxième essai, et la vidéo n'est jamais bloquée.
/// Format : docs/format-lecon.md (`pause_question`).
class PauseQuestion {
  const PauseQuestion({
    required this.t,
    required this.image,
    required this.rawPrompt,
    required this.choices,
    this.rawContexte,
    this.dit,
  });

  /// Le moment de l'arrêt, en secondes depuis le début de la vidéo (la vidéo reprend là).
  final double t;

  /// L'image exacte de la vidéo à ce moment-là (`web/videos/<image>`).
  final String image;

  /// La petite ligne qui remet en situation, au-dessus de la question (facultative).
  final String? rawContexte;
  String? get contexte => rawContexte == null ? null : forChild(rawContexte!);

  final String rawPrompt;
  String get prompt => forChild(rawPrompt);

  /// Ce que dit la voix (plus long que l'écrit, qui doit rester court sur téléphone).
  final String? dit;

  final List<PauseChoice> choices;

  Duration get moment => Duration(milliseconds: (t * 1000).round());

  /// Les voix (en ligne, audio/questions/) : `<video>-p-q.mp3`, `-p-c1.mp3`, `-p-r1.mp3`…
  static String voixQuestion(String video) => 'questions/$video-p-q.mp3';
  static String voixReponse(String video, int i) => 'questions/$video-p-c${i + 1}.mp3';
  static String voixRetour(String video, int i) => 'questions/$video-p-r${i + 1}.mp3';

  factory PauseQuestion.fromJson(Map<String, dynamic> j) => PauseQuestion(
        t: (j['t'] as num).toDouble(),
        image: j['image'] as String,
        rawContexte: j['contexte'] as String?,
        rawPrompt: j['prompt'] as String,
        dit: j['dit'] as String?,
        choices: [
          for (final (i, c) in (j['choices'] as List).indexed) PauseChoice.fromJson(c as Map<String, dynamic>, i),
        ],
      );
}

/// Une réponse de la pause. Une réponse en arabe est écrite en arabe ([text]),
/// avec sa lecture en lettres latines dessous ([lecture]).
class PauseChoice {
  const PauseChoice({
    required this.rang,
    required this.text,
    required this.correct,
    required this.rawFeedback,
    this.lecture,
  });

  /// Sa place dans le fichier (les voix : -p-c1, -p-r1…).
  final int rang;
  final String text;
  final String? lecture;
  final bool correct;
  final String rawFeedback;
  String get feedback => forChild(rawFeedback);

  /// Le texte contient-il des lettres arabes ?
  bool get arabe => RegExp(r'[\u0600-\u06FF]').hasMatch(text);

  factory PauseChoice.fromJson(Map<String, dynamic> j, int rang) => PauseChoice(
        rang: rang,
        text: j['text'] as String,
        lecture: j['lecture'] as String?,
        correct: j['correct'] as bool,
        rawFeedback: j['feedback'] as String,
      );
}


/// Le jeu qui remplace la question au milieu d'une vidéo de récit (décision du 30 décembre 2026) : la vidéo
/// s'arrête à [t], le jeu [jeu] s'ouvre en grand ; quand il est fini, la vidéo reprend à [t].
/// Format : docs/format-lecon.md (`pause_jeu`).
class PauseJeu {
  const PauseJeu({required this.t, required this.jeu, this.boucle});

  final double t;
  final String jeu;

  /// Le passage de la vidéo (début, fin en secondes) qui tourne en boucle sous le jeu : la pluie continue,
  /// rien ne se fige. Après le jeu, la vidéo repart à la fin de la boucle. Sans boucle, la vidéo s'arrête.
  final (double, double)? boucle;

  Duration get moment => Duration(milliseconds: (t * 1000).round());
  Duration? get boucleDebut => boucle == null ? null : Duration(milliseconds: (boucle!.$1 * 1000).round());
  Duration? get boucleFin => boucle == null ? null : Duration(milliseconds: (boucle!.$2 * 1000).round());

  factory PauseJeu.fromJson(Map<String, dynamic> j) {
    final b = j['boucle'] as List?;
    return PauseJeu(
      t: (j['t'] as num).toDouble(),
      jeu: j['jeu'] as String,
      boucle: b == null ? null : ((b[0] as num).toDouble(), (b[1] as num).toDouble()),
    );
  }
}
