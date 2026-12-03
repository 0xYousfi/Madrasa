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

const _count = 16;

/// Cailloux qu'on a le droit de toucher sans perdre.
const _stonesAllowed = 2;

/// Rayon d'une datte, et distance du doigt pour l'attraper (gros pour les petits doigts).
const _r = 30.0;
const _hit = 70.0;

/// L'aire de jeu : les objets tombent de [_top] (sous le palmier) jusqu'au sol, [_ground] du bas.
const _top = 96.0;
const _ground = 118.0;

enum _Fate { falling, caught, bounced, gone }

class _Item {
  _Item(this.spawn, this.x, this.stone);

  final double spawn;
  final double x;
  final bool stone;
  _Fate fate = _Fate.falling;
  double hitAt = 0;

  /// Où l'objet a été touché (pour le « +1 » et le rebond).
  Offset hitPos = Offset.zero;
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

  int get _dates => _items.where((i) => !i.stone).length;

  /// Pour gagner : 8 dattes sur 10 dans le panier, et pas plus de 2 cailloux touchés.
  int get _goal => (_dates * 0.8).ceil();

  int get _left => _items.where((i) => i.fate == _Fate.falling).length;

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
      if (it.fate == _Fate.falling && _t > it.spawn + fall) {
        it.fate = _Fate.gone;
        it.hitAt = it.spawn + fall;
      }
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
      final pos = Offset(it.x * _area.width, _top + _y(it) * (_area.height - _top - _ground));
      final d = (pos - p).distance;
      if (d < _hit && d < bestD) {
        best = it;
        bestD = d;
      }
    }
    if (best == null) return;
    best.hitAt = _t;
    best.hitPos = Offset(best.x * _area.width, _top + _y(best) * (_area.height - _top - _ground));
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
    _ok = _caught >= _goal && _stonesHit <= _stonesAllowed;
    // Une pause-jeu compte comme une étape faite dès que la partie est jouée, réussie ou non.
    if (_pause != null) progressStore.markPause(_pause!, ok: _ok);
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
                      ok: _ok,
                      title: '$_caught dattes dans ton panier',
                      message: _ok
                          ? 'Bravo, tu as bien retenu ton doigt devant les cailloux.'
                          : (_stonesHit > _stonesAllowed
                              ? 'Trop de cailloux touchés : regarde bien avant de toucher.'
                              : 'Il te manquait ${_goal - _caught} datte${_goal - _caught > 1 ? 's' : ''}. Touche-les dès qu\'elles tombent !'),
                      facts: [
                        GameFact('Dattes attrapées', '$_caught / $_dates', good: _caught >= _goal),
                        GameFact('Cailloux touchés', '$_stonesHit ($_stonesAllowed permis)',
                            good: _stonesHit <= _stonesAllowed),
                        GameFact('Pour gagner', '$_goal dattes, $_stonesAllowed cailloux au plus'),
                      ],
                      level: _level,
                      game: _id,
                      record: r.record,
                      change: r.change,
                      onReplay: _start,
                      color: info.color,
                      fromPath: _pause != null,
                    )
                  : !_playing
                      ? _Intro(onStart: _start, color: info.color)
                      : Column(children: [
                          _Hud(
                            caught: _caught,
                            goal: _goal,
                            stonesHit: _stonesHit,
                            left: _left,
                            color: info.color,
                          ),
                          Expanded(child: LayoutBuilder(builder: (context, box) {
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
                        })),
                        ]),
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
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: color.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(14)),
              child: Text(
                'Pour gagner : attrape presque toutes les dattes (8 sur 10),\net touche $_stonesAllowed cailloux au plus.',
                textAlign: TextAlign.center,
                style: bodyStyle(15, weight: FontWeight.w700, height: 1.4),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(width: double.infinity, child: PillButton(label: 'C\'est parti !', onPressed: onStart, background: color)),
          ],
        ),
      ),
    );
  }
}

class _SamplePainter extends CustomPainter {
  const _SamplePainter(this.stone, {this.scale = 1});

  final bool stone;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) => paintDate(canvas, size.center(Offset.zero), 26 * scale, stone: stone);

  @override
  bool shouldRepaint(covariant _SamplePainter old) => false;
}

/// En haut du jeu : les dattes dans le panier par rapport à l'objectif, les cailloux permis
/// (qui deviennent rouges quand on en touche un), et ce qu'il reste à tomber.
class _Hud extends StatelessWidget {
  const _Hud({required this.caught, required this.goal, required this.stonesHit, required this.left, required this.color});

  final int caught;
  final int goal;
  final int stonesHit;
  final int left;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final reached = caught >= goal;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Row(
        children: [
          SizedBox(width: 28, height: 28, child: CustomPaint(painter: _SamplePainter(false, scale: 0.45))),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(reached ? '$caught dattes : objectif atteint !' : '$caught / $goal dattes',
                    style: bodyStyle(14, weight: FontWeight.w800, color: reached ? AppColors.green : color)),
                const SizedBox(height: 3),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: goal == 0 ? 0 : (caught / goal).clamp(0.0, 1.0),
                    minHeight: 8,
                    color: reached ? AppColors.green : color,
                    backgroundColor: color.withValues(alpha: 0.15),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          for (var i = 0; i < _stonesAllowed; i++)
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: Icon(
                i < stonesHit ? Icons.cancel_rounded : Icons.circle,
                size: 22,
                color: i < stonesHit ? const Color(0xFFC0504D) : const Color(0xFFB8BEC4),
              ),
            ),
          const SizedBox(width: 10),
          Text('reste $left', style: bodyStyle(12, weight: FontWeight.w700, color: AppColors.muted)),
        ],
      ),
    );
  }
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
    canvas.clipRect(Offset.zero & size);
    final groundY = h - _ground + _r;
    // Le ciel, puis le sable.
    canvas.drawRect(Offset.zero & size,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFBFE3F5), Color(0xFFFFF4DC)],
          ).createShader(Offset.zero & size));
    canvas.drawRect(Rect.fromLTWH(0, groundY, w, h - groundY), Paint()..color = const Color(0xFFE9CF9E));
    canvas.drawRect(Rect.fromLTWH(0, groundY, w, 5), Paint()..color = const Color(0xFFD7B77F));
    // Le palmier : un tronc sur le côté, la couronne en haut, avec des grappes de dattes.
    final trunk = Paint()..color = const Color(0xFF9A7350);
    final path = Path()
      ..moveTo(w * 0.06, groundY)
      ..quadraticBezierTo(w * 0.02, h * 0.45, w * 0.16, 34)
      ..lineTo(w * 0.22, 40)
      ..quadraticBezierTo(w * 0.1, h * 0.45, w * 0.13, groundY)
      ..close();
    canvas.drawPath(path, trunk);
    final leaf = Paint()..color = const Color(0xFF3FA36B);
    final leafDark = Paint()..color = const Color(0xFF2F8A57);
    for (var k = 0; k < 9; k++) {
      final a = -0.15 + k * 0.42;
      canvas.save();
      canvas.translate(w * 0.19, 34);
      canvas.rotate(a);
      canvas.drawOval(Rect.fromLTWH(0, -11, w * 0.5, 22), k.isEven ? leaf : leafDark);
      canvas.restore();
    }
    for (var k = 0; k < 4; k++) {
      paintDate(canvas, Offset(w * 0.19 + 18 + k * 34.0, 58 + (k % 2) * 8), 9);
    }
    // Le panier, au sol.
    final basket = Rect.fromCenter(center: Offset(w * 0.62, h - 34), width: w * 0.4, height: 48);
    canvas.drawRRect(RRect.fromRectAndRadius(basket, const Radius.circular(16)), Paint()..color = const Color(0xFFC79A5E));
    for (var k = 1; k < 6; k++) {
      final x = basket.left + basket.width * k / 6;
      canvas.drawLine(Offset(x, basket.top + 6), Offset(x, basket.bottom - 6),
          Paint()
            ..color = const Color(0xFFA87C45)
            ..strokeWidth = 3);
    }
    final tp = TextPainter(
      text: TextSpan(text: '$caught', style: titleStyle(24, color: Colors.white)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, basket.center - Offset(tp.width / 2, tp.height / 2));
    // Les objets qui tombent.
    final stoneColor = brown ? const Color(0xFF8A6A50) : const Color(0xFF9AA0A6);
    final span = h - _top - _ground;
    for (final it in items) {
      if (t < it.spawn) continue;
      final y = _top + ((t - it.spawn) / fall).clamp(0.0, 1.0) * span;
      final x = it.x * w;
      switch (it.fate) {
        case _Fate.falling:
          paintDate(canvas, Offset(x, y), _r, stone: it.stone, stoneColor: stoneColor);
        case _Fate.caught:
          // La datte saute dans le panier, et un « +1 » s'envole.
          final k = ((t - it.hitAt) / 0.4).clamp(0.0, 1.0);
          if (k < 1) {
            final p = Offset.lerp(it.hitPos, basket.center, Curves.easeIn.transform(k))!;
            paintDate(canvas, p - Offset(0, 50 * math.sin(math.pi * k)), _r * (1 - 0.5 * k));
          }
          final f = ((t - it.hitAt) / 0.8).clamp(0.0, 1.0);
          if (f < 1) {
            final plus = TextPainter(
              text: TextSpan(
                  text: '+1',
                  style: titleStyle(22, color: AppColors.green.withValues(alpha: 1 - f))),
              textDirection: TextDirection.ltr,
            )..layout();
            plus.paint(canvas, it.hitPos - Offset(plus.width / 2, 40 + 40 * f));
          }
        case _Fate.bounced:
          // Le caillou rebondit et tombe à côté.
          final k = (t - it.hitAt) / 0.8;
          if (k < 1) {
            final p = Offset(it.hitPos.dx + 90 * k, it.hitPos.dy - 60 * math.sin(math.pi * k) + 120 * k * k);
            paintDate(canvas, p, _r, stone: true, stoneColor: stoneColor);
          }
        case _Fate.gone:
          // L'objet touche le sable : une datte ratée s'y pose un instant et s'efface.
          final k = ((t - it.hitAt) / 0.7).clamp(0.0, 1.0);
          if (k < 1) {
            final p = Offset(x, _top + span);
            canvas.saveLayer(Rect.fromCircle(center: p, radius: _r * 2),
                Paint()..color = Colors.white.withValues(alpha: 1 - k));
            paintDate(canvas, p, _r * (1 - 0.3 * k), stone: it.stone, stoneColor: stoneColor);
            canvas.restore();
          }
      }
    }
    if (oups) {
      final o = TextPainter(
        text: TextSpan(text: 'Oups, un caillou !', style: titleStyle(24, color: const Color(0xFFC0504D))),
        textDirection: TextDirection.ltr,
      )..layout();
      final box = Rect.fromCenter(center: Offset(w / 2, h * 0.42), width: o.width + 28, height: o.height + 14);
      canvas.drawRRect(RRect.fromRectAndRadius(box, const Radius.circular(14)), Paint()..color = Colors.white.withValues(alpha: 0.9));
      o.paint(canvas, box.center - Offset(o.width / 2, o.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _FieldPainter old) => true;
}
