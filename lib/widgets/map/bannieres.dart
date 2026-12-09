part of '../journey_map.dart';

// La fête quand un univers est terminé.

/// Le bravo d'un univers terminé.
class _PartyBanner extends StatelessWidget {
  const _PartyBanner({required this.animation, required this.universe});

  final Animation<double> animation;
  final String universe;

  @override
  Widget build(BuildContext context) {
    final u = universeById(universe);
    return Align(
      alignment: const Alignment(0, -0.75),
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, child) {
          final v = animation.value;
          final opacity = v < 0.15 ? v / 0.15 : (v > 0.8 ? (1 - v) / 0.2 : 1.0);
          return Opacity(opacity: opacity.clamp(0.0, 1.0), child: child);
        },
        child: Semantics(
          liveRegion: true,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 24),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: u.fg, width: 2),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(u.icon, color: u.fg, size: 26),
                const SizedBox(width: 10),
                Flexible(
                  child: Text('Bravo ! Tu as fini ${u.label}',
                      textAlign: TextAlign.center, style: titleStyle(17, color: u.fg)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
