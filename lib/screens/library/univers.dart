part of '../universe_map_screen.dart';

// La carte d'un univers, ouverte depuis la bibliothèque.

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
                      journeyOf(levels, progressStore),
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
