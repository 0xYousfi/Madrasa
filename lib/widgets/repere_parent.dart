import 'package:flutter/material.dart';

import '../models/missions.dart';
import '../theme.dart';

/// Le repère du parent sur le cadenas de la carte et sur le bouton « Parents » de
/// « Qui joue ? » : une petite pastille couleur miel avec le nombre de missions qui attendent.
/// Discrète, pour l'adulte : ce n'est jamais un reproche à l'enfant (pas de rouge).
class RepereParent extends StatelessWidget {
  const RepereParent({super.key, required this.n, required this.child});

  final int n;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Badge(
      label: ExcludeSemantics(child: Text(n > 99 ? '99+' : '$n')),
      backgroundColor: AppColors.sunInk,
      textColor: Colors.white,
      child: child,
    );
  }
}

/// Le bandeau en haut de l'espace parents : « 6 missions attendent votre validation ».
/// Plus marqué quand il est temps de relancer (voir [RelanceParent.aRelancer]).
class BandeauRelance extends StatelessWidget {
  const BandeauRelance({super.key, required this.relance, this.detail, this.now});

  final RelanceParent relance;

  /// Le détail par enfant quand il y en a plusieurs (« Adam : 4 · Lina : 2 »).
  final String? detail;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    if (relance.enAttente == 0) return const SizedBox.shrink();
    final fort = relance.aRelancer(now ?? DateTime.now());
    final jours = relance.joursAttente(now ?? DateTime.now());
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: fort ? AppColors.sunBg : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: fort ? AppColors.sun : AppColors.sunLine, width: fort ? 2 : 1),
      ),
      child: Row(
        children: [
          const Icon(Icons.local_florist_rounded, color: AppColors.sunInk),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(relance.phrase, style: bodyStyle(15, weight: FontWeight.w800, color: AppColors.sunInk)),
                if (detail != null) Text(detail!, style: bodyStyle(13, weight: FontWeight.w600)),
                if (fort && jours > RelanceParent.joursMax)
                  Text('La plus ancienne attend depuis $jours jours.',
                      style: bodyStyle(13, weight: FontWeight.w500, color: AppColors.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
