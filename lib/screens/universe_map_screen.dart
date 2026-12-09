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
import '../widgets/niche.dart' show ZelligePainter;
import '../widgets/tree.dart';

part 'library/univers.dart';

/// Bibliothèque (maquette 20) : la même organisation qu'avant — l'arbre, la mission, les jeux,
/// la frise, les histoires de Papi, puis les univers pour revoir les étapes déjà ouvertes —
/// au style du jardin : cartes avec leur épaisseur, univers en arcs.
class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFBF2),
      body: Stack(
        children: [
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 220,
            child: CustomPaint(painter: ZelligePainter()),
          ),
          SafeArea(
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
                    final views = journeyOf(levels, progressStore);
                    final stops = {for (final u in universes) u.id: libraryStops(views, u.id)};
                    return ListView(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                      children: [
                        Row(
                          children: [
                            const RoundBackButton(),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('MES UNIVERS', style: bodyStyle(12, weight: FontWeight.w800, color: AppColors.green)),
                                Text('Bibliothèque', style: titleStyle(26)),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        _TreeCard(stats: TreeStats.of(levels, progressStore.done)),
                        const SizedBox(height: 14),
                        const MissionCard(),
                        const SizedBox(height: 14),
                        const _Carte(
                          titre: 'Les jeux de l\'esprit',
                          sous: 'Mémoire, concentration : entraîne ton esprit !',
                          fg: Color(0xFF6E5BB8),
                          bg: Color(0xFFF4F1FB),
                          icone: Icons.extension_rounded,
                          route: '/jeux',
                        ),
                        const SizedBox(height: 14),
                        const _Carte(
                          titre: 'La frise du temps',
                          sous: 'Du commencement jusqu\'à toi, aujourd\'hui.',
                          fg: AppColors.teal,
                          bg: Color(0xFFE8F6F3),
                          icone: Icons.timeline_rounded,
                          route: '/frise',
                        ),
                        const SizedBox(height: 14),
                        const _Carte(
                          titre: 'Les histoires de Papi',
                          sous: 'Réécoute celles que ton chemin a débloquées.',
                          fg: Color(0xFFB07A10),
                          bg: Color(0xFFFFF6E0),
                          icone: Icons.auto_stories_rounded,
                          route: '/papi',
                        ),
                        const SizedBox(height: 20),
                        Text('Mes univers', style: titleStyle(21)),
                        Text('Revois les étapes déjà ouvertes sur ton chemin.',
                            style: bodyStyle(13, weight: FontWeight.w600, color: AppColors.muted)),
                        const SizedBox(height: 12),
                        _UniverseGrid(stops: stops),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Une entrée de la bibliothèque : l'icône dans un carré de couleur, le titre, une phrase.
class _Carte extends StatelessWidget {
  const _Carte({
    required this.titre,
    required this.sous,
    required this.fg,
    required this.bg,
    required this.icone,
    required this.route,
  });

  final String titre;
  final String sous;
  final Color fg;
  final Color bg;
  final IconData icone;
  final String route;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$titre. $sous',
      child: GestureDetector(
        onTap: () => Navigator.of(context).pushNamed(route),
        child: ExcludeSemantics(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: [BoxShadow(color: fg.withValues(alpha: 0.25), offset: const Offset(0, 5))],
            ),
            child: Row(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: fg,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [BoxShadow(color: Color.lerp(fg, Colors.black, 0.3)!, offset: const Offset(0, 4))],
                  ),
                  child: Icon(icone, color: Colors.white, size: 30),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(titre, style: titleStyle(19)),
                      Text(sous, style: bodyStyle(13, weight: FontWeight.w700, color: AppColors.muted, height: 1.25)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: fg, size: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Mon arbre : un petit coin de jardin.
class _TreeCard extends StatelessWidget {
  const _TreeCard({required this.stats});

  final TreeStats stats;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Mon arbre : ${stats.leaves} feuilles, ${stats.flowers} fleurs, ${stats.fruits} fruits',
      child: GestureDetector(
        onTap: () => Navigator.of(context).pushNamed('/arbre'),
        child: ExcludeSemantics(
          child: Container(
            padding: const EdgeInsets.fromLTRB(10, 8, 12, 8),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFD7ECFA), Color(0xFFEAF5E1)]),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: const [BoxShadow(color: Color(0xFFCFE3D3), offset: Offset(0, 5))],
            ),
            child: Row(
              children: [
                TreeIllustration(flowers: stats.flowers, size: const Size(78, 84)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Mon arbre', style: titleStyle(20)),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          _Compte(icone: Icons.eco_rounded, n: stats.leaves, couleur: AppColors.green),
                          _Compte(icone: Icons.local_florist_rounded, n: stats.flowers, couleur: const Color(0xFFB4232A)),
                          _Compte(icone: Icons.circle, n: stats.fruits, couleur: const Color(0xFF9A4A0B)),
                        ],
                      ),
                      Text(stats.stageName, style: bodyStyle(12, weight: FontWeight.w700, color: AppColors.muted)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: AppColors.green, size: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Compte extends StatelessWidget {
  const _Compte({required this.icone, required this.n, required this.couleur});

  final IconData icone;
  final int n;
  final Color couleur;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icone, size: 16, color: couleur),
            const SizedBox(width: 3),
            Text('$n', style: bodyStyle(15, weight: FontWeight.w800, color: couleur)),
          ],
        ),
      );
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
    final tiles = universes.toList();
    return Column(
      children: [
        for (var i = 0; i < tiles.length; i += 2) ...[
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _UniverseTile(u: tiles[i], stops: stops[tiles[i].id]!)),
                const SizedBox(width: 12),
                Expanded(
                  child: i + 1 < tiles.length
                      ? _UniverseTile(u: tiles[i + 1], stops: stops[tiles[i + 1].id]!)
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

/// Un univers : une porte en arc à sa couleur, son nom, un point par étape (plein : faite).
class _UniverseTile extends StatelessWidget {
  const _UniverseTile({required this.u, required this.stops});

  final Universe u;
  final List<(PathStep, StopState)> stops;

  @override
  Widget build(BuildContext context) {
    final available = stops.where((s) => s.$1.isAvailable).length;
    final done = stops.where((s) => s.$2 == StopState.done).length;
    return Semantics(
      button: true,
      label: '${u.label}, ${_progressText(stops)}',
      child: GestureDetector(
        onTap: () => Navigator.of(context).pushNamed('/univers', arguments: u.id),
        child: ExcludeSemantics(
          child: Container(
            padding: const EdgeInsets.fromLTRB(8, 14, 8, 12),
            decoration: BoxDecoration(
              color: u.bg,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(46), bottom: Radius.circular(18)),
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: [BoxShadow(color: u.fg.withValues(alpha: 0.2), offset: const Offset(0, 5))],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                u.id == 'arabe'
                    ? Text('ا ب', textDirection: TextDirection.rtl, style: titleStyle(24, color: u.fg))
                    : Icon(u.icon, size: 28, color: u.fg),
                const SizedBox(height: 4),
                Text(u.label, textAlign: TextAlign.center, style: bodyStyle(14, weight: FontWeight.w800, color: u.fg, height: 1.2)),
                const SizedBox(height: 6),
                if (available > 0 && available <= 12)
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 4,
                    runSpacing: 4,
                    children: [
                      for (var k = 0; k < available; k++)
                        Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                            color: k < done ? u.fg : u.fg.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                const SizedBox(height: 4),
                Text(_progressText(stops), style: bodyStyle(12, weight: FontWeight.w700, color: AppColors.muted)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
