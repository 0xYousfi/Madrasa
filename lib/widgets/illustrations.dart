import 'package:flutter/material.dart';

import '../theme.dart';

/// Illustration d'une leçon, choisie par son nom (champ `situation.illustration`).
/// Règle : jamais de visage des prophètes ni des personnes pieuses.
class LessonIllustration extends StatelessWidget {
  const LessonIllustration({super.key, required this.name, required this.alt});

  final String name;
  final String alt;

  @override
  Widget build(BuildContext context) {
    final Widget art;
    if (name == 'lettre_ba') {
      art = const _LetterArt(letter: 'ب', color: Color(0xFF9A4A0B), bg: Color(0xFFFFEBD9));
    } else {
      final painter = _painters[name];
      art = painter != null ? CustomPaint(painter: painter) : const _Placeholder();
    }
    return Semantics(
      label: alt,
      image: true,
      child: AspectRatio(aspectRatio: 350 / 150, child: ExcludeSemantics(child: art)),
    );
  }
}

final Map<String, CustomPainter> _painters = {
  'vase_casse': _BrokenVasePainter(),
  'tissu_pierre': _ClothStonePainter(),
  'la_mecque_nuit': _MeccaNightPainter(),
};

/// La Mecque la nuit : collines, maisons, palmier, lune. Aucun personnage.
class _MeccaNightPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 350, size.height / 150);
    Paint p(int c) => Paint()..color = Color(c);

    // Ciel, étoiles, lune
    canvas.drawRect(const Rect.fromLTWH(0, 0, 350, 150), p(0xFF1F3557));
    for (final o in const [Offset(30, 20), Offset(80, 40), Offset(150, 16), Offset(210, 34), Offset(250, 14), Offset(320, 44)]) {
      canvas.drawCircle(o, 1.8, p(0xFFFFF3C4));
    }
    canvas.drawCircle(const Offset(290, 30), 16, p(0xFFFFE9A8));
    canvas.drawCircle(const Offset(297, 25), 14, p(0xFF1F3557));

    // Collines
    final hills = Path()
      ..moveTo(0, 100)
      ..quadraticBezierTo(60, 60, 130, 92)
      ..quadraticBezierTo(200, 58, 270, 90)
      ..quadraticBezierTo(320, 70, 350, 86)
      ..lineTo(350, 150)
      ..lineTo(0, 150)
      ..close();
    canvas.drawPath(hills, p(0xFF6B4E3D));
    canvas.drawRect(const Rect.fromLTWH(0, 118, 350, 32), p(0xFFC9A77C));

    // Maisons
    final wall = p(0xFFE8D3B0);
    final window = p(0xFFF5A524);
    for (final r in const [Rect.fromLTWH(70, 96, 40, 26), Rect.fromLTWH(118, 88, 34, 34), Rect.fromLTWH(190, 98, 44, 24)]) {
      canvas.drawRect(r, wall);
      canvas.drawRect(Rect.fromLTWH(r.left + r.width / 2 - 4, r.top + 8, 8, 8), window);
    }

    // Palmier
    final trunk = Paint()
      ..color = const Color(0xFF8A5A3B)
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(270, 122), const Offset(262, 78), trunk);
    final leaf = Paint()
      ..color = const Color(0xFF4F8F5B)
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    for (final e in const [Offset(240, 80), Offset(284, 82), Offset(250, 66), Offset(278, 66)]) {
      canvas.drawLine(const Offset(262, 76), e, leaf);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Une lettre arabe en très grand, pour l'univers « Mon Arabe ».
class _LetterArt extends StatelessWidget {
  const _LetterArt({required this.letter, required this.color, required this.bg});

  final String letter;
  final Color color;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: bg,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(12),
      child: FittedBox(
        child: Text(letter, style: titleStyle(110, color: color).copyWith(height: 1.0)),
      ),
    );
  }
}

/// La Pierre noire posée sur un tissu tenu par quatre cordes, devant la Kaaba.
/// Aucun personnage n'est dessiné.
class _ClothStonePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 350, size.height / 150);
    Paint p(int c) => Paint()..color = Color(c);

    // Ciel et sol
    canvas.drawRect(const Rect.fromLTWH(0, 0, 350, 150), p(0xFFFFF3DC));
    canvas.drawRect(const Rect.fromLTWH(0, 108, 350, 42), p(0xFFE9D3AE));

    // Kaaba en construction (murs, bande dorée, échafaudage)
    canvas.drawRect(const Rect.fromLTWH(118, 18, 114, 92), p(0xFF2B2B2B));
    canvas.drawRect(const Rect.fromLTWH(118, 36, 114, 8), p(0xFFC9A227));
    final beam = Paint()
      ..color = const Color(0xFFA0673E)
      ..strokeWidth = 4;
    canvas.drawLine(const Offset(110, 110), const Offset(110, 12), beam);
    canvas.drawLine(const Offset(240, 110), const Offset(240, 12), beam);
    canvas.drawLine(const Offset(104, 22), const Offset(246, 22), beam);

    // Cordes vers les quatre bords (tenues hors de l'image)
    final rope = Paint()
      ..color = const Color(0xFF8A5A3B)
      ..strokeWidth = 2.5;
    canvas.drawLine(const Offset(130, 112), const Offset(20, 92), rope);
    canvas.drawLine(const Offset(130, 136), const Offset(20, 150), rope);
    canvas.drawLine(const Offset(220, 112), const Offset(330, 92), rope);
    canvas.drawLine(const Offset(220, 136), const Offset(330, 150), rope);

    // Le tissu et la pierre
    canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(130, 110, 90, 28), const Radius.circular(6)),
        p(0xFFF7F2E8));
    canvas.drawOval(const Rect.fromLTWH(158, 104, 34, 22), p(0xFF1A1A1A));
    canvas.drawOval(const Rect.fromLTWH(166, 108, 10, 5), p(0xFF4A4A4A));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Placeholder extends StatelessWidget {
  const _Placeholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF1F4F2),
      alignment: Alignment.center,
      child: const Icon(Icons.image_outlined, size: 40, color: AppColors.line),
    );
  }
}

class _BrokenVasePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Grille de dessin 350 x 150.
    canvas.scale(size.width / 350, size.height / 150);
    Paint p(int c) => Paint()..color = Color(c);

    canvas.drawRect(const Rect.fromLTWH(0, 0, 350, 150), p(0xFFFFF6E8));
    canvas.drawRect(const Rect.fromLTWH(0, 112, 350, 38), p(0xFFEBD9BF));

    // Fenêtre
    final frame = Paint()
      ..color = const Color(0xFFB48A5A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    final window =
        RRect.fromRectAndRadius(const Rect.fromLTWH(28, 22, 70, 52), const Radius.circular(6));
    canvas.drawRRect(window, p(0xFFCFE6F5));
    canvas.drawRRect(window, frame);
    canvas.drawLine(const Offset(63, 22), const Offset(63, 74), frame..strokeWidth = 3);

    // Table et plante
    final wood = p(0xFFA0673E);
    canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(170, 76, 120, 10), const Radius.circular(4)),
        wood);
    canvas.drawRect(const Rect.fromLTWH(180, 86, 8, 30), wood);
    canvas.drawRect(const Rect.fromLTWH(272, 86, 8, 30), wood);
    canvas.drawRect(const Rect.fromLTWH(214, 58, 4, 18), p(0xFF5DB383));
    canvas.drawOval(const Rect.fromLTWH(208, 48, 16, 12), p(0xFF7CC59A));

    // Morceaux du vase
    Path tri(double x1, double y1, double x2, double y2, double x3, double y3) => Path()
      ..moveTo(x1, y1)
      ..lineTo(x2, y2)
      ..lineTo(x3, y3)
      ..close();
    canvas.drawPath(tri(118, 134, 132, 116, 142, 132), p(0xFF5B8FD1));
    canvas.drawPath(tri(140, 136, 158, 122, 164, 136), p(0xFF4677B8));
    canvas.drawPath(tri(100, 140, 110, 130, 122, 140), p(0xFF6FA3E0));
    canvas.drawCircle(const Offset(128, 104), 4, p(0xFFE86A6A));
    canvas.drawCircle(const Offset(146, 110), 3, p(0xFFF5A524));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
