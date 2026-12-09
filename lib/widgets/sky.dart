import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';

/// Le moment de la journée, d'après l'heure du téléphone.
enum SkyPhase { aube, jour, soir, nuit }

/// Pour les tests : force l'heure du ciel (null : l'heure du téléphone).
double? debugSkyHour;

SkyPhase skyPhase([DateTime? now]) {
  final t = now ?? DateTime.now();
  final h = debugSkyHour ?? t.hour + t.minute / 60;
  if (h >= 5.5 && h < 8) return SkyPhase.aube;
  if (h >= 8 && h < 17.5) return SkyPhase.jour;
  if (h >= 17.5 && h < 20.5) return SkyPhase.soir;
  return SkyPhase.nuit;
}

double _hourNow() {
  final t = DateTime.now();
  return debugSkyHour ?? t.hour + t.minute / 60;
}

/// La couleur du sol du jardin selon le moment de la journée.
Color skyGround(SkyPhase phase) => switch (phase) {
      SkyPhase.aube => const Color(0xFFF2F4E4),
      SkyPhase.jour => const Color(0xFFEAF5E1),
      SkyPhase.soir => const Color(0xFFF5EBD6),
      SkyPhase.nuit => const Color(0xFF1D3532),
    };

/// Durée d'un tour de l'horloge du décor, en secondes.
const skySeconds = 60.0;

/// Le ciel derrière la carte, à la taille de l'écran.
///
/// Il suit l'heure du téléphone : l'aube rose, le jour bleu avec le soleil qui
/// avance d'est en ouest, le soir orangé, la nuit avec le croissant de lune et
/// les étoiles. Des nuages glissent ; le jour, des oiseaux passent et quelques
/// graines de pissenlit s'envolent ; la nuit, une étoile filante de temps en temps.
/// Après une leçon : un arc-en-ciel le jour, une étoile filante la nuit.
///
/// Peu de choses bougent à la fois, et lentement : l'enfant doit pouvoir lire la carte.
class SkyPainter extends CustomPainter {
  SkyPainter({required this.ambient, required this.scroll, required this.reward})
      : super(repaint: Listenable.merge([ambient, scroll, reward]));

  final Animation<double> ambient;
  final ScrollController scroll;

  /// La récompense après une leçon (0 à 1) : arc-en-ciel ou étoile filante.
  final Animation<double> reward;

  static const _tops = {
    SkyPhase.aube: Color(0xFFFBDCCB),
    SkyPhase.jour: Color(0xFFD7ECFA),
    SkyPhase.soir: Color(0xFFF9C9A3),
    SkyPhase.nuit: Color(0xFF34467A),
  };

  // (hauteur relative, vitesse en px/s, décalage, taille)
  static const _clouds = [
    (0.10, 9.0, 0.0, 1.0),
    (0.46, 6.0, 260.0, 0.8),
    (0.78, 11.0, 520.0, 1.15),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final phase = skyPhase();
    final s = ambient.value * skySeconds;
    final offset = scroll.hasClients ? scroll.offset : 0.0;
    final top = _tops[phase]!;

    // Le sol du jardin, à la couleur du moment.
    canvas.drawRect(Offset.zero & size, Paint()..color = skyGround(phase));

    // Le dégradé du ciel, qui se fond dans le sol de la carte.
    final band = size.height * (phase == SkyPhase.nuit ? 0.42 : 0.55);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, band),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [top, top.withValues(alpha: 0)],
        ).createShader(Rect.fromLTWH(0, 0, size.width, band)),
    );

    if (phase == SkyPhase.nuit) {
      _stars(canvas, size, s);
      _moon(canvas, size);
    } else {
      _sun(canvas, size, s, phase);
    }
    _rainbow(canvas, size, phase);
    _clouds2(canvas, size, s, offset, phase);
    if (phase == SkyPhase.nuit) {
      // Une étoile filante par minute, et une autre après une leçon.
      _shootingStar(canvas, size, (s - 20) / 1.4);
      if (reward.value > 0 && reward.value < 1) _shootingStar(canvas, size, reward.value * 2.2);
    } else {
      _birds(canvas, size, s);
      if (phase != SkyPhase.soir) _seeds(canvas, size, s);
    }
  }

  void _sun(Canvas canvas, Size size, double s, SkyPhase phase) {
    // Le soleil avance d'est (gauche) en ouest (droite) pendant la journée.
    final p = ((_hourNow() - 6) / 14).clamp(0.0, 1.0);
    final c = Offset(size.width * (0.1 + 0.8 * p), 46 + (1 - math.sin(p * math.pi)) * 70);
    final color = switch (phase) {
      SkyPhase.aube => const Color(0xFFF7B267),
      SkyPhase.soir => const Color(0xFFF08A4B),
      _ => const Color(0xFFF9C74F),
    };
    final ray = Paint()
      ..color = color.withValues(alpha: 0.55)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    final turn = s * 0.08;
    for (var i = 0; i < 10; i++) {
      final a = turn + i * math.pi / 5;
      final d = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(c + d * 30, c + d * 40, ray);
    }
    canvas.drawCircle(c, 26, Paint()..color = color.withValues(alpha: 0.25));
    canvas.drawCircle(c, 21, Paint()..color = color);
  }

  void _moon(Canvas canvas, Size size) {
    // Le croissant (hilal).
    final c = Offset(size.width * 0.78, 64);
    final crescent = Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: c, radius: 20)),
      Path()..addOval(Rect.fromCircle(center: c + const Offset(9, -5), radius: 17)),
    );
    canvas.drawCircle(c, 30, Paint()..color = const Color(0x22FFF4C2));
    canvas.drawPath(crescent, Paint()..color = const Color(0xFFFFF1B8));
  }

  void _stars(Canvas canvas, Size size, double s) {
    for (var i = 0; i < 16; i++) {
      final x = ((i * 53 + 17) % 97) / 97 * size.width;
      final y = 18 + ((i * 29 + 7) % 41) / 41 * size.height * 0.28;
      final twinkle = 0.45 + 0.45 * math.sin(s * 1.6 + i * 1.3);
      final r = i % 4 == 0 ? 2.4 : 1.6;
      canvas.drawCircle(Offset(x, y), r, Paint()..color = Colors.white.withValues(alpha: twinkle));
    }
  }

  void _shootingStar(Canvas canvas, Size size, double t) {
    if (t <= 0 || t >= 1) return;
    final start = Offset(size.width * 0.15, 30);
    final end = Offset(size.width * 0.65, size.height * 0.2);
    final head = Offset.lerp(start, end, t)!;
    final tail = Offset.lerp(start, end, math.max(0.0, t - 0.25))!;
    final fade = t < 0.8 ? 1.0 : (1 - t) / 0.2;
    canvas.drawLine(
      tail,
      head,
      Paint()
        ..shader = LinearGradient(colors: [
          Colors.white.withValues(alpha: 0),
          Colors.white.withValues(alpha: 0.9 * fade),
        ]).createShader(Rect.fromPoints(tail, head))
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(head, 2.6, Paint()..color = Colors.white.withValues(alpha: fade));
  }

  void _rainbow(Canvas canvas, Size size, SkyPhase phase) {
    final v = reward.value;
    if (phase == SkyPhase.nuit || v <= 0 || v >= 1) return;
    final alpha = (v < 0.15 ? v / 0.15 : (v > 0.7 ? (1 - v) / 0.3 : 1.0)) * 0.42;
    const colors = [
      Color(0xFFE76F51),
      Color(0xFFF4A261),
      Color(0xFFE9C46A),
      Color(0xFF8AB17D),
      Color(0xFF4FA3C7),
      Color(0xFF8E7DBE),
    ];
    final center = Offset(size.width * 0.5, size.height * 0.36);
    for (var i = 0; i < colors.length; i++) {
      final r = size.width * 0.52 - i * 8;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: r),
        math.pi,
        math.pi,
        false,
        Paint()
          ..color = colors[i].withValues(alpha: alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 8,
      );
    }
  }

  void _clouds2(Canvas canvas, Size size, double s, double offset, SkyPhase phase) {
    final tint = switch (phase) {
      SkyPhase.aube => const Color(0xFFFFF1EA),
      SkyPhase.soir => const Color(0xFFFFE3D1),
      SkyPhase.nuit => const Color(0x40C9D3EE),
      SkyPhase.jour => Colors.white,
    };
    final shade = Paint()..color = const Color(0x0F1D2B24);
    final paint = Paint()..color = phase == SkyPhase.nuit ? tint : tint.withValues(alpha: 0.9);
    for (final (y, speed, phase0, k) in _clouds) {
      final w = 90 * k;
      final span = size.width + 2 * w;
      final x = (s * speed + phase0) % span - w;
      final cy = (y * size.height + offset * 0.3) % (size.height + 80) - 40;
      if (phase != SkyPhase.nuit) _cloud(canvas, Offset(x, cy + 3), k, shade);
      _cloud(canvas, Offset(x, cy), k, paint);
    }
  }

  void _cloud(Canvas canvas, Offset o, double k, Paint paint) {
    canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(o.dx, o.dy, 90 * k, 22 * k), Radius.circular(11 * k)),
        paint);
    canvas.drawCircle(o + Offset(30 * k, 2 * k), 16 * k, paint);
    canvas.drawCircle(o + Offset(56 * k, 0), 21 * k, paint);
  }

  void _birds(Canvas canvas, Size size, double s) {
    // Trois oiseaux en V, puis un oiseau seul dans l'autre sens.
    for (final (start, leftToRight, count) in const [(8.0, true, 3), (38.0, false, 1)]) {
      final p = (s - start) / 8;
      if (p < 0 || p > 1) continue;
      final dir = leftToRight ? 1.0 : -1.0;
      final lead = Offset(
        leftToRight ? -30 + p * (size.width + 60) : size.width + 30 - p * (size.width + 60),
        size.height * 0.2 + math.sin(p * 6) * 10,
      );
      for (var b = 0; b < count; b++) {
        final row = (b + 1) ~/ 2;
        final side = b.isOdd ? -1.0 : 1.0;
        final o = lead + Offset(-dir * row * 18, side * row * 12);
        _bird(canvas, o, math.sin(s * 12 + b) * 5);
      }
    }
  }

  void _bird(Canvas canvas, Offset o, double flap) {
    canvas.drawPath(
      Path()
        ..moveTo(o.dx - 9, o.dy - flap)
        ..quadraticBezierTo(o.dx - 4, o.dy - 5 - flap / 2, o.dx, o.dy)
        ..quadraticBezierTo(o.dx + 4, o.dy - 5 - flap / 2, o.dx + 9, o.dy - flap),
      Paint()
        ..color = AppColors.ink.withValues(alpha: 0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );
  }

  void _seeds(Canvas canvas, Size size, double s) {
    // Des graines de pissenlit qui montent doucement (comme la graine qui deviendra arbre).
    final stem = Paint()
      ..color = const Color(0x99A89F8F)
      ..strokeWidth = 1;
    final fluff = Paint()..color = Colors.white.withValues(alpha: 0.85);
    for (var i = 0; i < 3; i++) {
      final t = ((s / 20 + i / 3) % 1);
      final x = size.width * (0.2 + 0.3 * i) + math.sin(t * 9 + i) * 24;
      final y = size.height * (0.95 - 0.8 * t);
      final o = Offset(x, y);
      canvas.drawLine(o, o + const Offset(0, 7), stem);
      for (var k = 0; k < 6; k++) {
        final a = -math.pi + k * math.pi / 5;
        canvas.drawLine(o, o + Offset(math.cos(a), math.sin(a)) * 5, stem);
        canvas.drawCircle(o + Offset(math.cos(a), math.sin(a)) * 5, 1.4, fluff);
      }
    }
  }

  @override
  bool shouldRepaint(covariant SkyPainter old) => false;
}

/// Un papillon le jour, une luciole la nuit, qui volette près d'une étape finie.
class CritterPainter extends CustomPainter {
  CritterPainter({required this.ambient, required this.color, required this.seed})
      : super(repaint: ambient);

  final Animation<double> ambient;
  final Color color;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final s = ambient.value * skySeconds + seed * 7;
    final c = size.center(Offset.zero) +
        Offset(math.sin(s * 0.7) * size.width * 0.3, math.sin(s * 1.4) * size.height * 0.18);
    if (skyPhase() == SkyPhase.nuit) {
      final glow = 0.5 + 0.5 * math.sin(s * 3);
      canvas.drawCircle(c, 7, Paint()..color = const Color(0xFFFFF3A0).withValues(alpha: 0.25 * glow));
      canvas.drawCircle(c, 2.5, Paint()..color = const Color(0xFFFFF3A0).withValues(alpha: 0.5 + 0.5 * glow));
      return;
    }
    final open = 0.35 + 0.65 * math.sin(s * 9).abs();
    final wing = Paint()..color = color.withValues(alpha: 0.85);
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(math.cos(s * 0.7) * 0.35);
    for (final side in const [-1.0, 1.0]) {
      canvas.drawOval(
          Rect.fromCenter(center: Offset(side * 5 * open, -3), width: 10 * open, height: 11), wing);
      canvas.drawOval(
          Rect.fromCenter(center: Offset(side * 4 * open, 4), width: 7 * open, height: 7), wing);
    }
    canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(-1.2, -6, 2.4, 12), const Radius.circular(1.2)),
        Paint()..color = AppColors.ink.withValues(alpha: 0.7));
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CritterPainter old) => old.color != color || old.seed != seed;
}
