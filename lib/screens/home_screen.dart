import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models/curriculum.dart';
import '../models/progress.dart';
import '../models/universes.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/tree.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: appState,
          builder: (context, _) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
              children: [
                _Header(name: appState.childName, level: appState.level),
                const SizedBox(height: 14),
                _TreeCard(leaves: appState.leaves, flowers: appState.flowers),
                const SizedBox(height: 12),
                const _MissionCard(),
                const SizedBox(height: 16),
                Text('Mes univers', style: titleStyle(20)),
                const SizedBox(height: 10),
                const _UniverseGrid(),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: const _BottomNav(),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.name, required this.level});

  final String name;
  final int level;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ExcludeSemantics(
          child: Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: const BoxDecoration(color: AppColors.green, shape: BoxShape.circle),
            child: Text(name.substring(0, 1), style: titleStyle(24, color: Colors.white)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Salam $name !', style: titleStyle(24)),
              Text('Explorateur · niveau $level', style: bodyStyle(14, color: AppColors.muted)),
            ],
          ),
        ),
        Semantics(
          button: true,
          label: 'Espace parents',
          child: Material(
            color: Colors.white,
            shape: const CircleBorder(side: BorderSide(color: AppColors.line, width: 1.5)),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => Navigator.of(context).pushNamed('/parents'),
              child: const SizedBox(
                width: 44,
                height: 44,
                child: Icon(Icons.lock_outline_rounded, size: 20, color: AppColors.green),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TreeCard extends StatelessWidget {
  const _TreeCard({required this.leaves, required this.flowers});

  final int leaves;
  final int flowers;

  @override
  Widget build(BuildContext context) {
    final remaining = AppState.leavesPerFlower - leaves;
    return SoftCard(
      child: Row(
        children: [
          TreeIllustration(flowers: flowers, size: const Size(78, 88)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Mon arbre des bonnes actions', style: titleStyle(19)),
                const SizedBox(height: 4),
                Text('$leaves feuilles et $flowers fleurs',
                    style: bodyStyle(14, color: AppColors.muted)),
                const SizedBox(height: 6),
                Semantics(
                  label: 'Progression : $leaves feuilles sur ${AppState.leavesPerFlower}',
                  child: ProgressBar(
                    value: leaves / AppState.leavesPerFlower,
                    color: AppColors.green,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  remaining > 0
                      ? 'Encore $remaining feuilles pour une nouvelle fleur'
                      : 'Une nouvelle fleur va pousser !',
                  style: bodyStyle(13, weight: FontWeight.w500, color: AppColors.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MissionCard extends StatelessWidget {
  const _MissionCard();

  @override
  Widget build(BuildContext context) {
    final claimed = appState.missionClaimed;
    final validated = appState.missionValidated;
    return SoftCard(
      color: AppColors.sunBg,
      borderColor: AppColors.sunLine,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.track_changes_rounded, size: 20, color: AppColors.sunInk),
              const SizedBox(width: 8),
              Text('MISSION DU JOUR',
                  style: bodyStyle(13, weight: FontWeight.w800, color: AppColors.sunInk)),
            ],
          ),
          const SizedBox(height: 8),
          Text('Dire « merci » à 3 personnes aujourd\'hui',
              style: titleStyle(20).copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          if (validated)
            const FeedbackBanner(
              text: 'Mission validée ! Une feuille a poussé sur ton arbre.',
              positive: true,
            )
          else if (claimed)
            const FeedbackBanner(
              text: 'Super ! Papa ou maman va valider ta mission.',
              positive: false,
            )
          else
            PillButton(
              label: 'C\'est fait ! Je montre à papa ou maman',
              background: AppColors.sun,
              foreground: AppColors.sunText,
              height: 48,
              onPressed: appState.claimMission,
            ),
        ],
      ),
    );
  }
}

/// Ouvre la carte de l'univers.
void _openUniverse(BuildContext context, String universeId) {
  Navigator.of(context).pushNamed('/univers', arguments: universeId);
}

/// « 1 / 2 étapes », calculé depuis le programme et la progression enregistrée.
class _ProgressLabel extends StatelessWidget {
  const _ProgressLabel({required this.universeId, required this.color});

  final String universeId;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<PathStep>>(
      future: CurriculumRepository.of(universeId),
      builder: (context, snap) {
        return ListenableBuilder(
          listenable: progressStore,
          builder: (context, _) {
            final steps = snap.data ?? const <PathStep>[];
            final p = countProgress(steps, progressStore.done);
            final text = p.available == 0
                ? 'Bientôt'
                : '${p.done} / ${p.available} étape${p.available > 1 ? 's' : ''}';
            return Text(text, style: bodyStyle(12, color: color));
          },
        );
      },
    );
  }
}

class _UniverseGrid extends StatelessWidget {
  const _UniverseGrid();

  @override
  Widget build(BuildContext context) {
    final tiles = universes.where((u) => u.id != 'arabe').toList();
    return Column(
      children: [
        for (var row = 0; row < 2; row++) ...[
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _UniverseTile(u: tiles[row * 2])),
                const SizedBox(width: 10),
                Expanded(child: _UniverseTile(u: tiles[row * 2 + 1])),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
        _ArabicTile(u: universeById('arabe')),
      ],
    );
  }
}

class _UniverseTile extends StatelessWidget {
  const _UniverseTile({required this.u});

  final Universe u;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: u.bg,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _openUniverse(context, u.id),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(u.icon, size: 26, color: u.fg),
              const SizedBox(height: 6),
              Text(u.label, style: bodyStyle(15, weight: FontWeight.w800, height: 1.2)),
              const SizedBox(height: 4),
              _ProgressLabel(universeId: u.id, color: u.fg),
            ],
          ),
        ),
      ),
    );
  }
}

class _ArabicTile extends StatelessWidget {
  const _ArabicTile({required this.u});

  final Universe u;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: u.bg,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _openUniverse(context, u.id),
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
                    _ProgressLabel(universeId: u.id, color: u.fg),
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

class _BottomNav extends StatelessWidget {
  const _BottomNav();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.line, width: 1.5)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(icon: Icons.home_rounded, label: 'Accueil', active: true, onTap: () {}),
              _NavItem(
                icon: Icons.nightlight_round,
                label: 'Histoire du soir',
                onTap: () => Navigator.of(context).pushNamed('/lecon'),
              ),
              _NavItem(icon: Icons.emoji_events_outlined, label: 'Mes badges', onTap: () {}),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.green : AppColors.muted;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 2),
            Text(label,
                style: bodyStyle(12,
                    weight: active ? FontWeight.w800 : FontWeight.w700, color: color)),
          ],
        ),
      ),
    );
  }
}
