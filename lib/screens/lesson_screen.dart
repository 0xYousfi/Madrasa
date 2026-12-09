import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/lesson.dart';
import '../models/progress.dart';
import '../models/universes.dart';
import '../theme.dart';
import '../widgets/mission_card.dart';
import '../widgets/celebrations.dart';
import '../widgets/common.dart';
import '../widgets/illustrations.dart';
import '../widgets/journey_map.dart';
import '../widgets/lesson_video.dart';
import '../widgets/narrator.dart';
import '../widgets/parents_panel.dart';
import '../widgets/surah_card.dart';
import '../widgets/porte.dart';
import '../widgets/question_choix.dart' show arabeGrand;
import '../widgets/voix.dart';

part 'lesson/choix.dart';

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

class _LessonViewState extends State<_LessonView> {
  int? _picked;

  /// La réponse en train d'être lue à voix haute (pour la montrer du doigt).
  int? _lue;

  late bool _porte = widget.porte;

  @override
  void dispose() {
    Voix.arreter();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lesson = widget.lesson;
    final universe = universeById(lesson.universe);
    final picked = _picked;
    final pickedChoice = picked == null ? null : lesson.choices[picked];
    final solved = pickedChoice?.correct ?? false;

    final page = ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      children: [
        ScreenHeader(
          overline: '${universe.overline} · LEÇON ${lesson.order}',
          title: lesson.title,
          overlineColor: universe.fg,
        ),
        const SizedBox(height: 10),
        _ValueChip(value: lesson.value, color: universe.fg, bg: universe.bg),
        const SizedBox(height: 12),
        _StepDots(current: solved ? 4 : 3, total: 5),
        const SizedBox(height: 12),
        _StoryCard(lesson: lesson),
        if (lesson.surah != null) ...[
          const SizedBox(height: 14),
          SurahCard(number: lesson.surah!, color: universe.fg, bg: universe.bg),
        ],
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Text(lesson.question, style: titleStyle(20))),
            const SizedBox(width: 10),
            // La question, puis chaque réponse : l'enfant qui ne lit pas encore peut répondre.
            VoiceButton(
              label: 'Écouter la question et les réponses',
              color: universe.fg,
              chemins: [
                Voix.question(lesson.id),
                // Une réponse écrite seulement en arabe n'a pas de voix (ce serait souffler la lecture).
                for (var i = 0; i < lesson.choices.length; i++)
                  if (RegExp(r'[A-Za-zÀ-ÿ]').hasMatch(lesson.choices[i].text)) Voix.reponse(lesson.id, i),
              ],
              quand: (i) {
                if (mounted) setState(() => _lue = i > 0 ? i - 1 : null);
              },
            ),
          ],
        ),
        const SizedBox(height: 10),
        for (var i = 0; i < lesson.choices.length; i++) ...[
          Wiggle(
            active: picked == i && !lesson.choices[i].correct,
            child: StarBurst(
              active: picked == i && lesson.choices[i].correct,
              child: _ChoiceButton(
                label: lesson.choices[i].text,
                state: picked != i
                    ? (_lue == i ? _ChoiceState.read : _ChoiceState.idle)
                    : (lesson.choices[i].correct ? _ChoiceState.right : _ChoiceState.wrong),
                onTap: () {
                  if (picked != i) {
                    lesson.choices[i].correct
                        ? HapticFeedback.mediumImpact()
                        : HapticFeedback.selectionClick();
                  }
                  setState(() {
                    _picked = i;
                    _lue = null;
                  });
                  // Le retour est dit à voix haute ; bonne réponse : un encouragement ensuite.
                  Voix.jouer([
                    Voix.retour(lesson.id, i),
                    if (lesson.choices[i].correct) Voix.bravo(),
                  ]);
                },
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
        if (pickedChoice != null) ...[
          const SizedBox(height: 2),
          FeedbackBanner(text: pickedChoice.feedback, positive: pickedChoice.correct),
        ],
        if (solved) ...[
          const SizedBox(height: 12),
          SoftCard(
            color: AppColors.sunBg,
            borderColor: AppColors.sunLine,
            child: MissionBody(lessonId: lesson.id, mission: lesson.mission),
          ),
        ],
        const SizedBox(height: 16),
        PillButton(
          label: widget.review ? 'J\'ai revu !' : 'J\'ai compris !',
          onPressed: solved && widget.review
              ? () async {
                  final nav = Navigator.of(context);
                  await showLessonDone(context, color: universe.fg, newLeaf: false);
                  if (nav.mounted) nav.maybePop();
                }
              : solved
              ? () async {
                  // Le navigateur est gardé avant la petite fête : l'écran peut se reconstruire pendant.
                  final nav = Navigator.of(context);
                  final newLeaf = !progressStore.done.contains(lesson.id);
                  await showLessonDone(context, color: universe.fg, newLeaf: newLeaf);
                  progressStore.markDone(lesson.id);
                  backToPathWith(nav);
                }
              : null,
        ),
        const SizedBox(height: 18),
        ParentsPanel(lesson: lesson),
      ],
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

class _StepDots extends StatelessWidget {
  const _StepDots({required this.current, required this.total});

  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Étape $current sur $total',
      child: Row(
        children: [
          for (var i = 1; i <= total; i++) ...[
            Expanded(
              child: Container(
                height: 8,
                decoration: BoxDecoration(
                  color: i <= current ? AppColors.green : AppColors.line,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            if (i < total) const SizedBox(width: 6),
          ],
        ],
      ),
    );
  }
}

class _StoryCard extends StatelessWidget {
  const _StoryCard({required this.lesson});

  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (lesson.video != null)
            LessonVideo(id: lesson.video!)
          else
            LessonIllustration(name: lesson.illustration, alt: lesson.illustrationAlt),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(lesson.situation, style: bodyStyle(17, weight: FontWeight.w600, height: 1.45)),
                const SizedBox(height: 10),
                Text.rich(
                  TextSpan(
                    style: bodyStyle(15,
                        weight: FontWeight.w500, color: AppColors.muted, height: 1.45),
                    children: boldSpans(lesson.story,
                        bodyStyle(15, weight: FontWeight.w800, height: 1.45)),
                  ),
                ),
                const SizedBox(height: 12),
                ListenButton(text: '${lesson.situation} ${lesson.story}'),
              ],
            ),
          ),
        ],
      ),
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

/// La valeur travaillée par la leçon, par exemple « Sidq · dire la vérité ».
class _ValueChip extends StatelessWidget {
  const _ValueChip({required this.value, required this.color, required this.bg});

  final LessonValue value;
  final Color color;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.eco_outlined, size: 16, color: color),
            const SizedBox(width: 6),
            Flexible(
              child: Text.rich(
                TextSpan(children: [
                  TextSpan(text: value.name, style: bodyStyle(13, weight: FontWeight.w800, color: color)),
                  TextSpan(
                      text: ' · ${value.meaning}',
                      style: bodyStyle(13, weight: FontWeight.w600, color: AppColors.ink)),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
