import 'package:flutter/material.dart';

import '../models/journey.dart';
import '../models/profiles.dart';
import '../models/progress.dart';
import '../models/tree_stats.dart';
import '../models/universes.dart';
import '../theme.dart';
import '../widgets/avatar.dart';
import '../widgets/common.dart';
import '../widgets/growing_tree.dart';

/// « Mon arbre » : l'arbre de l'enfant qui joue, qui grandit avec ce qu'il apprend.
class TreeScreen extends StatelessWidget {
  const TreeScreen({super.key});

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
              listenable: Listenable.merge([profileStore, progressStore]),
              builder: (context, _) {
                final p = profileStore.active;
                final stats = TreeStats.of(levels, progressStore.done);
                // Les feuilles gagnées depuis la dernière visite poussent sous ses yeux.
                final seen = progressStore.treeSeen ?? 0;
                if (seen != stats.leaves) {
                  WidgetsBinding.instance
                      .addPostFrameCallback((_) => progressStore.setTreeSeen(stats.leaves));
                }
                // Le défi contre soi-même : ce qui a poussé ces 7 derniers jours.
                final week = TreeStats.of(levels,
                        progressStore.doneSince(DateTime.now().subtract(const Duration(days: 6))))
                    .leaves;
                final branches = [
                  for (final e in stats.byUniverse.entries)
                    if (e.value > 0) (universeById(e.key), e.value),
                ];
                return ListView(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                  children: [
                    Row(
                      children: [
                        const RoundBackButton(),
                        const SizedBox(width: 12),
                        if (p != null) Avatar(id: p.avatar, size: 44),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p == null ? 'Mon arbre' : 'L\'arbre de ${p.name}',
                                  maxLines: 1, overflow: TextOverflow.ellipsis, style: titleStyle(24)),
                              Text(stats.stageName, style: bodyStyle(14, color: AppColors.muted)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Container(
                      height: 330,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(28),
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFFE7F5FA), AppColors.ground],
                        ),
                      ),
                      child: Stack(
                        children: [
                          Align(
                            alignment: Alignment.bottomCenter,
                            child: GrowingTree(
                                stats: stats,
                                size: const Size(310, 310),
                                animated: true,
                                seenLeaves: seen),
                          ),
                          if (week > 0)
                            Positioned(
                              top: 12,
                              right: 12,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Text('+$week feuille${week > 1 ? 's' : ''} cette semaine',
                                    style: bodyStyle(13, weight: FontWeight.w800, color: AppColors.green)),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        _Stat(value: stats.leaves, label: 'feuilles', hint: 'leçons finies', color: AppColors.green),
                        const SizedBox(width: 10),
                        _Stat(value: stats.flowers, label: 'fleurs', hint: 'missions validées', color: AppColors.sunInk),
                        const SizedBox(width: 10),
                        _Stat(value: stats.fruits, label: 'fruits', hint: 'univers finis', color: const Color(0xFFB4232A)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text('Mes branches', style: bodyStyle(15, weight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    if (branches.isEmpty)
                      Text('Termine ta première leçon : une feuille poussera ici !',
                          style: bodyStyle(14, color: AppColors.muted))
                    else
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final (u, n) in branches)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(color: u.bg, borderRadius: BorderRadius.circular(14)),
                              child: Text('${u.label} · $n',
                                  style: bodyStyle(14, weight: FontWeight.w800, color: u.fg)),
                            ),
                        ],
                      ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: () => Navigator.of(context).pushNamed('/tresors'),
                      icon: const Icon(Icons.diamond_rounded),
                      label: const Text('Mes trésors'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFB07A10),
                        minimumSize: const Size.fromHeight(52),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
                        textStyle: titleStyle(18),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 58,
                      child: FilledButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.green,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(29)),
                          textStyle: titleStyle(20, color: Colors.white),
                        ),
                        child: const Text('Continuer le chemin'),
                      ),
                    ),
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

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, required this.hint, required this.color});

  final int value;
  final String label;
  final String hint;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.line, width: 1.5),
        ),
        child: Column(
          children: [
            Text('$value', style: titleStyle(26, color: color)),
            Text(label, style: bodyStyle(13, color: AppColors.muted)),
            Text(hint,
                textAlign: TextAlign.center,
                style: bodyStyle(11, weight: FontWeight.w600, color: AppColors.muted)),
          ],
        ),
      ),
    );
  }
}
