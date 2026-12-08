import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models/frise.dart';
import '../models/progress.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/journey_map.dart';

/// La frise du temps : les deux récits du chemin, chacun dans l'ordre du temps
/// (docs/chemin.md). Un épisode s'allume quand l'enfant a fait sa leçon ; le suivant
/// s'annonce, les autres restent à découvrir. Aucun prophète n'est dessiné.
class FriseScreen extends StatelessWidget {
  const FriseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<Frise>(
          future: Frise.load(),
          builder: (context, snap) {
            final frise = snap.data;
            if (frise == null) {
              return const Center(child: CircularProgressIndicator(color: AppColors.green));
            }
            return ListenableBuilder(
              listenable: progressStore,
              builder: (context, _) {
                final done = progressStore.done;
                return ListView(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                  children: [
                    const ScreenHeader(
                      overline: 'MON HISTOIRE',
                      title: 'La frise du temps',
                      overlineColor: AppColors.teal,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Les histoires avancent dans l\'ordre, du commencement jusqu\'à aujourd\'hui. '
                      'Chaque leçon de ton chemin allume un moment de l\'histoire.',
                      style: bodyStyle(14, weight: FontWeight.w600, color: AppColors.muted, height: 1.4),
                    ),
                    for (final s in frise.strands) ...[
                      const SizedBox(height: 18),
                      Text(s.title, style: titleStyle(20)),
                      const SizedBox(height: 8),
                      _Strand(strand: s, done: done),
                    ],
                    const SizedBox(height: 18),
                    _Today(name: appState.childName),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _Strand extends StatelessWidget {
  const _Strand({required this.strand, required this.done});

  final Strand strand;
  final Set<String> done;

  @override
  Widget build(BuildContext context) {
    final eps = strand.episodes;
    final lived = [for (final e in eps) e.isLived(done)];
    // Le prochain épisode : le premier pas encore vécu.
    final next = lived.indexOf(false);
    final shown = next < 0 ? eps.length : next + 1;
    final hidden = eps.length - shown;
    return SoftCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < shown; i++)
            _EpisodeRow(
              episode: eps[i],
              lived: lived[i],
              last: i == shown - 1 && hidden == 0,
            ),
          if (hidden > 0)
            Padding(
              padding: const EdgeInsets.only(left: 4, top: 2, bottom: 4),
              child: Row(
                children: [
                  const SizedBox(width: 28, child: Icon(Icons.more_vert_rounded, color: AppColors.line)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Encore $hidden moment${hidden > 1 ? 's' : ''} à découvrir',
                      style: bodyStyle(13, weight: FontWeight.w700, color: AppColors.muted),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _EpisodeRow extends StatelessWidget {
  const _EpisodeRow({required this.episode, required this.lived, required this.last});

  final Episode episode;
  final bool lived;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final dot = Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: lived ? AppColors.green : AppColors.sunBg,
        shape: BoxShape.circle,
        border: Border.all(color: lived ? AppColors.green : AppColors.sunLine, width: 2),
      ),
      child: Icon(lived ? Icons.check_rounded : Icons.auto_awesome_rounded,
          size: 16, color: lived ? Colors.white : AppColors.sunInk),
    );
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      child: Row(
        children: [
          dot,
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(episode.title,
                    style: bodyStyle(15, weight: FontWeight.w800, color: lived ? AppColors.ink : AppColors.muted)),
                if (!lived)
                  Text('Bientôt sur ton chemin', style: bodyStyle(12, weight: FontWeight.w700, color: AppColors.sunInk)),
              ],
            ),
          ),
          // L'histoire de Papi de cet épisode, débloquée avec sa leçon.
          if (lived && episode.storyId != null)
            IconButton(
              tooltip: 'Papi raconte',
              onPressed: () => Navigator.of(context).pushNamed('/papi', arguments: episode.storyId),
              icon: const Icon(Icons.auto_stories_rounded, size: 22, color: AppColors.sunInk),
            ),
          if (lived && episode.lessonId != null)
            const Icon(Icons.replay_rounded, size: 20, color: AppColors.green),
        ],
      ),
    );
    if (!lived || episode.lessonId == null) return row;
    return Semantics(
      button: true,
      label: 'Revoir : ${episode.title}',
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.of(context).pushNamed('/lecon', arguments: Review(episode.lessonId!)),
        child: row,
      ),
    );
  }
}

/// Au bout de la frise : aujourd'hui, l'enfant et sa famille.
class _Today extends StatelessWidget {
  const _Today({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final who = name.trim().isEmpty ? 'toi' : 'toi, ${name.trim()}';
    return SoftCard(
      color: const Color(0xFFE3F1EF),
      borderColor: const Color(0xFFBFDDD8),
      child: Row(
        children: [
          const Icon(Icons.home_rounded, color: AppColors.teal, size: 30),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Aujourd\'hui', style: titleStyle(19, color: AppColors.teal)),
                Text('C\'est $who, avec ta famille.',
                    style: bodyStyle(14, weight: FontWeight.w700, height: 1.35)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
