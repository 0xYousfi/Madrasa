part of '../home_screen.dart';

// La barre de navigation du bas.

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
              _NavItem(icon: Icons.route_rounded, label: 'Mon chemin', active: true, onTap: () {}),
              _NavItem(
                icon: Icons.park_outlined,
                label: 'Mon arbre',
                onTap: () => Navigator.of(context).pushNamed('/arbre'),
              ),
              _NavItem(
                icon: Icons.local_library_outlined,
                label: 'Bibliothèque',
                onTap: () => Navigator.of(context).pushNamed('/bibliotheque'),
              ),
              _NavItem(
                icon: Icons.nightlight_round,
                label: 'Histoire du soir',
                onTap: () => _openBedtimeStory(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// L'histoire du soir : une histoire déjà apprise, au calme, sans question.
  void _openBedtimeStory(BuildContext context) {
    Navigator.of(context).pushNamed('/soir');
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
