import 'package:flutter/material.dart';

import '../models/curriculum.dart';
import '../models/journey.dart';
import '../models/progress.dart';
import '../models/universes.dart';
import '../theme.dart';
import '../widgets/journey_map.dart';

/// Bibliothèque : les cinq univers, pour revoir les étapes déjà ouvertes sur le chemin.
class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.ground,
        title: Text('Bibliothèque', style: titleStyle(22)),
      ),
      body: FutureBuilder<List<Level>>(
        future: JourneyRepository.levels(),
        builder: (context, snap) {
          final levels = snap.data;
          if (levels == null) {
            return const Center(child: CircularProgressIndicator(color: AppColors.green));
          }
          return ListenableBuilder(
            listenable: progressStore,
            builder: (context, _) {
              final views = computeJourney(levels, progressStore.done,
                  unlockAll: progressStore.unlockAll);
              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  Text('Revois les étapes que tu as déjà ouvertes sur ton chemin.',
                      style: bodyStyle(15, weight: FontWeight.w600, color: AppColors.muted)),
                  const SizedBox(height: 14),
                  for (final u in universes) ...[
                    _UniverseTile(universe: u, stops: libraryStops(views, u.id)),
                    const SizedBox(height: 10),
                  ],
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _UniverseTile extends StatelessWidget {
  const _UniverseTile({required this.universe, required this.stops});

  final Universe universe;
  final List<(PathStep, StopState)> stops;

  @override
  Widget build(BuildContext context) {
    final opened = stops.where((s) => s.$2 == StopState.done || s.$2 == StopState.open).length;
    final available = stops.where((s) => s.$1.isAvailable).length;
    return Material(
      color: universe.bg,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.of(context).pushNamed('/univers', arguments: universe.id),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Icon(universe.icon, size: 30, color: universe.fg),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(universe.label, style: bodyStyle(16, weight: FontWeight.w800)),
                    Text(
                      available == 0
                          ? 'Bientôt'
                          : '$opened étape${opened > 1 ? 's' : ''} ouverte${opened > 1 ? 's' : ''} sur $available',
                      style: bodyStyle(13, color: universe.fg),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: universe.fg),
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
                                child: Text('Les étapes arrivent bientôt.', style: bodyStyle(16)))
                            : JourneyMap(
                                walkedColor: u.fg,
                                sections: [
                                  MapSection(stops: [
                                    for (final (step, state) in stops)
                                      MapStop(
                                        step: step,
                                        state: state,
                                        color: u.fg,
                                        onTap: () => openStop(context, step, state,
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
        : '$done étape${done > 1 ? 's' : ''} terminée${done > 1 ? 's' : ''} sur $available';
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
