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

part 'catch_game/dessins.dart';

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
  6: (fall: 1.8, stones: 0.45, twin: true, brown: true),
  7: (fall: 1.6, stones: 0.5, twin: true, brown: true),
  8: (fall: 1.45, stones: 0.5, twin: true, brown: true),
  9: (fall: 1.35, stones: 0.55, twin: true, brown: true),
  10: (fall: 1.25, stones: 0.55, twin: true, brown: true),
  11: (fall: 1.15, stones: 0.6, twin: true, brown: true),
  12: (fall: 1.05, stones: 0.6, twin: true, brown: true),
};

const _count = 16;

/// Les dattes d'une partie au niveau [level] (les autres objets sont des cailloux), et
/// l'objectif pour gagner : 80 % de ces dattes, arrondi au-dessus (11 sur 13 au niveau 1).
({int dates, int goal}) catchGoal(int level) {
  final dates = _count - (_count * _levels[level]!.stones).round();
  return (dates: dates, goal: (dates * 0.8).ceil());
}

/// Les vies : chaque caillou touché en retire une ; à 2 cailloux, la partie s'arrête, perdue.
const _lives = 2;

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

  /// Pause-jeu du chemin qui a ouvert ce jeu (null : depuis la salle de jeux).
  String? _pause;

  bool _ready = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    _ready = true;
    // La pause-jeu du chemin fixe le niveau : on prépare la partie une fois qu'on la connaît.
    final arg = ModalRoute.of(context)?.settings.arguments;
    if (arg is String) _pause = arg;
    _level = gameStats.levelFor(_id, _pause);
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  int get _dates => _items.where((i) => !i.stone).length;

  /// Pour gagner : 80 % des dattes dans le panier (catchGoal), sans toucher 2 cailloux.
  int get _goal => (_dates * 0.8).ceil();

  int get _left => _items.where((i) => i.fate == _Fate.falling).length;

  void _start() {
    _level = gameStats.levelFor(_id, _pause);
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
      HapticFeedback.heavyImpact();
      if (_stonesHit >= _lives) {
        // Plus de vie : la partie s'arrête tout de suite.
        _ticker.stop();
        _finish();
        return;
      }
    } else {
      best.fate = _Fate.caught;
      _caught++;
      HapticFeedback.lightImpact();
    }
  }

  void _finish() {
    _ok = _caught >= _goal && _stonesHit < _lives;
    // Une pause-jeu ne compte que gagnée (progressStore.markPause).
    if (_pause != null) progressStore.markPause(_pause!, ok: _ok);
    final r = gameStats.recordGame(_id, level: _level, ok: _ok, score: _caught, pause: _pause);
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
                          : (_stonesHit >= _lives
                              ? '$_lives cailloux touchés : la partie s\'arrête. Regarde bien avant de toucher !'
                              : 'Il te manquait ${_goal - _caught} datte${_goal - _caught > 1 ? 's' : ''}. Touche-les dès qu\'elles tombent !'),
                      facts: [
                        GameFact('Dattes attrapées', '$_caught / $_dates', good: _caught >= _goal),
                        GameFact('Cailloux touchés', '$_stonesHit sur $_lives vies', good: _stonesHit < _lives),
                        GameFact('Pour gagner', '$_goal dattes, sans toucher $_lives cailloux'),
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
                      ? _Intro(onStart: _start, color: info.color, goal: catchGoal(_level))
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
