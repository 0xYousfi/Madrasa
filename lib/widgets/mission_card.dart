import 'package:flutter/material.dart';

import '../app_state.dart';
import '../theme.dart';
import 'common.dart';

/// La mission du jour : l'enfant la déclare, le parent la valide.
class MissionCard extends StatelessWidget {
  const MissionCard({super.key});

  @override
  Widget build(BuildContext context) {
    final claimed = appState.missionClaimed;
    final validated = appState.missionValidated;
    return SoftCard(
      color: AppColors.sunBg,
      borderColor: AppColors.sunLine,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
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
