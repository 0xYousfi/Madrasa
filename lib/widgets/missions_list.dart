import 'package:flutter/material.dart';

import '../models/journey.dart';
import '../models/lesson.dart';
import '../models/progress.dart';
import '../theme.dart';

/// La dernière leçon faite, dans l'ordre du chemin (une pause-jeu ou un défi faits ensuite
/// ne cachent plus sa mission).
Future<String?> derniereLecon() async {
  final done = progressStore.done;
  String? last;
  for (final l in await JourneyRepository.levels()) {
    for (final id in l.lessonIds) {
      if (done.contains(id)) last = id;
    }
  }
  return last;
}

/// Missions des leçons faites que l'enfant n'a pas encore dit avoir faites.
int missionsAFaire() => [
      for (final k in progressStore.done)
        if (!k.contains(':') && !progressStore.isClaimed(k)) k,
    ].length;

/// Toutes les missions de l'enfant qui attendent encore : celles des leçons terminées,
/// pas encore validées par le parent. L'enfant dit « Je l'ai faite ! », puis le parent valide
/// (un signal l'attend sur le bouton de l'espace parents). Ces missions comptent pour ouvrir
/// le niveau suivant (75 % du niveau).
class MesMissions extends StatelessWidget {
  const MesMissions({super.key, this.sauf});

  /// La mission déjà montrée au-dessus (la dernière leçon).
  final String? sauf;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Lesson>>(
      future: LessonRepository.all(),
      builder: (context, snap) {
        final lessons = snap.data;
        if (lessons == null) return const SizedBox.shrink();
        return ListenableBuilder(
          listenable: progressStore,
          builder: (context, _) {
            final done = progressStore.done;
            final attente = [
              for (final l in lessons.reversed)
                if (done.contains(l.id) && !progressStore.isValidated(l.id) && l.id != sauf) l,
            ];
            if (attente.isEmpty) return const SizedBox.shrink();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 18),
                Text('MES AUTRES MISSIONS (${attente.length})',
                    style: bodyStyle(13, weight: FontWeight.w800, color: AppColors.sunInk)),
                const SizedBox(height: 8),
                for (final l in attente) _Ligne(lesson: l),
              ],
            );
          },
        );
      },
    );
  }
}

class _Ligne extends StatelessWidget {
  const _Ligne({required this.lesson});

  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    final claimed = progressStore.isClaimed(lesson.id);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: claimed ? const Color(0xFFF6F7F4) : AppColors.sunBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: claimed ? AppColors.line : AppColors.sunLine),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(lesson.title, style: bodyStyle(12, weight: FontWeight.w800, color: AppColors.muted)),
                const SizedBox(height: 2),
                Text(lesson.mission, style: bodyStyle(14, weight: FontWeight.w700, height: 1.3)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          claimed
              ? Text('En attente\nde Papa ou Maman',
                  textAlign: TextAlign.center, style: bodyStyle(11, weight: FontWeight.w800, color: AppColors.muted))
              : FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.sun,
                    foregroundColor: AppColors.sunText,
                    shape: const StadiumBorder(),
                    minimumSize: const Size(0, 40),
                  ),
                  onPressed: () => progressStore.claimMission(lesson.id),
                  child: const Text('Je l\'ai faite !'),
                ),
        ],
      ),
    );
  }
}
