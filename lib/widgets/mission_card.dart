import 'package:flutter/material.dart';

import '../models/lesson.dart';
import '../models/progress.dart';
import '../theme.dart';
import 'common.dart';

/// La mission de la dernière leçon : l'enfant dit qu'il l'a faite, le parent la valide
/// (une fleur éclot alors sur son arbre). Enregistrée pour l'enfant qui joue.
class MissionCard extends StatelessWidget {
  const MissionCard({super.key});

  @override
  Widget build(BuildContext context) {
    final last = progressStore.last;
    final lessonId = last != null && !last.contains(':') ? last : null;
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
                text: 'Super ! Papa ou maman va valider ta mission.',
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
