import 'package:flutter/material.dart';

import '../../theme.dart';
import '../../widgets/common.dart';
import '../../widgets/journey_map.dart';

/// Les jeux de l'esprit construits (docs/jeux/programme.md).
class GameInfo {
  const GameInfo({
    required this.id,
    required this.title,
    required this.skill,
    required this.route,
    required this.icon,
    required this.color,
    required this.lowerIsBetter,
    required this.recordLabel,
  });

  final String id;
  final String title;
  final String skill;
  final String route;
  final IconData icon;
  final Color color;

  /// Record : le plus petit score (essais) ou le plus grand (dattes).
  final bool lowerIsBetter;
  final String Function(int) recordLabel;
}

final games = <GameInfo>[
  GameInfo(
    id: 'paires',
    title: 'Les paires',
    skill: 'Mémoire',
    route: '/jeux/paires',
    icon: Icons.style_rounded,
    color: const Color(0xFF5B3A9E),
    lowerIsBetter: true,
    recordLabel: (n) => '$n essais',
  ),
  GameInfo(
    id: 'dattes',
    title: 'Attrape les dattes',
    skill: 'Contrôle de soi',
    route: '/jeux/dattes',
    icon: Icons.touch_app_rounded,
    color: const Color(0xFF8A4B00),
    lowerIsBetter: false,
    recordLabel: (n) => '$n dattes',
  ),
  GameInfo(
    id: 'cubes',
    title: 'La tour de cubes',
    skill: 'Nombres et espace',
    route: '/jeux/cubes',
    icon: Icons.view_in_ar_rounded,
    color: const Color(0xFF0F6B63),
    lowerIsBetter: false,
    recordLabel: (n) => '$n tours sur 5',
  ),
  GameInfo(
    id: 'cube',
    title: 'Le cube des formes',
    skill: 'Tourner dans sa tête',
    route: '/jeux/cube',
    icon: Icons.threed_rotation_rounded,
    color: const Color(0xFFB4232A),
    lowerIsBetter: false,
    recordLabel: (n) => '$n cubes sur 5',
  ),
  GameInfo(
    id: 'labyrinthe',
    title: 'Le labyrinthe en relief',
    skill: 'Logique',
    route: '/jeux/labyrinthe',
    icon: Icons.route_rounded,
    color: const Color(0xFF1F6F4A),
    lowerIsBetter: false,
    recordLabel: (n) => '$n labyrinthes sur 3',
  ),
];

/// L'en-tête d'un jeu : retour, titre, compétence et niveau.
class GameHeader extends StatelessWidget {
  const GameHeader({super.key, required this.info, required this.level});

  final GameInfo info;
  final int level;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
      child: Row(
        children: [
          const RoundBackButton(),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(info.title, style: titleStyle(22)),
                Text('${info.skill} · niveau $level', style: bodyStyle(13, weight: FontWeight.w700, color: info.color)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// La fin d'une partie : le résultat, le record, le niveau ; rejouer ou revenir.
class GameEnd extends StatelessWidget {
  const GameEnd({
    super.key,
    required this.title,
    required this.message,
    required this.record,
    required this.change,
    required this.onReplay,
    required this.color,
    this.fromPath = false,
  });

  /// Partie lancée depuis une pause-jeu du chemin : on y retourne ensuite.
  final bool fromPath;

  final String title;
  final String message;
  final bool record;
  final int change;
  final VoidCallback onReplay;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: SoftCard(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(record ? Icons.emoji_events_rounded : Icons.favorite_rounded, color: AppColors.sun, size: 56),
              const SizedBox(height: 8),
              Text(title, textAlign: TextAlign.center, style: titleStyle(24, color: color)),
              const SizedBox(height: 8),
              Text(message, textAlign: TextAlign.center, style: bodyStyle(16, weight: FontWeight.w600, height: 1.4)),
              if (record) ...[
                const SizedBox(height: 8),
                Text('Nouveau record !', style: titleStyle(18, color: AppColors.sunInk)),
              ],
              if (change != 0) ...[
                const SizedBox(height: 8),
                Text(change > 0 ? 'Tu passes au niveau suivant !' : 'On revient un niveau plus doux, pour t\'entraîner.',
                    textAlign: TextAlign.center,
                    style: bodyStyle(14, weight: FontWeight.w800, color: AppColors.green)),
              ],
              const SizedBox(height: 18),
              if (fromPath) ...[
                PillButton(label: 'Continuer mon chemin', onPressed: () => backToPath(context), background: color),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: onReplay,
                  child: Text('Rejouer', style: bodyStyle(15, weight: FontWeight.w800, color: color)),
                ),
              ] else ...[
                PillButton(label: 'Rejouer', onPressed: onReplay, background: color),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  child: Text('Revenir à la salle de jeux', style: bodyStyle(15, weight: FontWeight.w800, color: color)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
