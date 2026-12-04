import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models/curriculum.dart';
import '../models/journey.dart';
import '../models/profiles.dart';
import '../models/progress.dart';
import '../models/tree_stats.dart';
import '../models/universes.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/journey_map.dart';
import '../widgets/mission_card.dart';
import '../widgets/tree.dart';

/// Bibliothèque : l'arbre des bonnes actions, la mission du jour et les univers,
/// pour revoir les étapes déjà ouvertes sur le chemin.
class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<List<Level>>(
          future: JourneyRepository.levels(),
          builder: (context, snap) {
            final levels = snap.data;
            if (levels == null) {
              return const Center(child: CircularProgressIndicator(color: AppColors.green));
            }
            return ListenableBuilder(
              listenable: Listenable.merge([appState, progressStore]),
              builder: (context, _) {
                final views = computeJourney(levels, progressStore.done,
                    unlockAll: progressStore.unlockAll);
                final stops = {for (final u in universes) u.id: libraryStops(views, u.id)};
                return ListView(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                  children: [
                    const ScreenHeader(
                      overline: 'MES UNIVERS',
                      title: 'Bibliothèque',
                      overlineColor: AppColors.green,
                    ),
                    const SizedBox(height: 14),
                    _TreeCard(stats: TreeStats.of(levels, progressStore.done)),
                    const SizedBox(height: 12),
                    const MissionCard(),
                    const SizedBox(height: 12),
                    const _GamesCard(),
                    const SizedBox(height: 12),
                    const _FriseCard(),
                    const SizedBox(height: 16),
                    Text('Mes univers', style: titleStyle(20)),
                    const SizedBox(height: 4),
                    Text('Revois les étapes déjà ouvertes sur ton chemin.',
                        style: bodyStyle(13, weight: FontWeight.w500, color: AppColors.muted)),
                    const SizedBox(height: 10),
                    _UniverseGrid(stops: stops),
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

/// L'entrée de la frise du temps : l'histoire du commencement jusqu'à aujourd'hui.
class _FriseCard extends StatelessWidget {
  const _FriseCard();

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => Navigator.of(context).pushNamed('/frise'),
      child: SoftCard(
        color: const Color(0xFFE3F1EF),
        borderColor: const Color(0xFFBFDDD8),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: const BoxDecoration(color: AppColors.teal, shape: BoxShape.circle),
              child: const Icon(Icons.timeline_rounded, color: Colors.white, size: 32),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('La frise du temps', style: titleStyle(19)),
                  Text('Du commencement jusqu\'à toi, aujourd\'hui.',
                      style: bodyStyle(13, weight: FontWeight.w600, color: AppColors.muted)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.teal, size: 32),
          ],
        ),
      ),
    );
  }
}

/// L'entrée de la salle de jeux (les jeux de l'esprit).
class _GamesCard extends StatelessWidget {
  const _GamesCard();

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => Navigator.of(context).pushNamed('/jeux'),
      child: SoftCard(
        color: const Color(0xFFF3EEFB),
        borderColor: const Color(0xFFDCD3EE),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: const BoxDecoration(color: Color(0xFF5B3A9E), shape: BoxShape.circle),
              child: const Icon(Icons.extension_rounded, color: Colors.white, size: 32),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Les jeux de l\'esprit', style: titleStyle(19)),
                  Text('Mémoire, concentration : entraîne ton esprit !',
                      style: bodyStyle(13, weight: FontWeight.w600, color: AppColors.muted)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Color(0xFF5B3A9E), size: 32),
          ],
        ),
      ),
    );
  }
}

class _TreeCard extends StatelessWidget {
  const _TreeCard({required this.stats});

  final TreeStats stats;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => Navigator.of(context).pushNamed('/arbre'),
      child: SoftCard(
        child: Row(
          children: [
            TreeIllustration(flowers: stats.flowers, size: const Size(78, 88)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Mon arbre', style: titleStyle(19)),
                  const SizedBox(height: 4),
                  Text(
                      '${stats.leaves} feuille${stats.leaves > 1 ? 's' : ''}, ${stats.flowers} fleur${stats.flowers > 1 ? 's' : ''}, ${stats.fruits} fruit${stats.fruits > 1 ? 's' : ''}',
                      style: bodyStyle(14, color: AppColors.muted)),
                  const SizedBox(height: 4),
                  Text(stats.stageName,
                      style: bodyStyle(13, weight: FontWeight.w800, color: AppColors.green)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// « 2 / 3 étapes » : étapes terminées sur étapes écrites de l'univers.
String _progressText(List<(PathStep, StopState)> stops) {
  final available = stops.where((s) => s.$1.isAvailable).length;
  final done = stops.where((s) => s.$2 == StopState.done).length;
  return available == 0 ? 'Bientôt' : '$done / $available étape${available > 1 ? 's' : ''}';
}

class _UniverseGrid extends StatelessWidget {
  const _UniverseGrid({required this.stops});

  final Map<String, List<(PathStep, StopState)>> stops;

  @override
  Widget build(BuildContext context) {
    final tiles = universes.where((u) => u.id != 'arabe').toList();
    return Column(
      children: [
        for (var i = 0; i < tiles.length; i += 2) ...[
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _UniverseTile(u: tiles[i], stops: stops[tiles[i].id]!)),
                const SizedBox(width: 10),
                Expanded(
                  child: i + 1 < tiles.length
                      ? _UniverseTile(u: tiles[i + 1], stops: stops[tiles[i + 1].id]!)
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
        _ArabicTile(u: universeById('arabe'), stops: stops['arabe']!),
      ],
    );
  }
}

class _UniverseTile extends StatelessWidget {
  const _UniverseTile({required this.u, required this.stops});

  final Universe u;
  final List<(PathStep, StopState)> stops;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: u.bg,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.of(context).pushNamed('/univers', arguments: u.id),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(u.icon, size: 26, color: u.fg),
              const SizedBox(height: 6),
              Text(u.label, style: bodyStyle(15, weight: FontWeight.w800, height: 1.2)),
              const SizedBox(height: 4),
              Text(_progressText(stops), style: bodyStyle(12, color: u.fg)),
            ],
          ),
        ),
      ),
    );
  }
}

class _ArabicTile extends StatelessWidget {
  const _ArabicTile({required this.u, required this.stops});

  final Universe u;
  final List<(PathStep, StopState)> stops;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: u.bg,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.of(context).pushNamed('/univers', arguments: u.id),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              ExcludeSemantics(
                child: Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text('ب', style: titleStyle(26, color: u.fg)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(u.label, style: bodyStyle(15, weight: FontWeight.w800)),
                    Text(_progressText(stops), style: bodyStyle(12, color: u.fg)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Les étapes d'un univers, sur une carte, dans l'ordre du chemin.
class UniverseMapScreen extends StatelessWidget {
  const UniverseMapScreen({super.key, required this.universeId});

  final String universeId;

  @override
  Widget build(BuildContext context) {
    final u = universeById(universeId);
    return Scaffold(
      backgroundColor: u.bg,
      body: FutureBuilder<List<Level>>(
        future: JourneyRepository.levels(),
        builder: (context, snap) {
          final levels = snap.data;
          return ListenableBuilder(
            listenable: progressStore,
            builder: (context, _) {
              final stops = levels == null
                  ? const <(PathStep, StopState)>[]
                  : libraryStops(
                      computeJourney(levels, progressStore.done,
                          unlockAll: progressStore.unlockAll),
                      universeId);
              return Column(
                children: [
                  _MapHeader(universe: u, stops: stops),
                  Expanded(
                    child: levels == null
                        ? Center(child: CircularProgressIndicator(color: u.fg))
                        : stops.isEmpty
                            ? Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(24),
                                  child: Text('Avance sur ton chemin pour découvrir cet univers.',
                                      textAlign: TextAlign.center, style: bodyStyle(16)),
                                ))
                            : JourneyMap(
                                walkedColor: u.fg,
                                avatarId: profileStore.active?.avatar,
                                sections: [
                                  MapSection(stops: [
                                    for (final (step, state) in stops)
                                      MapStop(
                                        step: step,
                                        state: state,
                                        color: u.fg,
                                        hint: switch (state) {
                                          StopState.done => 'Revoir',
                                          StopState.current || StopState.open => 'Sur ton chemin',
                                          _ => null,
                                        },
                                        onTap: () => openStop(context, step, state,
                                            review: true,
                                            lockedMessage:
                                                'Cette étape s\'ouvrira quand tu l\'atteindras sur ton chemin.'),
                                      ),
                                  ]),
                                ],
                              ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _MapHeader extends StatelessWidget {
  const _MapHeader({required this.universe, required this.stops});

  final Universe universe;
  final List<(PathStep, StopState)> stops;

  @override
  Widget build(BuildContext context) {
    final done = stops.where((s) => s.$2 == StopState.done).length;
    final available = stops.where((s) => s.$1.isAvailable).length;
    final subtitle = available == 0
        ? 'Les étapes arrivent bientôt'
        : '$done étape${done > 1 ? 's' : ''} à revoir · on avance sur son chemin';
    return Container(
      color: universe.fg,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 16, 14),
          child: Row(
            children: [
              IconButton(
                tooltip: 'Retour',
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(universe.label, style: titleStyle(20, color: Colors.white)),
                    Text(subtitle,
                        style: bodyStyle(13, color: Colors.white.withValues(alpha: 0.85))),
                  ],
                ),
              ),
              Icon(universe.icon, color: Colors.white, size: 26),
            ],
          ),
        ),
      ),
    );
  }
}
