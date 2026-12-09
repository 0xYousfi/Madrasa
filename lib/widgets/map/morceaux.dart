part of '../journey_map.dart';

// Les morceaux de la carte : les petites bêtes, l'avatar, chaque arrêt.

/// Les morceaux dessinés par la carte (rangés à part pour garder chaque fichier court).
extension _MapPieces on _JourneyMapState {
  /// Deux papillons (des lucioles la nuit) près des dernières étapes finies.
  List<Widget> _critters(List<MapStop> stops, List<Offset> centers, double width) {
    if (_reduced) return const [];
    final done = [
      for (var i = stops.length - 1; i >= 0; i--)
        if (stops[i].state == StopState.done) i,
    ].take(2);
    return [
      for (final i in done)
        Positioned(
          left: (centers[i].dx < width / 2 ? centers[i].dx + 30 : centers[i].dx - 100)
              .clamp(0.0, width - 70),
          top: centers[i].dy - 70,
          width: 70,
          height: 60,
          child: IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: CritterPainter(ambient: _ambient, color: stops[i].color, seed: i),
              ),
            ),
          ),
        ),
    ];
  }

  /// L'avatar, au-dessus de son étape ; pendant la marche, il suit le chemin en sautillant
  /// (en passant sous l'arc quand on change de chapitre).
  Widget _avatar(List<Offset> centers, int home, Path? route, {required double lift}) {
    return AnimatedBuilder(
      animation: _move,
      builder: (context, child) {
        var c = centers[home];
        var hop = 0.0;
        if (route != null) {
          final t = _walkT;
          final metric = route.computeMetrics().first;
          c = metric.getTangentForOffset(metric.length * t)?.position ?? c;
          hop = (math.sin(t * math.pi * 6)).abs() * 8;
        }
        return Positioned(
          left: c.dx - _avatarSize / 2,
          top: c.dy - lift - _avatarSize - 4 - hop,
          width: _avatarSize,
          height: _avatarSize,
          child: child!,
        );
      },
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: DecoratedBox(
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              boxShadow: [BoxShadow(color: Color(0x33000000), blurRadius: 6, offset: Offset(0, 3))],
            ),
            child: Padding(
              padding: const EdgeInsets.all(3),
              child: Avatar(id: widget.avatarId!, size: _avatarSize - 6),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _stop(MapStop stop, int i, Offset c, double width, {bool popping = false}) {
    final current = stop.state == StopState.current;
    // Plus proche (l'étape en cours, les étapes faites) : plus grand. Plus loin : plus petit.
    final size = switch (stop.state) {
      StopState.current => 84.0,
      StopState.done || StopState.open => 62.0,
      _ => 50.0,
    };
    Widget button = _StopButton(stop: stop, size: size);
    if (popping) {
      // La nouvelle étape apparaît avec un petit rebond, une fois le chemin tracé.
      button = AnimatedBuilder(
        animation: _move,
        builder: (context, child) {
          final p = _popT;
          final scale = _move.value < 0.7 ? 0.6 : 0.6 + 0.4 * Curves.elasticOut.transform(p);
          return Transform.scale(scale: scale, child: child);
        },
        child: button,
      );
    }
    const halo = 30.0;
    // L'étiquette va du côté où il y a le plus de place.
    final rightSpace = width - (c.dx + size / 2 + 10) - 6;
    final leftSpace = c.dx - size / 2 - 10 - 6;
    final onRight = rightSpace >= leftSpace;
    final space = onRight ? rightSpace : leftSpace;
    final Widget? label = switch (stop.state) {
      StopState.current => _Bulle(stop: stop),
      StopState.done || StopState.open => _Etiquette(stop: stop),
      _ => null,
    };
    final labelWidth = current ? space.clamp(120.0, 172.0) : space.clamp(60.0, 130.0);
    return [
      if (current)
        Positioned(
          left: c.dx - size / 2 - halo,
          top: c.dy - size / 2 - halo,
          width: size + 2 * halo,
          height: size + 2 * halo,
          child: IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(painter: _HaloPainter(_ambient, reduced: _reduced)),
            ),
          ),
        ),
      Positioned(
        left: c.dx - size / 2,
        top: c.dy - size / 2,
        child: button,
      ),
      if (label != null)
        Positioned(
          left: onRight ? c.dx + size / 2 + 10 : c.dx - size / 2 - 10 - labelWidth,
          top: current ? c.dy - 60 : c.dy - 12,
          width: labelWidth,
          child: Align(alignment: onRight ? Alignment.topLeft : Alignment.topRight, child: label),
        ),
    ];
  }
}
