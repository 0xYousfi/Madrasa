import 'package:flutter/material.dart';

import '../models/lesson.dart';
import '../models/progress.dart';
import '../models/universes.dart';
import '../theme.dart';
import 'common.dart';
import 'missions_list.dart';

/// La mission de la dernière leçon : l'enfant dit qu'il l'a faite, le parent la valide
/// (une fleur éclot alors sur son arbre). Enregistrée pour l'enfant qui joue.
class MissionCard extends StatelessWidget {
  const MissionCard({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: derniereLecon(),
      builder: (context, snap) => _card(snap.data),
    );
  }

  Widget _card(String? lessonId) {
    return SoftCard(
      color: AppColors.sunBg,
      borderColor: AppColors.sunLine,
      child: lessonId == null
          ? Text('Termine une leçon : sa mission t\'attendra ici.',
              style: bodyStyle(16, weight: FontWeight.w800, height: 1.3))
          : FutureBuilder<Lesson?>(
              future: LessonRepository.byId(lessonId),
              builder: (context, snap) {
                final lesson = snap.data;
                if (lesson == null) return const SizedBox(height: 60);
                return MissionBody(lessonId: lesson.id, mission: lesson.mission);
              },
            ),
    );
  }
}

/// Le texte de la mission et son état, réutilisé à la fin d'une leçon.
class MissionBody extends StatelessWidget {
  const MissionBody({super.key, required this.lessonId, required this.mission});

  final String lessonId;
  final String mission;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: progressStore,
      builder: (context, _) {
        final validated = progressStore.isValidated(lessonId);
        final claimed = progressStore.isClaimed(lessonId);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Icon(Icons.track_changes_rounded, size: 20, color: AppColors.sunInk),
                const SizedBox(width: 8),
                Text('TA MISSION',
                    style: bodyStyle(13, weight: FontWeight.w800, color: AppColors.sunInk)),
              ],
            ),
            const SizedBox(height: 8),
            Text(mission, style: bodyStyle(16, weight: FontWeight.w800, height: 1.3)),
            const SizedBox(height: 10),
            if (validated)
              const FeedbackBanner(
                text: 'Mission validée ! Une fleur a éclos sur ton arbre.',
                positive: true,
              )
            else if (claimed)
              const FeedbackBanner(
                text: 'Super ! Papa ou Maman va valider ta mission.',
                positive: false,
              )
            else
              PillButton(
                label: 'Je l\'ai faite !',
                background: AppColors.sun,
                foreground: AppColors.sunText,
                height: 48,
                onPressed: () => progressStore.claimMission(lessonId),
              ),
          ],
        );
      },
    );
  }
}

/// « Ma mission du jour » (le rond orange de l'accueil) : une fenêtre au centre, lisible
/// sur téléphone comme sur ordinateur. La mission de la dernière leçon, la leçon d'où elle
/// vient, et les trois étapes jusqu'à la fleur sur l'arbre.
Future<void> showMissionOfDay(BuildContext context) => showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (context) => const _MissionDialog(),
    );

class _MissionDialog extends StatelessWidget {
  const _MissionDialog();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: derniereLecon(),
      builder: (context, snap) => snap.connectionState != ConnectionState.done
          ? const SizedBox.shrink()
          : _dialog(context, snap.data),
    );
  }

  Widget _dialog(BuildContext context, String? lessonId) {
    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 22),
          child: lessonId == null
              ? _empty(context)
              : FutureBuilder<Lesson?>(
                  future: LessonRepository.byId(lessonId),
                  builder: (context, snap) {
                    final lesson = snap.data;
                    if (lesson == null) return const SizedBox(height: 120);
                    return ListenableBuilder(
                      listenable: progressStore,
                      builder: (context, _) => _content(context, lesson),
                    );
                  },
                ),
        ),
      ),
    );
  }

  Widget _top(BuildContext context) => Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: const BoxDecoration(color: AppColors.sunBg, shape: BoxShape.circle),
            child: const Icon(Icons.track_changes_rounded, color: AppColors.sunInk, size: 28),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text('Ma mission du jour', style: titleStyle(22))),
          IconButton(
            tooltip: 'Fermer',
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      );

  Widget _empty(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _top(context),
          const SizedBox(height: 14),
          Text('Termine une leçon sur ton chemin : sa mission t\'attendra ici.',
              style: bodyStyle(17, weight: FontWeight.w700, height: 1.4)),
          const SizedBox(height: 18),
          PillButton(label: 'D\'accord', onPressed: () => Navigator.of(context).pop()),
          const MesMissions(),
        ],
      );

  Widget _content(BuildContext context, Lesson lesson) {
    final u = universeById(lesson.universe);
    final validated = progressStore.isValidated(lesson.id);
    final claimed = progressStore.isClaimed(lesson.id);
    final step = validated ? 3 : (claimed ? 2 : 1);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _top(context),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(color: u.bg, borderRadius: BorderRadius.circular(20)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(u.icon, color: u.fg, size: 16),
                const SizedBox(width: 6),
                Flexible(
                  child: Text('Leçon : ${lesson.title}',
                      overflow: TextOverflow.ellipsis,
                      style: bodyStyle(13, weight: FontWeight.w800, color: u.fg)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.sunBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.sunLine),
          ),
          child: Text(lesson.mission, style: bodyStyle(19, weight: FontWeight.w800, height: 1.4)),
        ),
        const SizedBox(height: 16),
        _Steps(step: step),
        const SizedBox(height: 16),
        if (validated)
          const FeedbackBanner(text: 'Mission validée ! Une fleur a éclos sur ton arbre.', positive: true)
        else if (claimed)
          const FeedbackBanner(text: 'Super ! Papa ou Maman va la valider dans l\'espace parents.', positive: false)
        else
          PillButton(
            label: 'Je l\'ai faite !',
            background: AppColors.sun,
            foreground: AppColors.sunText,
            onPressed: () => progressStore.claimMission(lesson.id),
          ),
        MesMissions(sauf: lesson.id),
      ],
    );
  }
}

/// Les trois étapes de la mission : je la fais, je dis « c'est fait », Papa ou Maman valide.
class _Steps extends StatelessWidget {
  const _Steps({required this.step});

  /// 1 : à faire ; 2 : dite faite, en attente du parent ; 3 : validée.
  final int step;

  @override
  Widget build(BuildContext context) {
    const labels = ['Je la fais', 'Je dis : c\'est fait', 'Papa ou Maman valide : une fleur'];
    const icons = [Icons.directions_run_rounded, Icons.record_voice_over_rounded, Icons.local_florist_rounded];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < 3; i++) ...[
          Expanded(
            child: Column(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: i < step - 1 || step == 3
                        ? AppColors.green
                        : (i == step - 1 ? AppColors.sun : const Color(0xFFEDEFEA)),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    i < step - 1 || step == 3 ? Icons.check_rounded : icons[i],
                    color: i < step - 1 || step == 3
                        ? Colors.white
                        : (i == step - 1 ? AppColors.sunText : AppColors.muted),
                    size: 22,
                  ),
                ),
                const SizedBox(height: 6),
                Text(labels[i],
                    textAlign: TextAlign.center,
                    style: bodyStyle(12, weight: FontWeight.w700, color: AppColors.muted, height: 1.25)),
              ],
            ),
          ),
          if (i < 2)
            Padding(
              padding: const EdgeInsets.only(top: 19),
              child: Container(width: 16, height: 3, color: const Color(0xFFDADFD8)),
            ),
        ],
      ],
    );
  }
}
