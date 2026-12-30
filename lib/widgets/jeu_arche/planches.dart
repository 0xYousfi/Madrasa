part of 'jeu_arche.dart';

// Les planches d'images des animaux (assets/jeux/arche/<animal>-<mouvement>.webp, embarquées) et le décor.
// Leurs mesures sont dans assets/jeux/arche.json (tools/jeux/sprites_arche.py). Si quelque chose ne se charge
// pas, le jeu se joue avec les animaux dessinés (animaux.dart) : il ne se bloque jamais.

class _Planche {
  _Planche(this.image, this.w, this.h, this.n);

  final ui.Image image;
  final int w, h, n;
}

class _Planches {
  _Planches(this.decor, this.animaux, this.fps, this.cols);

  final ui.Image? decor;
  final Map<String, Map<String, _Planche>> animaux;
  final int fps, cols;

  static Future<_Planches?>? _cache;

  /// Chargées une seule fois (dès le début de la vidéo), puis gardées.
  static Future<_Planches?> cache() => _cache ??= charger().then((p) {
        if (p == null) _cache = null; // on réessaiera la prochaine fois
        return p;
      });

  static Future<_Planches?> charger() async {
    try {
      final meta = await Contenu.json('assets/jeux/arche.json') as Map<String, dynamic>;
      final fps = meta['fps'] as int, cols = meta['cols'] as int;
      final decor = await _image('assets/jeux/arche/decor.jpg');
      final animaux = <String, Map<String, _Planche>>{};
      final travaux = <Future<void>>[];
      for (final e in (meta['animaux'] as Map<String, dynamic>).entries) {
        final a = e.value as Map<String, dynamic>;
        for (final m in (a['mouvements'] as Map<String, dynamic>).entries) {
          travaux.add(_image('assets/jeux/arche/${e.key}-${m.key}.webp').then((img) {
            (animaux[e.key] ??= {})[m.key] = _Planche(img, a['w'] as int, a['h'] as int, m.value as int);
          }));
        }
      }
      await Future.wait(travaux);
      return _Planches(decor, animaux, fps, cols);
    } catch (_) {
      return null; // une planche manque : les animaux dessinés
    }
  }

  static Future<ui.Image> _image(String chemin) async {
    final octets = await Contenu.octets(chemin);
    final codec = await ui.instantiateImageCodec(octets.buffer.asUint8List(octets.offsetInBytes, octets.lengthInBytes));
    return (await codec.getNextFrame()).image;
  }

  /// Dessine l'image de [animal] pour ce [mouvement] à l'instant [t] (secondes depuis son début), les pattes
  /// au bas de [r]. Renvoie false si la planche manque (on dessinera l'animal de secours).
  bool dessiner(Canvas canvas, String animal, String mouvement, double t, Rect r,
      {bool gauche = false, double opacite = 1}) {
    final p = animaux[animal]?[mouvement];
    if (p == null) return false;
    final i = (t * fps).floor() % p.n;
    final src = Rect.fromLTWH(((i % cols) * p.w).toDouble(), ((i ~/ cols) * p.h).toDouble(), p.w.toDouble(), p.h.toDouble());
    final h = r.height;
    final w = h * p.w / p.h;
    final dst = Rect.fromLTWH(r.center.dx - w / 2, r.bottom - h, w, h);
    canvas.save();
    if (gauche) {
      canvas.translate(dst.center.dx * 2, 0);
      canvas.scale(-1, 1);
    }
    canvas.drawImageRect(p.image, src, dst, Paint()
      ..filterQuality = FilterQuality.medium
      ..color = Color.fromRGBO(255, 255, 255, opacite));
    canvas.restore();
    return true;
  }
}
