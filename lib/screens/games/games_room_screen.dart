import 'package:flutter/material.dart';

import '../../models/game_stats.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import 'game_common.dart';

/// La salle de jeux : les jeux de l'esprit, avec le niveau et le record de l'enfant.
class GamesRoomScreen extends StatelessWidget {
  const GamesRoomScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: gameStats,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            children: [
              const ScreenHeader(overline: 'MON ESPRIT', title: 'Les jeux de l\'esprit', overlineColor: Color(0xFF5B3A9E)),
              const SizedBox(height: 6),
              Text('Des petits jeux pour entraîner ta mémoire, ta concentration et ta logique. Ils deviennent plus difficiles quand tu avances sur ton chemin.',
                  style: bodyStyle(14, weight: FontWeight.w600, color: AppColors.muted, height: 1.4)),
              const SizedBox(height: 16),
              for (final g in games) ...[
                _GameCard(info: g),
                const SizedBox(height: 12),
              ],
              const SizedBox(height: 6),
              Text('D\'autres jeux arrivent : l\'écho des lettres, la graine patiente, le partage juste…',
                  textAlign: TextAlign.center, style: bodyStyle(13, weight: FontWeight.w600, color: AppColors.muted)),
            ],
          ),
        ),
      ),
    );
  }
}

class _GameCard extends StatelessWidget {
  const _GameCard({required this.info});

  final GameInfo info;

  @override
  Widget build(BuildContext context) {
    final level = gameStats.levelOf(info.id);
    final record = gameStats.recordOf(info.id, level);
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => Navigator.of(context).pushNamed(info.route),
      child: SoftCard(
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(color: info.color.withValues(alpha: 0.12), shape: BoxShape.circle),
              child: Icon(info.icon, color: info.color, size: 32),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(info.title, style: titleStyle(19)),
                  Text('${info.skill} · niveau $level', style: bodyStyle(13, weight: FontWeight.w800, color: info.color)),
                  if (record != null)
                    Text('Ton record à ce niveau : ${info.recordLabel(record)}',
                        style: bodyStyle(13, weight: FontWeight.w600, color: AppColors.muted)),
                ],
              ),
            ),
            Icon(Icons.play_circle_fill_rounded, color: info.color, size: 40),
          ],
        ),
      ),
    );
  }
}
