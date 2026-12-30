part of '../ark_game_screen.dart';

// Le décor (le tapis de la chambre, l'arche en bois), l'introduction et la barre du haut.

/// Avant la partie : la consigne, deux animaux pareils, et le verset (Hamidullah, 11:40, début).
class _ArkIntro extends StatelessWidget {
  const _ArkIntro({required this.onStart, required this.color, required this.level});

  final VoidCallback onStart;
  final Color color;
  final int level;

  @override
  Widget build(BuildContext context) {
    final cfg = arkLevels[level]!;
    Widget animal(Species s) => SizedBox(width: 84, height: 84, child: CustomPaint(painter: _AnimalPainter(s)));
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Deux par deux !', textAlign: TextAlign.center, style: titleStyle(28, color: color)),
            const SizedBox(height: 6),
            Text('Avec ton arche en bois, fais monter les animaux deux par deux : un couple de chaque espèce.',
                textAlign: TextAlign.center, style: bodyStyle(16, height: 1.4)),
            const SizedBox(height: 14),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [animal(Species.mouton), animal(Species.mouton)]),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: color.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(14)),
              child: Column(children: [
                Text('Allah a dit à Nouh :', style: bodyStyle(14, weight: FontWeight.w800, color: color)),
                const SizedBox(height: 4),
                Text('« Charge [dans l’arche] un couple de chaque espèce… »',
                    textAlign: TextAlign.center, style: bodyStyle(16, weight: FontWeight.w800, height: 1.35)),
                Text('(Coran, 11:40)', style: bodyStyle(13, weight: FontWeight.w700, color: AppColors.muted)),
              ]),
            ),
            const SizedBox(height: 12),
            Text(
              cfg.balance
                  ? 'Glisse chaque animal sur l\'arche. Attention : l\'arche doit rester droite ! Mets les couples lourds d\'un côté puis de l\'autre.'
                  : 'Touche un animal, ou glisse-le sur l\'arche. Puis trouve son pareil !',
              textAlign: TextAlign.center,
              style: bodyStyle(15, weight: FontWeight.w700, color: AppColors.muted, height: 1.4),
            ),
            const SizedBox(height: 20),
            SizedBox(width: double.infinity, child: PillButton(label: 'C\'est parti !', onPressed: onStart, background: color)),
          ],
        ),
      ),
    );
  }
}

/// En haut : les couples montés (en chiffres arabes aussi), et la petite phrase d'aide.
class _ArkHud extends StatelessWidget {
  const _ArkHud({required this.pairs, required this.total, required this.hint, required this.color});

  final int pairs;
  final int total;
  final String? hint;
  final Color color;

  static const _ar = '٠١٢٣٤٥٦٧٨٩';
  static String ar(int n) => n.toString().split('').map((c) => _ar[int.parse(c)]).join();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(spacing: 10, crossAxisAlignment: WrapCrossAlignment.center, children: [
            Text('Couples dans l\'arche : $pairs / $total', style: bodyStyle(15, weight: FontWeight.w800, color: color)),
            Text('${ar(pairs)} / ${ar(total)}', style: titleStyle(18, color: color)),
          ]),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : pairs / total,
              minHeight: 8,
              color: color,
              backgroundColor: color.withValues(alpha: 0.12),
            ),
          ),
          if (hint != null) ...[
            const SizedBox(height: 6),
            Text(hint!, style: bodyStyle(15, weight: FontWeight.w700, color: AppColors.muted)),
          ],
        ],
      ),
    );
  }
}

class _AnimalPainter extends CustomPainter {
  const _AnimalPainter(this.species, {this.glow = false});

  final Species species;

  /// L'animal qui attend son pareil, à la porte de l'arche : un halo doré.
  final bool glow;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    if (glow) {
      canvas.drawCircle(c, size.width * 0.52, Paint()..color = const Color(0x55F5A524));
    }
    paintAnimal(canvas, c, size.width, species);
  }

  @override
  bool shouldRepaint(covariant _AnimalPainter old) => old.species != species || old.glow != glow;
}

/// Le tapis de la chambre et l'arche en bois (qui penche aux niveaux de l'équilibre),
/// avec les animaux déjà montés sur le pont.
class _ArkPainter extends CustomPainter {
  _ArkPainter({required this.ark, required this.tilt, required this.balance, required this.boarded});

  final Rect ark;
  final double tilt;
  final bool balance;
  final List<({Species species, Offset pos, double size})> boarded;

  @override
  void paint(Canvas canvas, Size size) {
    // Le tapis : un grand rectangle doux, une bordure à motifs simples.
    final tapis = Rect.fromLTWH(8, 4, size.width - 16, size.height - 8);
    canvas.drawRRect(RRect.fromRectAndRadius(tapis, const Radius.circular(22)), Paint()..color = const Color(0xFFF3E3C7));
    canvas.drawRRect(RRect.fromRectAndRadius(tapis.deflate(10), const Radius.circular(16)),
        Paint()
          ..color = const Color(0xFFD9A46B)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4);
    final losange = Paint()..color = const Color(0x33B9694A);
    for (var x = tapis.left + 30.0; x < tapis.right - 20; x += 36) {
      for (final y in [tapis.top + 22, tapis.bottom - 22]) {
        canvas.drawPath(
            Path()
              ..moveTo(x, y - 6)
              ..lineTo(x + 6, y)
              ..lineTo(x, y + 6)
              ..lineTo(x - 6, y)
              ..close(),
            losange);
      }
    }

    // L'arche : la coque, le pont, la cabine, tournés ensemble autour du bas de la coque.
    canvas.save();
    final pivot = Offset(ark.center.dx, ark.bottom);
    canvas.translate(pivot.dx, pivot.dy);
    canvas.rotate(tilt);
    canvas.translate(-pivot.dx, -pivot.dy);
    canvas.drawOval(Rect.fromCenter(center: Offset(ark.center.dx, ark.bottom + 6), width: ark.width * 0.9, height: 14),
        Paint()..color = const Color(0x33000000));
    final coque = Path()
      ..moveTo(ark.left, ark.top + ark.height * 0.42)
      ..lineTo(ark.right, ark.top + ark.height * 0.42)
      ..quadraticBezierTo(ark.right - ark.width * 0.04, ark.bottom, ark.right - ark.width * 0.16, ark.bottom)
      ..lineTo(ark.left + ark.width * 0.16, ark.bottom)
      ..quadraticBezierTo(ark.left + ark.width * 0.04, ark.bottom, ark.left, ark.top + ark.height * 0.42)
      ..close();
    canvas.drawPath(coque, Paint()..color = const Color(0xFFA9683A));
    final planche = Paint()
      ..color = const Color(0xFF8A522B)
      ..strokeWidth = 2.5;
    for (var k = 1; k < 4; k++) {
      final y = ark.top + ark.height * (0.42 + k * 0.14);
      canvas.drawLine(Offset(ark.left + ark.width * 0.04 * k, y), Offset(ark.right - ark.width * 0.04 * k, y), planche);
    }
    // La cabine au milieu, avec son toit et une porte ouverte.
    final cab = Rect.fromCenter(
        center: Offset(ark.center.dx, ark.top + ark.height * 0.22), width: ark.width * 0.22, height: ark.height * 0.42);
    canvas.drawRect(cab, Paint()..color = const Color(0xFFC98A52));
    canvas.drawPath(
        Path()
          ..moveTo(cab.left - 8, cab.top)
          ..lineTo(cab.center.dx, cab.top - ark.height * 0.2)
          ..lineTo(cab.right + 8, cab.top)
          ..close(),
        Paint()..color = const Color(0xFF7E4A24));
    canvas.drawRRect(
        RRect.fromRectAndCorners(Rect.fromCenter(center: Offset(cab.center.dx, cab.bottom - cab.height * 0.3),
            width: cab.width * 0.4, height: cab.height * 0.6), topLeft: const Radius.circular(12), topRight: const Radius.circular(12)),
        Paint()..color = const Color(0xFF4E2E16));
    if (balance) {
      // Le niveau à bulle sur le toit : la bulle glisse quand l'arche penche.
      final bulle = Offset(cab.center.dx + (tilt * 300).clamp(-cab.width * 0.4, cab.width * 0.4), cab.top - ark.height * 0.27);
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cab.center.dx, bulle.dy), width: cab.width, height: 12),
          const Radius.circular(6)), Paint()..color = const Color(0xFFDDF1E4));
      canvas.drawCircle(bulle, 5, Paint()..color = tilt.abs() < 0.05 ? AppColors.green : const Color(0xFFD9822B));
    }
    for (final b in boarded) {
      paintAnimal(canvas, b.pos, b.size, b.species);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ArkPainter old) => true;
}
