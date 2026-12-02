import 'package:flutter/material.dart';

/// Fond de chaque dessin d'avatar.
const avatarBackgrounds = {
  'chouette': Color(0xFFE1EEFF),
  'abeille': Color(0xFFFFF4D1),
  'chameau': Color(0xFFFFEBD9),
  'tortue': Color(0xFFE3F4DF),
  'poisson': Color(0xFFDDF3F1),
  'palmier': Color(0xFFFFE3E3),
};

const avatarNames = {
  'chouette': 'Chouette',
  'abeille': 'Abeille',
  'chameau': 'Chameau',
  'tortue': 'Tortue',
  'poisson': 'Poisson',
  'palmier': 'Palmier',
};

/// L'avatar d'un enfant : un dessin simple dans un rond de couleur (jamais une photo).
class Avatar extends StatelessWidget {
  const Avatar({super.key, required this.id, this.size = 96});

  final String id;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _AvatarPainter(id)),
      ),
    );
  }
}

class _AvatarPainter extends CustomPainter {
  _AvatarPainter(this.id);

  final String id;

  Paint _p(int c) => Paint()..color = Color(c);

  @override
  void paint(Canvas canvas, Size size) {
    // Dessiné sur une grille de 96 x 96, mise à l'échelle.
    canvas.scale(size.width / 96, size.height / 96);
    canvas.drawCircle(const Offset(48, 48), 46, Paint()..color = avatarBackgrounds[id] ?? const Color(0xFFE3F4E8));
    switch (id) {
      case 'chouette':
        canvas.drawOval(const Rect.fromLTWH(22, 28, 52, 56), _p(0xFF8C6A44));
        canvas.drawCircle(const Offset(38, 46), 10, _p(0xFFFFFFFF));
        canvas.drawCircle(const Offset(58, 46), 10, _p(0xFFFFFFFF));
        canvas.drawCircle(const Offset(38, 46), 4, _p(0xFF1D2B24));
        canvas.drawCircle(const Offset(58, 46), 4, _p(0xFF1D2B24));
        canvas.drawPath(
            Path()
              ..moveTo(44, 56)
              ..lineTo(52, 56)
              ..lineTo(48, 62)
              ..close(),
            _p(0xFFF5A524));
      case 'abeille':
        canvas.drawOval(const Rect.fromLTWH(22, 25, 24, 18), _p(0xFFFFFFFF));
        canvas.drawOval(const Rect.fromLTWH(50, 25, 24, 18), _p(0xFFFFFFFF));
        canvas.drawOval(const Rect.fromLTWH(24, 36, 48, 40), _p(0xFFF5C451));
        canvas.drawRect(const Rect.fromLTWH(38, 38, 6, 36), _p(0xFF3A2200));
        canvas.drawRect(const Rect.fromLTWH(52, 38, 6, 36), _p(0xFF3A2200));
      case 'chameau':
        final body = _p(0xFFC99A6B);
        canvas.drawPath(
            Path()
              ..moveTo(16, 62)
              ..cubicTo(18, 44, 28, 40, 34, 50)
              ..cubicTo(38, 32, 52, 32, 56, 50)
              ..cubicTo(60, 42, 66, 40, 70, 42)
              ..lineTo(76, 30)
              ..lineTo(80, 34)
              ..lineTo(74, 46)
              ..cubicTo(74, 56, 70, 62, 66, 62)
              ..close(),
            body);
        canvas.drawRect(const Rect.fromLTWH(26, 62, 6, 16), body);
        canvas.drawRect(const Rect.fromLTWH(58, 62, 6, 16), body);
      case 'tortue':
        canvas.drawOval(const Rect.fromLTWH(18, 38, 50, 32), _p(0xFF2E6B2A));
        canvas.drawCircle(const Offset(74, 52), 9, _p(0xFF7DB66A));
        canvas.drawRect(const Rect.fromLTWH(24, 66, 8, 10), _p(0xFF7DB66A));
        canvas.drawRect(const Rect.fromLTWH(52, 66, 8, 10), _p(0xFF7DB66A));
        canvas.drawCircle(const Offset(77, 50), 2, _p(0xFF1D2B24));
      case 'poisson':
        canvas.drawOval(const Rect.fromLTWH(18, 34, 50, 28), _p(0xFF4C9BD0));
        canvas.drawPath(
            Path()
              ..moveTo(64, 48)
              ..lineTo(82, 34)
              ..lineTo(82, 62)
              ..close(),
            _p(0xFF4C9BD0));
        canvas.drawCircle(const Offset(30, 46), 4, _p(0xFF1D2B24));
      default: // palmier
        canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(45, 40, 7, 42), const Radius.circular(3)),
            _p(0xFF9B7650));
        final leaf = Paint()
          ..color = const Color(0xFF5E9B57)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 8
          ..strokeCap = StrokeCap.round;
        canvas.drawPath(
            Path()
              ..moveTo(48, 40)
              ..quadraticBezierTo(30, 26, 18, 40)
              ..moveTo(48, 40)
              ..quadraticBezierTo(66, 26, 78, 40)
              ..moveTo(48, 40)
              ..quadraticBezierTo(44, 22, 54, 14),
            leaf);
    }
  }

  @override
  bool shouldRepaint(covariant _AvatarPainter oldDelegate) => oldDelegate.id != id;
}
