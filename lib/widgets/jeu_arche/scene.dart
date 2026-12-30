part of 'jeu_arche.dart';

// La scène : le décor de l'arche (image au rendu des vidéos, essais/fal/jeu-arche/images/decor-arche-23.jpg),
// les places dans le pré, le chemin jusqu'à la porte, et le dessin des animaux (du plus loin au plus près).

class _Scene {
  /// Écran large (paysage, projection) : tout le décor ; sinon un carré centré sur l'arche et sa rampe.
  static bool large = false;

  /// La partie du décor montrée (fractions de l'image 1024 × 576 : x de début et de fin).
  static (double, double) get cadre => large ? (0.0, 1.0) : (0.28, 0.84);

  // Les repères du décor (fractions de l'image), relevés sur decor-arche-23.jpg.
  static const porte = Offset(0.585, 0.695);
  static const piedRampe = Offset(0.43, 0.82);
  static const attente1 = Offset(0.385, 0.845);
  static const attente2 = Offset(0.47, 0.86);

  /// Vitesse de marche (fraction de la largeur du décor par seconde).
  static const vitesse = 0.07;

  /// Les places de départ dans le pré : deux rangées, sur toute la largeur visible, loin de la rampe.
  static List<Offset> places(int n) {
    final (x0, x1) = cadre;
    final parRang = (n / 2).ceil();
    final pas = (x1 - x0 - 0.12) / parRang;
    return [
      for (var i = 0; i < n; i++)
        Offset(x0 + 0.06 + pas * ((i ~/ 2) + (i.isOdd ? 0.75 : 0.25)), i.isOdd ? 0.985 : 0.915),
    ];
  }

  /// Du décor à l'écran.
  static Offset ecran(Offset f, Size s) {
    final (x0, x1) = cadre;
    return Offset((f.dx - x0) / (x1 - x0) * s.width, f.dy * s.height);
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

class _ScenePainter extends CustomPainter {
  _ScenePainter({required this.betes, required this.t, required this.planches, required this.hauteur});

  final List<_Bete> betes;
  final double t;
  final _Planches? planches;
  final double hauteur;

  @override
  void paint(Canvas canvas, Size size) {
    final decor = planches?.decor;
    if (decor != null) {
      final (x0, x1) = _Scene.cadre;
      final src = Rect.fromLTWH(decor.width * x0, 0, decor.width * (x1 - x0), decor.height.toDouble());
      canvas.drawImageRect(decor, src, Offset.zero & size, Paint()..filterQuality = FilterQuality.medium);
    } else {
      _decorDessine(canvas, size);
    }
    final ordre = [...betes.where((b) => b.etat != _Etat.parti)]..sort((a, b) => a.pos.dy.compareTo(b.pos.dy));
    for (final b in ordre) {
      final r = _Scene.rect(b, size, hauteur);
      // L'ombre sous les pattes.
      canvas.drawOval(Rect.fromCenter(center: r.bottomCenter, width: r.width * 0.6, height: r.height * 0.08),
          Paint()..color = Color.fromRGBO(40, 30, 10, 0.25 * b.fondu));
      var rr = r;
      if (b.etat == _Etat.non) rr = r.shift(Offset(math.sin((t - b.debut) * 40) * 6, 0));
      final mvt = switch (b.etat) {
        _Etat.va || _Etat.monte => 'marche',
        _Etat.joie => 'joie',
        _ => 'attend',
      };
      // Les animaux du pré regardent vers l'arche ; en marche, dans le sens de la marche.
      final gauche = b.etat == _Etat.pre || b.etat == _Etat.non ? b.pos.dx > _Scene.piedRampe.dx : b.versGauche;
      final dessine = planches?.dessiner(canvas, b.species.name, mvt, t - b.debut, rr, gauche: gauche, opacite: b.fondu) ?? false;
      if (!dessine) {
        canvas.save();
        if (gauche) {
          canvas.translate(rr.center.dx * 2, 0);
          canvas.scale(-1, 1);
        }
        final saut = b.etat == _Etat.joie ? -(math.sin((t - b.debut) * 9).abs()) * rr.height * 0.15 : 0.0;
        paintAnimal(canvas, rr.center.translate(0, saut), rr.height, b.species);
        canvas.restore();
      }
    }
  }

  /// Le décor de secours (si l'image ne se charge pas) : le ciel, la colline, l'arche en bois.
  void _decorDessine(Canvas canvas, Size s) {
    final ciel = Rect.fromLTWH(0, 0, s.width, s.height);
    canvas.drawRect(
        ciel,
        Paint()
          ..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [
            Color(0xFF9ED3D6),
            Color(0xFFF7E7B0),
          ]).createShader(ciel));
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
    final pied = _Scene.ecran(_Scene.piedRampe, s);
    canvas.drawLine(pied, p, Paint()
      ..color = const Color(0xFF8A522B)
      ..strokeWidth = s.width * 0.03);
  }

  @override
  bool shouldRepaint(covariant _ScenePainter old) => true;
}

/// En haut à droite : les couples montés, en chiffres arabes aussi.
class _Compteur extends StatelessWidget {
  const _Compteur({required this.couples, required this.total, required this.color});

  final int couples;
  final int total;
  final Color color;

  static String ar(int n) => n.toString().split('').map((c) => '٠١٢٣٤٥٦٧٨٩'[int.parse(c)]).join();

  @override
  Widget build(BuildContext context) => Semantics(
        label: '$couples couples sur $total',
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(14)),
          child: Text('${ar(couples)} / ${ar(total)}', style: titleStyle(20, color: color)),
        ),
      );
}

/// Avant de jouer : le verset (Hamidullah, 11:40, début), la consigne, « C'est parti ! ».
class _Accueil extends StatelessWidget {
  const _Accueil({required this.color, required this.onStart});

  final Color color;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white.withValues(alpha: 0.82),
      padding: const EdgeInsets.all(16),
      child: Center(
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('Allah a dit à Nouh :', style: bodyStyle(15, weight: FontWeight.w800, color: color)),
            const SizedBox(height: 4),
            Text('« Charge [dans l’arche] un couple de chaque espèce… »',
                textAlign: TextAlign.center, style: bodyStyle(17, weight: FontWeight.w800, height: 1.35)),
            Text('(Coran, 11:40)', style: bodyStyle(13, weight: FontWeight.w700, color: AppColors.muted)),
            const SizedBox(height: 10),
            Text('À toi : fais monter les animaux deux par deux !',
                textAlign: TextAlign.center, style: bodyStyle(16, weight: FontWeight.w800)),
            const SizedBox(height: 14),
            PillButton(label: 'C\'est parti !', onPressed: onStart, background: color),
          ]),
        ),
      ),
    );
  }
}

/// La fin : tous les couples sont dans l'arche.
class _Fin extends StatelessWidget {
  const _Fin({required this.color, required this.label, required this.onFini});

  final Color color;
  final String label;
  final VoidCallback onFini;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white.withValues(alpha: 0.7),
      padding: const EdgeInsets.all(16),
      child: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.star_rounded, color: AppColors.sun, size: 64),
          Text('Bravo !', style: titleStyle(30, color: color)),
          const SizedBox(height: 4),
          Text('Tous les animaux sont dans l\'arche, deux par deux.',
              textAlign: TextAlign.center, style: bodyStyle(16, weight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text('Dans la vraie vie : range tes jouets deux par deux, avec Papa ou Maman.',
              textAlign: TextAlign.center, style: bodyStyle(14, weight: FontWeight.w700, color: AppColors.muted)),
          const SizedBox(height: 14),
          PillButton(label: label, onPressed: onFini, background: color),
        ]),
      ),
    );
  }
}
