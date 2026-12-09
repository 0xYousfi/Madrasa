part of 'game_common.dart';

// Les petits morceaux de la fin d'une partie.

/// Le petit bouton blanc à bord de couleur, sous le bouton principal.
class _Secondaire extends StatelessWidget {
  const _Secondaire({required this.label, required this.color, required this.onTap});

  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 26),
          backgroundColor: Colors.white,
          foregroundColor: color,
          side: BorderSide(color: Color.lerp(color, Colors.white, 0.5)!, width: 2),
          shape: const StadiumBorder(),
          textStyle: bodyStyle(16, weight: FontWeight.w800),
        ),
        child: Text(label),
      );
}

class _FactRow extends StatelessWidget {
  const _FactRow({required this.fact});

  final GameFact fact;

  @override
  Widget build(BuildContext context) {
    final good = fact.good;
    final color = good == null ? AppColors.muted : (good ? AppColors.green : const Color(0xFFD9822B));
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Icon(
            good == null ? Icons.info_outline_rounded : (good ? Icons.check_circle_rounded : Icons.radio_button_unchecked),
            color: color,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(fact.label, style: bodyStyle(14, weight: FontWeight.w700))),
          Text(fact.value, style: bodyStyle(14, weight: FontWeight.w800, color: color)),
        ],
      ),
    );
  }
}
