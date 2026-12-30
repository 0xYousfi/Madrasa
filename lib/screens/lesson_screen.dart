import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/lesson.dart';
import '../models/progress.dart';
import '../models/universes.dart';
import '../theme.dart';
import '../widgets/jeu_arche/jeu_arche.dart';
import '../widgets/mission_card.dart';
import '../widgets/celebrations.dart';
import '../widgets/common.dart';
import '../widgets/illustrations.dart';
import '../widgets/journey_map.dart';
import '../widgets/lesson_video.dart';
import '../widgets/narrator.dart';
import '../widgets/parents_panel.dart';
import '../widgets/porte.dart';
import '../widgets/question_choix.dart' show BandeauReponse, EtatTuile, TuileReponse;
import '../widgets/sourate_verset.dart';
import '../widgets/tresors_ui.dart' show tresorsMomentCalme;
import '../widgets/voix.dart';

part 'lesson/moments.dart';

/// Écran générique : affiche n'importe quelle leçon de `assets/lessons/`.
class LessonScreen extends StatefulWidget {
  const LessonScreen({super.key, required this.lessonId, this.review = false, this.porte = false});

  final String lessonId;

  /// Ouverte depuis le chemin : le petit passage de la porte de l'univers d'abord.
  final bool porte;

  /// Ouverte depuis la bibliothèque pour revoir : rien ne change sur le chemin,
  /// et « J'ai revu ! » ramène à la bibliothèque.
  final bool review;

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  // Chargée une seule fois : quand une fenêtre s'ouvre par-dessus (la feuille qui pousse),
  // l'écran se reconstruit, et la leçon ne doit pas se recharger (ni remonter en haut).
  late final Future<Lesson?> _lesson = LessonRepository.byId(widget.lessonId);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<Lesson?>(
          future: _lesson,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator(color: AppColors.green));
            }
            final lesson = snap.data;
            if (snap.hasError || lesson == null) {
              return _LessonError(message: snap.hasError ? '${snap.error}' : null);
            }
            return _LessonView(lesson: lesson, review: widget.review, porte: widget.porte);
          },
        ),
      ),
    );
  }
}

class _LessonError extends StatelessWidget {
  const _LessonError({this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const RoundBackButton(),
          const SizedBox(height: 24),
          Text('Cette leçon n\'est pas encore prête.', style: titleStyle(20)),
          if (message != null) ...[
            const SizedBox(height: 8),
            Text(message!, style: bodyStyle(13, weight: FontWeight.w500, color: AppColors.muted)),
          ],
        ],
      ),
    );
  }
}

class _LessonView extends StatefulWidget {
  const _LessonView({required this.lesson, this.review = false, this.porte = false});

  final Lesson lesson;
  final bool review;
  final bool porte;

  @override
  State<_LessonView> createState() => _LessonViewState();
}

/// Les moments d'une leçon (maquettes 12 à 17) : l'histoire (et sa sourate), la question, la mission.
enum _Moment { histoire, sourate, jeu, question, mission }

class _LessonViewState extends State<_LessonView> {
  _Moment _moment = _Moment.histoire;

  /// La réponse touchée en dernier, et celles déjà essayées (dans une leçon, on peut réessayer).
  int? _picked;
  final _essayees = <int>{};

  /// La réponse en train d'être lue à voix haute (pour la montrer du doigt).
  int? _lue;

  late bool _porte = widget.porte;

  /// La vidéo est arrêtée sur sa question : le reste de l'écran s'efface et ne se touche plus.
  bool _pauseVideo = false;

  void _enPause(bool p) {
    if (mounted && p != _pauseVideo) setState(() => _pauseVideo = p);
  }

  Lesson get lesson => widget.lesson;

  @override
  void dispose() {
    Voix.arreter();
    super.dispose();
  }

  /// Les voix de la question : la question, puis chaque réponse qui a une voix.
  List<String> get _lectureQuestion => [
        Voix.question(lesson.id),
        // Une réponse écrite seulement en arabe n'a pas de voix (ce serait souffler la lecture).
        for (var i = 0; i < lesson.choices.length; i++)
          if (RegExp(r'[A-Za-zÀ-ÿ]').hasMatch(lesson.choices[i].text)) Voix.reponse(lesson.id, lesson.choices[i].rang),
      ];

  void _montrerLue(int i) {
    if (mounted) setState(() => _lue = i > 0 ? i - 1 : null);
  }

  void _aller(_Moment m) {
    Voix.arreter();
    setState(() => _moment = m);
    // On arrive à la question après un toucher : le navigateur laisse la voix la lire.
    if (m == _Moment.question && _picked == null) Voix.jouer(_lectureQuestion, quand: _montrerLue);
    if (m == _Moment.mission) tresorsMomentCalme();
  }

  void _repondre(int i) {
    final solved = _picked != null && lesson.choices[_picked!].correct;
    if (solved || _picked == i) return;
    final juste = lesson.choices[i].correct;
    juste ? HapticFeedback.mediumImpact() : HapticFeedback.selectionClick();
    setState(() {
      _picked = i;
      _essayees.add(i);
      _lue = null;
    });
    // Le retour est dit à voix haute ; bonne réponse : un encouragement ensuite.
    Voix.jouer([Voix.retour(lesson.id, lesson.choices[i].rang), if (juste) Voix.bravo()]);
  }

  Future<void> _terminer() async {
    final universe = universeById(lesson.universe);
    // Le navigateur est gardé avant la petite fête : l'écran peut se reconstruire pendant.
    final nav = Navigator.of(context);
    if (widget.review) {
      await showLessonDone(context, color: universe.fg, newLeaf: false);
      if (nav.mounted) nav.maybePop();
      return;
    }
    final newLeaf = !progressStore.done.contains(lesson.id);
    await showLessonDone(context, color: universe.fg, newLeaf: newLeaf);
    progressStore.markDone(lesson.id);
    backToPathWith(nav);
  }

  @override
  Widget build(BuildContext context) {
    final universe = universeById(lesson.universe);
    final rang = switch (_moment) {
      _Moment.histoire || _Moment.sourate || _Moment.jeu => 0,
      _Moment.question => 1,
      _Moment.mission => 2,
    };
    final (Widget corps, Widget? bas) = switch (_moment) {
      _Moment.histoire => (this._histoire(universe), this._basHistoire()),
      _Moment.sourate => (this._sourate(universe), null),
      _Moment.jeu => (this._jeu(universe), null),
      _Moment.question => (this._question(universe), this._basQuestion()),
      _Moment.mission => (this._mission(), this._basMission()),
    };
    final page = Container(
      color: Color.lerp(universe.bg, Colors.white, 0.75),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 18, 4),
            child: _Entete(rang: rang),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              // Chaque moment commence en haut de l'écran (pas centré).
              layoutBuilder: (actuel, avant) => Stack(
                alignment: Alignment.topCenter,
                children: [...avant, if (actuel != null) actuel],
              ),
              child: SingleChildScrollView(
                key: ValueKey(_moment),
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 16),
                child: corps,
              ),
            ),
          ),
          if (bas != null)
            IgnorePointer(
              ignoring: _pauseVideo,
              child: AnimatedOpacity(
                opacity: _pauseVideo ? 0.3 : 1,
                duration: const Duration(milliseconds: 400),
                child: Padding(padding: const EdgeInsets.fromLTRB(18, 4, 18, 16), child: bas),
              ),
            ),
        ],
      ),
    );
    if (!_porte) return page;
    return Stack(children: [
      page,
      Positioned.fill(
        child: PorteUnivers(
            universe: universe, title: lesson.title, onDone: () => setState(() => _porte = false)),
      ),
    ]);
  }
}

/// Fermer, et les trois moments de la leçon : l'histoire, la question, la mission.
class _Entete extends StatelessWidget {
  const _Entete({required this.rang});

  final int rang;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Semantics(
          button: true,
          label: 'Fermer la leçon',
          child: GestureDetector(
            onTap: () => Navigator.of(context).maybePop(),
            child: Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              child: const Icon(Icons.close_rounded, color: AppColors.muted),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Semantics(
            label: 'Moment ${rang + 1} sur 3',
            child: Row(
              children: [
                for (var i = 0; i < 3; i++)
                  Expanded(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      height: 12,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        color: i < rang ? const Color(0xFF2E8B57) : (i == rang ? AppColors.sun : const Color(0xFFDCE6F0)),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Transforme « texte **gras** texte » en morceaux de texte, le gras avec [boldStyle].
List<TextSpan> boldSpans(String text, TextStyle boldStyle) {
  final parts = text.split('**');
  return [
    for (var i = 0; i < parts.length; i++)
      if (parts[i].isNotEmpty) TextSpan(text: parts[i], style: i.isOdd ? boldStyle : null),
  ];
}

