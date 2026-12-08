import 'package:flutter/material.dart';

import '../models/journey.dart';
import '../models/lesson.dart';
import '../models/progress.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/journey_map.dart';

/// Défi de fin de niveau : 8 questions au plus, tirées des leçons du niveau.
/// L'enfant peut se tromper et réessayer, sans pénalité.
class ChallengeScreen extends StatefulWidget {
  const ChallengeScreen({super.key, required this.levelId});

  final String levelId;

  @override
  State<ChallengeScreen> createState() => _ChallengeScreenState();
}

class _ChallengeData {
  const _ChallengeData(this.level, this.lessons);

  final Level level;
  final List<Lesson> lessons;
}

class _ChallengeScreenState extends State<ChallengeScreen> {
  late final Future<_ChallengeData?> _data = _load();
  int _index = 0;
  int? _picked;
  bool _finished = false;

  Future<_ChallengeData?> _load() async {
    final level = await JourneyRepository.level(widget.levelId);
    if (level == null) return null;
    final lessons = <Lesson>[];
    for (final id in level.lessonIds) {
      final l = await LessonRepository.byId(id);
      if (l != null) lessons.add(l);
    }
    if (lessons.isEmpty) return null;
    return _ChallengeData(level, pickForChallenge(lessons, (l) => l.universe));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<_ChallengeData?>(
          future: _data,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator(color: AppColors.green));
            }
            final data = snap.data;
            if (data == null) {
              return Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const RoundBackButton(),
                    const SizedBox(height: 24),
                    Text('Ce défi arrive bientôt.', style: titleStyle(20)),
                  ],
                ),
              );
            }
            return _finished ? _success(context, data) : _question(context, data);
          },
        ),
      ),
    );
  }

  Widget _header(_ChallengeData data) => ScreenHeader(
        overline: 'LE GRAND DÉFI · ${data.level.title.toUpperCase()}',
        title: data.level.steps.last.title,
        overlineColor: AppColors.sunInk,
      );

  Widget _question(BuildContext context, _ChallengeData data) {
    final lesson = data.lessons[_index];
    final picked = _picked;
    final choice = picked == null ? null : lesson.choices[picked];
    final right = choice?.correct ?? false;
    final last = _index == data.lessons.length - 1;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      children: [
        _header(data),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: ProgressBar(
                value: _index / data.lessons.length,
                color: AppColors.sun,
                track: AppColors.sunBg,
              ),
            ),
            const SizedBox(width: 10),
            Text('Question ${_index + 1} / ${data.lessons.length}',
                style: bodyStyle(14, weight: FontWeight.w800, color: AppColors.sunInk)),
          ],
        ),
        const SizedBox(height: 16),
        SoftCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Souviens-toi : ${lesson.title}',
                  style: bodyStyle(13, weight: FontWeight.w800, color: AppColors.muted)),
              const SizedBox(height: 6),
              Text(lesson.question, style: titleStyle(20)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < lesson.choices.length; i++) ...[
          _Choice(
            label: lesson.choices[i].text,
            state: picked != i ? null : lesson.choices[i].correct,
            onTap: right ? null : () => setState(() => _picked = i),
          ),
          const SizedBox(height: 10),
        ],
        if (choice != null) FeedbackBanner(text: choice.feedback, positive: choice.correct),
        const SizedBox(height: 16),
        PillButton(
          label: last ? 'Terminer le défi' : 'Question suivante',
          onPressed: right
              ? () => setState(() {
                    if (last) {
                      _finished = true;
                      progressStore.markDone(data.level.challengeKey);
                    } else {
                      _index++;
                      _picked = null;
                    }
                  })
              : null,
        ),
      ],
    );
  }

  Widget _success(BuildContext context, _ChallengeData data) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      children: [
        _header(data),
        const SizedBox(height: 28),
        const Center(child: Icon(Icons.emoji_events_rounded, size: 96, color: AppColors.sun)),
        const SizedBox(height: 12),
        Text('Bravo, défi réussi !', textAlign: TextAlign.center, style: titleStyle(26)),
        const SizedBox(height: 10),
        Text(
          'Tu as terminé « ${data.level.title} ». Pour ouvrir le niveau suivant, fais tes missions '
          'et demande à Papa ou Maman de les valider : il en faut ${data.level.missionsNeeded}.',
          textAlign: TextAlign.center,
          style: bodyStyle(16, weight: FontWeight.w600, height: 1.45),
        ),
        const SizedBox(height: 28),
        PillButton(label: 'Revenir à mon chemin', onPressed: () => backToPath(context)),
      ],
    );
  }
}

final _arabic = RegExp(r'[؀-ۿ]');

class _Choice extends StatelessWidget {
  const _Choice({required this.label, required this.state, required this.onTap});

  final String label;

  /// null : pas choisi ; true : bonne réponse ; false : mauvaise réponse.
  final bool? state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color border) = switch (state) {
      null => (Colors.white, AppColors.line),
      true => (AppColors.goodBg, AppColors.green),
      false => (AppColors.sunBg, const Color(0xFFE0A23C)),
    };
    final arabicOnly = _arabic.hasMatch(label) && !RegExp(r'[A-Za-z]').hasMatch(label);
    return Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: border, width: 2),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Align(
              alignment: Alignment.centerLeft,
              child: arabicOnly
                  ? Text(label, style: titleStyle(28).copyWith(height: 1.4))
                  : Text(label, style: bodyStyle(16, weight: FontWeight.w800, height: 1.3)),
            ),
          ),
        ),
      ),
    );
  }
}
