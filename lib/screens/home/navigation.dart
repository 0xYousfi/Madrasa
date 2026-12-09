part of '../home_screen.dart';

// La barre du bas : une pilule blanche qui flotte sur le jardin, quatre grosses icônes.
// Le soir, « l'histoire du soir » s'éclaire.

class _BottomNav extends StatelessWidget {
  const _BottomNav();

  @override
  Widget build(BuildContext context) {
    final soir = skyPhase() == SkyPhase.soir || skyPhase() == SkyPhase.nuit;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Center(
          child: Container(
            height: 64,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(32),
              boxShadow: const [BoxShadow(color: Color(0x401F4D3A), blurRadius: 20, offset: Offset(0, 6))],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _NavItem(icon: Icons.route_rounded, label: 'Mon chemin', active: true, onTap: () {}),
                _NavItem(
                  icon: Icons.park_rounded,
                  label: 'Mon arbre',
                  onTap: () => Navigator.of(context).pushNamed('/arbre'),
                ),
                _NavItem(
                  icon: Icons.local_library_rounded,
                  label: 'Bibliothèque',
                  onTap: () => Navigator.of(context).pushNamed('/bibliotheque'),
                ),
                _NavItem(
                  icon: Icons.nightlight_round,
                  label: 'Histoire du soir',
                  eclaire: soir,
                  onTap: () => Navigator.of(context).pushNamed('/soir'),
                ),
              ],
            ),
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
    this.eclaire = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;

  /// Le soir : l'histoire du soir se colore, pour attirer doucement l'œil.
  final bool eclaire;

  @override
  Widget build(BuildContext context) {
    final fond = active ? AppColors.goodBg : (eclaire ? AppColors.sunBg : Colors.transparent);
    final color = active ? AppColors.green : (eclaire ? AppColors.sunInk : AppColors.muted);
    return Semantics(
      button: true,
      selected: active,
      label: label,
      child: Tooltip(
        message: label,
        excludeFromSemantics: true,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: Container(
            width: 66,
            height: 48,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(color: fond, borderRadius: BorderRadius.circular(24)),
            child: Icon(icon, color: color, size: 26),
          ),
        ),
      ),
    );
  }
}
