import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../../models/game_stats.dart';
import '../../models/progress.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import '../../widgets/game_shapes.dart';
import 'game_common.dart';

/// Attrape les dattes (docs/jeux/dattes.md) : le contrôle de soi.
class CatchGameScreen extends StatefulWidget {
  const CatchGameScreen({super.key});

  @override
  State<CatchGameScreen> createState() => _CatchGameScreenState();
}

/// Niveaux : durée de la chute, part de cailloux, deux objets à la fois, cailloux bruns.
const _levels = <int, ({double fall, double stones, bool twin, bool brown})>{
  1: (fall: 4.2, stones: 0.2, twin: false, brown: false),
  2: (fall: 3.4, stones: 0.3, twin: false, brown: false),
  3: (fall: 2.8, stones: 0.3, twin: true, brown: false),
  4: (fall: 2.4, stones: 0.4, twin: true, brown: true),
  5: (fall: 2.0, stones: 0.4, twin: true, brown: true),
};

const _count = 20;

enum _Fate { falling, caught, bounced, gone }

class _Item {
  _Item(this.spawn, this.x, this.stone);

  final double spawn;
  final double x;
  final bool stone;
  _Fate fate = _Fate.falling;
  double hitAt = 0;
}

class _CatchGameScreenState extends State<CatchGameScreen> with SingleTickerProviderStateMixin {
  static const _id = 'dattes';
  late final Ticker _ticker = createTicker(_tick);
  late int _level;
  List<_Item> _items = [];
  double _t = 0;
  bool _playing = false;
  int _caught = 0;
  int _stonesHit = 0;
  double _oupsAt = -10;
  ({int level, bool record, int change})? _result;
  bool _ok = false;
  Size _area = Size.zero;

  GameInfo get info => games.firstWhere((g) => g.id == _id);
  ({double fall, double stones, bool twin, bool brown}) get _cfg => _levels[_level]!;

  @override
  void initState() {
    super.initState();
    _level = gameStats.levelOf(_id);
  }

  /// Pause-jeu du chemin qui a ouvert ce jeu (null : depuis la salle de jeux).
  String? _pause;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final arg = ModalRoute.of(context)?.settings.arguments;
    if (arg is String) _pause = arg;
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _start() {
    _level = gameStats.levelOf(_id);
    final cfg = _cfg;
    final rnd = math.Random();
    final stones = (_count * cfg.stones).round();
    final kinds = [for (var i = 0; i < _count; i++) i < stones]..shuffle(rnd);
    // Un objet à la fois (niveaux 1 et 2), ou parfois deux qui se chevauchent.
    final gap = cfg.twin ? cfg.fall * 0.55 : cfg.fall + 0.25;
    _items = [
      for (var i = 0; i < _count; i++) _Item(1.0 + i * gap, 0.15 + rnd.nextDouble() * 0.7, kinds[i]),
    ];
    _t = 0;
    _caught = 0;
    _stonesHit = 0;
    _oupsAt = -10;
    _result = null;
    setState(() => _playing = true);
    _ticker
      ..stop()
      ..start();
  }

  void _tick(Duration elapsed) {
    _t = elapsed.inMicroseconds / 1e6;
    final fall = _cfg.fall;
    for (final it in _items) {
      if (it.fate == _Fate.falling && _t > it.spawn + fall) it.fate = _Fate.gone;
    }
    if (_t > _items.last.spawn + fall + 0.6) {
      _ticker.stop();
      _finish();
      return;
    }
    setState(() {});
  }

  /// Hauteur de l'objet dans l'aire de jeu (0 en haut, 1 en bas).
  double _y(_Item it) => ((_t - it.spawn) / _cfg.fall).clamp(0.0, 1.0);

  void _tap(Offset p) {
    if (!_playing) return;
    _Item? best;
    var bestD = double.infinity;
    for (final it in _items) {
      if (it.fate != _Fate.falling || _t < it.spawn) continue;
      final pos = Offset(it.x * _area.width, 90 + _y(it) * (_area.height - 190));
      final d = (pos - p).distance;
      if (d < 56 && d < bestD) {
        best = it;
        bestD = d;
      }
    }
    if (best == null) return;
    best.hitAt = _t;
    if (best.stone) {
      best.fate = _Fate.bounced;
      _stonesHit++;
      _oupsAt = _t;
      HapticFeedback.selectionClick();
    } else {
      best.fate = _Fate.caught;
      _caught++;
      HapticFeedback.lightImpact();
    }
  }

  void _finish() {
    final dates = _items.where((i) => !i.stone).length;
    _ok = _caught >= (dates * 0.8).ceil() && _stonesHit <= 2;
    // Une pause-jeu compte comme une étape faite dès que la partie est jouée, réussie ou non.
    if (_pause != null) progressStore.markDone('pause:$_pause');
    final r = gameStats.recordGame(_id, level: _level, ok: _ok, score: _caught, maxLevel: 5);
    setState(() {
      _playing = false;
      _result = r;
    });
  }

  @override
  Widget build(BuildContext context) {
    final r = _result;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            GameHeader(info: info, level: _level),
            Expanded(
              child: r != null
                  ? GameEnd(
                      title: '$_caught dattes dans ton panier !',
                      message: _ok
                          ? 'Bravo, tu as bien retenu ton doigt devant les cailloux.'
                          : (_stonesHit > 2
                              ? 'Attention aux cailloux : regarde bien avant de toucher.'
                              : 'Presque ! Essaie d\'attraper encore plus de dattes.'),
                      record: r.record,
                      change: r.change,
                      onReplay: _start,
                      color: info.color,
                      fromPath: _pause != null,
                    )
                  : !_playing
                      ? _Intro(onStart: _start, color: info.color)
                      : LayoutBuilder(builder: (context, box) {
                          _area = box.biggest;
                          return GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTapDown: (d) => _tap(d.localPosition),
                            child: CustomPaint(
                              size: box.biggest,
                              painter: _FieldPainter(
                                items: _items,
                                t: _t,
                                fall: _cfg.fall,
                                brown: _cfg.brown,
                                caught: _caught,
                                oups: _t - _oupsAt < 0.9,
                              ),
                            ),
                          );
                        }),
            ),
          ],
        ),
      ),
    );
  }
}

/// La consigne, en images : une datte (oui), un caillou (non).
class _Intro extends StatelessWidget {
  const _Intro({required this.onStart, required this.color});

  final VoidCallback onStart;
  final Color color;

  @override
  Widget build(BuildContext context) {
    Widget sample(bool stone) => Column(
          children: [
            SizedBox(width: 90, height: 90, child: CustomPaint(painter: _SamplePainter(stone))),
            Icon(stone ? Icons.close_rounded : Icons.check_rounded,
                color: stone ? const Color(0xFFC0504D) : AppColors.green, size: 40),
          ],
        );
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Touche les dattes,\npas les cailloux !', textAlign: TextAlign.center, style: titleStyle(26, color: color)),
            const SizedBox(height: 18),
            Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [sample(false), sample(true)]),
            const SizedBox(height: 24),
            SizedBox(width: double.infinity, child: PillButton(label: 'C\'est parti !', onPressed: onStart, background: color)),
          ],
        ),
      ),
    );
  }
}

class _SamplePainter extends CustomPainter {
  const _SamplePainter(this.stone);

  final bool stone;

  @override
  void paint(Canvas canvas, Size size) => paintDate(canvas, size.center(Offset.zero), 26, stone: stone);

  @override
  bool shouldRepaint(covariant _SamplePainter old) => false;
}

class _FieldPainter extends CustomPainter {
  _FieldPainter({
    required this.items,
    required this.t,
    required this.fall,
    required this.brown,
    required this.caught,
    required this.oups,
  });

  final List<_Item> items;
  final double t;
  final double fall;
  final bool brown;
  final int caught;
  final bool oups;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawRect(Offset.zero & size,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFD7ECFA), Color(0xFFFFF4DC)],
          ).createShader(Offset.zero & size));
    // Le palmier, en haut.
    final leaf = Paint()..color = const Color(0xFF3FA36B);
    for (var k = 0; k < 7; k++) {
      final a = math.pi + k * math.pi / 6;
      canvas.save();
      canvas.translate(w / 2, 40);
      canvas.rotate(a);
      canvas.drawOval(Rect.fromLTWH(0, -14, w * 0.32, 28), leaf);
      canvas.restore();
    }
    canvas.drawCircle(Offset(w / 2, 40), 18, Paint()..color = const Color(0xFF8B6B47));
    // Le panier, en bas.
    final basket = Rect.fromCenter(center: Offset(w / 2, h - 40), width: w * 0.5, height: 60);
    canvas.drawRRect(RRect.fromRectAndRadius(basket, const Radius.circular(18)), Paint()..color = const Color(0xFFC79A5E));
    for (var k = 1; k < 6; k++) {
      final x = basket.left + basket.width * k / 6;
      canvas.drawLine(Offset(x, basket.top + 6), Offset(x, basket.bottom - 6),
          Paint()
            ..color = const Color(0xFFA87C45)
            ..strokeWidth = 3);
    }
    final tp = TextPainter(
      text: TextSpan(text: '$caught', style: titleStyle(26, color: Colors.white)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(w / 2 - tp.width / 2, h - 40 - tp.height / 2));
    // Les objets qui tombent.
    final stoneColor = brown ? const Color(0xFF8A6A50) : const Color(0xFF9AA0A6);
    for (final it in items) {
      if (t < it.spawn) continue;
      final y = 90 + ((t - it.spawn) / fall).clamp(0.0, 1.0) * (h - 190);
      final x = it.x * w;
      switch (it.fate) {
        case _Fate.falling:
          paintDate(canvas, Offset(x, y), 24, stone: it.stone, stoneColor: stoneColor);
        case _Fate.caught:
          // La datte saute dans le panier.
          final k = ((t - it.hitAt) / 0.35).clamp(0.0, 1.0);
          if (k < 1) {
            final p = Offset.lerp(Offset(x, y), Offset(w / 2, h - 50), k)!;
            paintDate(canvas, p, 24 * (1 - 0.4 * k));
          }
        case _Fate.bounced:
          // Le caillou rebondit et tombe à côté.
          final k = (t - it.hitAt) / 0.8;
          if (k < 1) {
            final p = Offset(x + 90 * k, y - 60 * math.sin(math.pi * k) + 120 * k * k);
            paintDate(canvas, p, 24, stone: true, stoneColor: stoneColor);
          }
        case _Fate.gone:
          break;
      }
    }
    if (oups) {
      final o = TextPainter(
        text: TextSpan(text: 'Oups, un caillou !', style: titleStyle(22, color: const Color(0xFFC0504D))),
        textDirection: TextDirection.ltr,
      )..layout();
      o.paint(canvas, Offset(w / 2 - o.width / 2, h * 0.45));
    }
  }

  @override
  bool shouldRepaint(covariant _FieldPainter old) => true;
}
