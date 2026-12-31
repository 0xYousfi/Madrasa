part of 'jeu_arche.dart';

// La scène : le décor de l'arche (le même que l'image figée de la vidéo : decor-arche-23), la pluie douce, les
// places dans le pré, le chemin jusqu'à la porte, les animaux (du plus loin au plus près) et leurs réactions.

class _Scene {
  /// Téléphone : à la fin du passage, le cadre est un carré centré sur l'arche.
  static bool etroit = true;

  /// Largeur / hauteur du cadre en ce moment (il s'anime de 16:9 au carré, puis revient).
  static double aspect = 16 / 9;

  /// La partie du décor (image 1024 × 576) montrée pour un cadre de rapport [a] : comme une caméra qui
  /// s'approche de l'arche (en 16:9 tout le décor ; en carré, x de 0,28 à 0,84).
  static (double, double) cadrePour(double a) {
    final wf = math.min(1.0, a * 576 / 1024);
    final x0 = (1 - wf) * 0.64;
    return (x0, x0 + wf);
  }

  static (double, double) get cadre => cadrePour(aspect);
  static (double, double) get cadreFinal => cadrePour(etroit ? 1.0 : 16 / 9);

  // Les repères du décor (fractions de l'image), relevés sur decor-arche-23.jpg.
  static const porte = Offset(0.585, 0.695);
  static const piedRampe = Offset(0.43, 0.82);
  static const attente1 = Offset(0.385, 0.845);
  static const attente2 = Offset(0.47, 0.86);

  /// Vitesse de marche (fraction de la largeur du décor par seconde).
  static const vitesse = 0.07;

  /// Les places de départ dans le pré : deux rangées sur la largeur du cadre final.
  static List<Offset> places(int n) {
    final (x0, x1) = cadreFinal;
    final parRang = (n / 2).ceil();
    final pas = (x1 - x0 - 0.12) / parRang;
    return [
      for (var i = 0; i < n; i++)
        Offset(x0 + 0.06 + pas * ((i ~/ 2) + (i.isOdd ? 0.75 : 0.25)), i.isOdd ? 0.975 : 0.905),
    ];
  }

  /// Du décor à l'écran, et de l'écran au décor.
  static Offset ecran(Offset f, Size s) {
    final (x0, x1) = cadre;
    return Offset((f.dx - x0) / (x1 - x0) * s.width, f.dy * s.height);
  }

  static Offset decor(Offset p, Size s) {
    final (x0, x1) = cadre;
    return Offset(x0 + p.dx / s.width * (x1 - x0), p.dy / s.height);
  }

  /// Plus l'animal est loin (haut dans le pré), plus il est petit.
  static double perspective(Offset f) => (0.7 + (f.dy - 0.69) / 0.3 * 0.42).clamp(0.55, 1.15);

  /// Le rectangle de l'animal à l'écran (les pattes en bas, au milieu).
  static Rect rect(_Bete b, Size s, double hauteur) {
    final h = hauteur * b.species.taille * perspective(b.pos) * (b.petit ? 0.9 : 1);
    final w = h * 1.25;
    final p = ecran(b.pos, s);
    return Rect.fromLTWH(p.dx - w / 2, p.dy - h, w, h);
  }
}

/// Un grain qui vole : étincelle, sable, herbe ou grain doré.
class _Grain {
  _Grain(this.pos, this.vit, this.couleur);

  Offset pos, vit;
  final Color couleur;
  double vie = 1;

  bool avance(double dt) {
    pos += vit * dt;
    vit = vit.translate(0, 0.12 * dt); // il retombe doucement
    vie -= dt * 0.9;
    return vie > 0;
  }
}

class _ScenePainter extends CustomPainter {
  _ScenePainter({
    required this.betes,
    required this.grains,
    required this.t,
    required this.planches,
    required this.hauteur,
    required this.porte,
    required this.attend,
    this.fond = true,
  });

  final List<_Bete> betes;
  final List<_Grain> grains;
  final double t;
  final _Planches? planches;
  final double hauteur;
  final double porte;
  final _Bete? attend;

  /// Faux : la vidéo en boucle montre déjà le décor et la pluie, on ne dessine que le jeu par-dessus.
  final bool fond;

  @override
  void paint(Canvas canvas, Size size) {
    final decor = planches?.decor;
    final (x0, x1) = _Scene.cadre;
    if (!fond) {
      // rien : l'image de la vidéo est dessous
    } else if (decor != null) {
      final src = Rect.fromLTWH(decor.width * x0, 0, decor.width * (x1 - x0), decor.height.toDouble());
      canvas.drawImageRect(decor, src, Offset.zero & size, Paint()..filterQuality = FilterQuality.medium);
    } else {
      _decorDessine(canvas, size);
    }
    if (fond) _flaques(canvas, size);
    if (porte > 0) {
      final p = _Scene.ecran(_Scene.porte, size);
      canvas.drawCircle(p.translate(0, -size.height * 0.04), size.height * 0.07,
          Paint()
            ..color = Color.fromRGBO(255, 214, 120, 0.55 * porte)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14));
    }
    final ordre = [...betes.where((b) => b.etat != _Etat.parti)]..sort((a, b) => a.pos.dy.compareTo(b.pos.dy));
    for (final b in ordre) {
      _animal(canvas, size, b);
    }
    final a = attend;
    if (a != null) _bulle(canvas, size, a);
    for (final g in grains) {
      canvas.drawCircle(_Scene.ecran(g.pos, size), 2.6, Paint()..color = g.couleur.withValues(alpha: g.vie.clamp(0, 1)));
    }
    if (fond) _pluie(canvas, size);
  }

  void _animal(Canvas canvas, Size size, _Bete b) {
    var r = _Scene.rect(b, size, hauteur);
    canvas.drawOval(Rect.fromCenter(center: r.bottomCenter, width: r.width * 0.6, height: r.height * 0.08),
        Paint()..color = Color.fromRGBO(40, 30, 10, 0.25 * b.fondu));
    if (b.etat == _Etat.non) r = r.shift(Offset(math.sin((t - b.debut) * 40) * 6, 0));
    if (b.aide) {
      // Son pareil attend : il sautille et brille doucement.
      r = r.shift(Offset(0, -(math.sin(t * 7).abs()) * r.height * 0.12));
      canvas.drawCircle(r.center, r.height * 0.6,
          Paint()
            ..color = const Color(0x40F2C14E)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12));
    }
    final mvt = switch (b.etat) {
      _Etat.entre || _Etat.va || _Etat.monte => 'marche',
      _Etat.joie => 'joie',
      _ => 'attend',
    };
    // Dans le pré, ils regardent vers l'arche ; en marche, dans le sens de la marche.
    final gauche = b.etat == _Etat.pre || b.etat == _Etat.non ? b.pos.dx > _Scene.piedRampe.dx : b.versGauche;
    final ok = planches?.dessiner(canvas, b.species.name, mvt, t - b.debut, r, gauche: gauche, opacite: b.fondu) ?? false;
    if (!ok) {
      canvas.save();
      if (gauche) {
        canvas.translate(r.center.dx * 2, 0);
        canvas.scale(-1, 1);
      }
      final saut = b.etat == _Etat.joie ? -(math.sin((t - b.debut) * 9).abs()) * r.height * 0.15 : 0.0;
      paintAnimal(canvas, r.center.translate(0, saut), r.height, b.species);
      canvas.restore();
    }
  }

  /// Au-dessus de l'animal qui attend : une bulle avec sa petite silhouette et un « ? » (aide sans texte).
  void _bulle(Canvas canvas, Size size, _Bete b) {
    final r = _Scene.rect(b, size, hauteur);
    final c = r.topCenter.translate(0, -size.height * 0.07 - math.sin(t * 3) * 3);
    final bulle = RRect.fromRectAndRadius(Rect.fromCenter(center: c, width: size.height * 0.2, height: size.height * 0.11),
        const Radius.circular(14));
    canvas.drawRRect(bulle.shift(const Offset(0, 2)), Paint()..color = const Color(0x33000000));
    canvas.drawRRect(bulle, Paint()..color = Colors.white);
    final mini = Rect.fromCenter(center: c.translate(-size.height * 0.035, 0), width: size.height * 0.09, height: size.height * 0.08);
    final ok = planches?.dessiner(canvas, b.species.name, 'attend', 0, mini) ?? false;
    if (!ok) paintAnimal(canvas, mini.center, mini.height, b.species);
    final tp = TextPainter(
      text: TextSpan(text: '?', style: titleStyle(size.height * 0.07, color: AppColors.teal)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, c.translate(size.height * 0.03, -tp.height / 2));
  }

  /// Une pluie douce et fine (la même que dans la vidéo), qui ne cesse pas pendant le jeu.
  void _pluie(Canvas canvas, Size size) {
    final p = Paint()
      ..color = const Color(0x66EEF0F4)
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.round;
    final rnd = math.Random(5);
    final l = size.height * 0.035;
    for (var i = 0; i < 90; i++) {
      final x0 = rnd.nextDouble() * size.width;
      final v = 0.7 + rnd.nextDouble() * 0.6;
      final y = (rnd.nextDouble() * size.height + t * size.height * 0.9 * v) % (size.height + l) - l;
      final x = (x0 + t * 14 * v) % size.width;
      canvas.drawLine(Offset(x, y), Offset(x + l * 0.12, y + l), p);
    }
  }

  /// De petites flaques qui brillent dans l'herbe, loin des animaux : la pluie, sans menace.
  void _flaques(Canvas canvas, Size size) {
    for (final (i, f) in const [Offset(0.2, 0.86), Offset(0.66, 0.83), Offset(0.88, 0.9)].indexed) {
      final c = _Scene.ecran(f, size);
      final a = 0.18 + 0.08 * math.sin(t * 1.5 + i);
      canvas.drawOval(Rect.fromCenter(center: c, width: size.height * 0.16, height: size.height * 0.025),
          Paint()..color = Color.fromRGBO(200, 225, 240, a));
    }
  }

  /// Le décor de secours (si l'image ne se charge pas) : le ciel, la colline, l'arche en bois.
  void _decorDessine(Canvas canvas, Size s) {
    final ciel = Offset.zero & s;
    canvas.drawRect(
        ciel,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF9ED3D6), Color(0xFFF7E7B0)],
          ).createShader(ciel));
    final colline = Path()
      ..moveTo(0, s.height * 0.8)
      ..quadraticBezierTo(s.width * 0.55, s.height * 0.62, s.width, s.height * 0.74)
      ..lineTo(s.width, s.height)
      ..lineTo(0, s.height)
      ..close();
    canvas.drawPath(colline, Paint()..color = const Color(0xFF8DB85A));
    final p = _Scene.ecran(_Scene.porte, s);
    final arche = Rect.fromCenter(center: p.translate(s.width * 0.08, -s.height * 0.08), width: s.width * 0.5, height: s.height * 0.24);
    canvas.drawRRect(RRect.fromRectAndRadius(arche, const Radius.circular(18)), Paint()..color = const Color(0xFFA9683A));
    canvas.drawRect(Rect.fromCenter(center: p.translate(0, -s.height * 0.05), width: s.width * 0.06, height: s.height * 0.1),
        Paint()..color = const Color(0xFF4E2E16));
    canvas.drawLine(_Scene.ecran(_Scene.piedRampe, s), p,
        Paint()
          ..color = const Color(0xFF8A522B)
          ..strokeWidth = s.width * 0.03);
  }

  @override
  bool shouldRepaint(covariant _ScenePainter old) => true;
}
