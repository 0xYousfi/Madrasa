import 'dart:collection';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/game_stats.dart';
import '../../models/progress.dart';
import '../../theme.dart';
import '../../widgets/game_shapes.dart';
import '../../widgets/three_d.dart';
import 'game_common.dart';

/// Le labyrinthe en relief (docs/jeux/labyrinthe.md) : la datte glisse jusqu'à un mur ;
/// il faut prévoir ses mouvements pour la mener au panier. Logique et planification ;
/// on apprend aussi les directions (haut, bas, gauche, droite).
class MazeGameScreen extends StatefulWidget {
  const MazeGameScreen({super.key});

  @override
  State<MazeGameScreen> createState() => _MazeGameScreenState();
}

/// Niveaux : taille du plateau, nombre de coups minimal (de… à…), murs.
const _levels = <int, ({int n, int minMoves, int maxMoves, int walls})>{
  1: (n: 4, minMoves: 1, maxMoves: 2, walls: 3),
  2: (n: 5, minMoves: 2, maxMoves: 3, walls: 5),
  3: (n: 5, minMoves: 3, maxMoves: 4, walls: 7),
  4: (n: 6, minMoves: 4, maxMoves: 5, walls: 10),
  5: (n: 7, minMoves: 5, maxMoves: 7, walls: 14),
};

const _boards = 3;

enum Dir { haut, bas, gauche, droite }

extension on Dir {
  (int, int) get d => switch (this) {
        Dir.haut => (0, -1),
        Dir.bas => (0, 1),
        Dir.gauche => (-1, 0),
        Dir.droite => (1, 0),
      };
  IconData get icon => switch (this) {
        Dir.haut => Icons.arrow_upward_rounded,
        Dir.bas => Icons.arrow_downward_rounded,
        Dir.gauche => Icons.arrow_back_rounded,
        Dir.droite => Icons.arrow_forward_rounded,
      };
}

/// Un plateau : des blocs (cases pleines), un départ, un panier.
class Board {
  Board(this.n, this.blocks, this.start, this.goal);

  final int n;
  final Set<(int, int)> blocks;
  final (int, int) start;
  final (int, int) goal;

  bool free((int, int) c) => c.$1 >= 0 && c.$2 >= 0 && c.$1 < n && c.$2 < n && !blocks.contains(c);

  /// La datte glisse jusqu'au mur (ou au bord). Elle tombe dans le panier si elle passe dessus.
  ({(int, int) end, List<(int, int)> path, bool goal}) slide((int, int) from, Dir dir) {
    final (dx, dy) = dir.d;
    var c = from;
    final path = <(int, int)>[from];
    while (true) {
      final nxt = (c.$1 + dx, c.$2 + dy);
      if (!free(nxt)) break;
      c = nxt;
      path.add(c);
      if (c == goal) return (end: c, path: path, goal: true);
    }
    return (end: c, path: path, goal: false);
  }

  /// Le plus petit nombre de coups pour arriver au panier (null : impossible).
  int? minMoves() {
    final seen = <(int, int)>{start};
    final q = Queue<((int, int), int)>()..add((start, 0));
    while (q.isNotEmpty) {
      final (c, k) = q.removeFirst();
      for (final d in Dir.values) {
        final s = slide(c, d);
        if (s.goal) return k + 1;
        if (seen.add(s.end)) q.add((s.end, k + 1));
      }
    }
    return null;
  }

  /// Un plateau au hasard, avec une solution de la bonne longueur.
  static Board generate(math.Random rnd, ({int n, int minMoves, int maxMoves, int walls}) cfg) {
    for (var attempt = 0; attempt < 4000; attempt++) {
      final n = cfg.n;
      final blocks = <(int, int)>{};
      while (blocks.length < cfg.walls) {
        blocks.add((rnd.nextInt(n), rnd.nextInt(n)));
      }
      final start = (rnd.nextInt(n), rnd.nextInt(n));
      final goal = (rnd.nextInt(n), rnd.nextInt(n));
      if (blocks.contains(start) || blocks.contains(goal) || start == goal) continue;
      final b = Board(n, blocks, start, goal);
      final m = b.minMoves();
      if (m != null && m >= cfg.minMoves && m <= cfg.maxMoves) return b;
    }
    // Secours : un plateau vide, panier dans le coin opposé.
    return Board(cfg.n, {}, (0, 0), (cfg.n - 1, cfg.n - 1));
  }
}

class _MazeGameScreenState extends State<MazeGameScreen> with SingleTickerProviderStateMixin {
  static const _id = 'labyrinthe';
  late int _level;
  int _index = 0;
  int _good = 0;
  late Board _board;
  late int _best;
  (int, int) _pos = (0, 0);
  int _moves = 0;
  bool _won = false;
  List<(int, int)> _path = [];
  Dir? _tilt;
  late final AnimationController _anim = AnimationController(vsync: this)..addListener(() => setState(() {}));
  ({int level, bool record, int change})? _result;
  bool _ok = false;
  String? _pause;
  final _rnd = math.Random();

  GameInfo get info => games.firstWhere((g) => g.id == _id);

  @override
  void initState() {
    super.initState();
    _level = gameStats.levelOf(_id);
    _newBoard();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final arg = ModalRoute.of(context)?.settings.arguments;
    if (arg is String) _pause = arg;
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  void _newBoard() {
    _board = Board.generate(_rnd, _levels[_level]!);
    _best = _board.minMoves() ?? 1;
    _restart();
  }

  void _restart() {
    _pos = _board.start;
    _moves = 0;
    _won = false;
    _path = [];
    _tilt = null;
    _anim.value = 0;
  }

  void _move(Dir d) {
    if (_won || _anim.isAnimating) return;
    final s = _board.slide(_pos, d);
    if (s.path.length < 2) {
      HapticFeedback.selectionClick();
      return;
    }
    setState(() {
      _moves++;
      _path = s.path;
      _tilt = d;
    });
    _anim
      ..duration = Duration(milliseconds: 140 * (s.path.length - 1) + 120)
      ..forward(from: 0).whenComplete(() {
        if (!mounted) return;
        setState(() {
          _pos = s.end;
          _path = [];
          _tilt = null;
          if (s.goal) {
            _won = true;
            // Plateau réussi si l'enfant a trouvé un chemin proche du plus court.
            if (_moves <= _best + 2) _good++;
            HapticFeedback.mediumImpact();
          }
        });
      });
  }

  void _next() {
    if (_index + 1 >= _boards) {
      _ok = _good >= 2;
      if (_pause != null) progressStore.markPause(_pause!, ok: _ok);
      final r = gameStats.recordGame(_id, level: _level, ok: _ok, score: _good, maxLevel: 5);
      setState(() => _result = r);
      return;
    }
    setState(() {
      _index++;
      _newBoard();
    });
  }

  void _replay() => setState(() {
        _level = gameStats.levelOf(_id);
        _index = 0;
        _good = 0;
        _result = null;
        _newBoard();
      });

  /// Position actuelle de la datte (pendant la glissade, entre deux cases).
  Offset get _datePos {
    if (_path.length < 2) return Offset(_pos.$1.toDouble(), _pos.$2.toDouble());
    final f = Curves.easeIn.transform(_anim.value) * (_path.length - 1);
    final i = f.floor().clamp(0, _path.length - 2);
    final k = f - i;
    final a = _path[i], b = _path[i + 1];
    return Offset(a.$1 + (b.$1 - a.$1) * k, a.$2 + (b.$2 - a.$2) * k);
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
                      title: '$_good labyrinthes bien menés sur $_boards',
                      facts: [
                        GameFact('Labyrinthes réussis', '$_good / $_boards', good: _ok),
                        const GameFact('Pour gagner', '2 labyrinthes en peu de coups'),
                      ],
                      level: _level,
                      game: _id,
                      message: _ok
                          ? 'Bravo ! Tu as bien prévu le chemin de la datte.'
                          : 'Avant de glisser, regarde où la datte va s\'arrêter.',
                      record: r.record,
                      change: r.change,
                      onReplay: _replay,
                      color: info.color,
                      fromPath: _pause != null,
                    )
                  : Column(
                      children: [
                        Text('Labyrinthe ${_index + 1} sur $_boards · coups : $_moves',
                            style: bodyStyle(14, weight: FontWeight.w800, color: AppColors.muted)),
                        Text('Mène la datte au panier !', style: titleStyle(22, color: info.color)),
                        Text('Elle glisse jusqu\'au mur.', style: bodyStyle(13, weight: FontWeight.w600, color: AppColors.muted)),
                        Expanded(
                          child: GestureDetector(
                            onPanEnd: (d) {
                              final v = d.velocity.pixelsPerSecond;
                              if (v.distance < 120) return;
                              _move(v.dx.abs() > v.dy.abs()
                                  ? (v.dx > 0 ? Dir.droite : Dir.gauche)
                                  : (v.dy > 0 ? Dir.bas : Dir.haut));
                            },
                            child: CustomPaint(
                              size: Size.infinite,
                              painter: _BoardPainter(_board, _datePos, _tilt, _anim.value, _won),
                            ),
                          ),
                        ),
                        if (_won)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Flexible(
                                  child: Text(_moves <= _best ? 'Parfait, en $_moves coups !' : 'Arrivée en $_moves coups !',
                                      textAlign: TextAlign.center,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: bodyStyle(15, weight: FontWeight.w800)),
                                ),
                                const SizedBox(width: 10),
                                FilledButton(
                                  onPressed: _next,
                                  style: FilledButton.styleFrom(backgroundColor: info.color, shape: const StadiumBorder()),
                                  child: const Text('Suivant'),
                                ),
                              ],
                            ),
                          )
                        else
                          Padding(
                            padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                            child: Row(
                              children: [
                                for (final d in [Dir.gauche, Dir.haut, Dir.bas, Dir.droite])
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.all(4),
                                      child: FilledButton(
                                        onPressed: () => _move(d),
                                        style: FilledButton.styleFrom(
                                          backgroundColor: Colors.white,
                                          foregroundColor: info.color,
                                          side: BorderSide(color: info.color, width: 2),
                                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                        ),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(d.icon, size: 26),
                                            FittedBox(
                                              fit: BoxFit.scaleDown,
                                              child: Text(d.name, style: bodyStyle(12, weight: FontWeight.w800, color: info.color)),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                IconButton(
                                  tooltip: 'Recommencer',
                                  onPressed: () => setState(_restart),
                                  icon: Icon(Icons.replay_rounded, color: info.color, size: 30),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Le plateau en relief, vu un peu de haut ; il penche dans le sens où la datte glisse.
class _BoardPainter extends CustomPainter {
  _BoardPainter(this.board, this.date, this.tilt, this.t, this.won);

  final Board board;
  final Offset date;
  final Dir? tilt;
  final double t;
  final bool won;

  @override
  void paint(Canvas canvas, Size size) {
    final n = board.n;
    final cam = Camera3(center: Offset(size.width / 2, size.height * 0.52), scale: math.min(size.width, size.height) / (n + 1.4), distance: 14);
    // Le plateau penche un peu pendant la glissade (le relief se voit).
    final lean = math.sin(math.pi * t) * 0.08;
    final (tx, ty) = tilt?.d ?? (0, 0);
    V3 view(V3 p) => p.rotY(-tx * lean).rotX(-0.95 + ty * lean);
    V3 cell(double x, double y, double h) => V3(x - (n - 1) / 2, h, (n - 1) / 2 - y);
    Offset pr(V3 p) => cam.project(view(p));
    // Le sol.
    final half = n / 2 + 0.15;
    final floor = [V3(-half, 0, -half), V3(half, 0, -half), V3(half, 0, half), V3(-half, 0, half)];
    canvas.drawPath(Path()..addPolygon([for (final p in floor) pr(p)], true), Paint()..color = const Color(0xFFEAD9B8));
    for (var i = 0; i < n; i++) {
      for (var j = 0; j < n; j++) {
        if ((i + j).isOdd) {
          final q = [cell(i - 0.5, j - 0.5, 0), cell(i + 0.5, j - 0.5, 0), cell(i + 0.5, j + 0.5, 0), cell(i - 0.5, j + 0.5, 0)];
          canvas.drawPath(Path()..addPolygon([for (final p in q) pr(p)], true), Paint()..color = const Color(0xFFE0CDA6));
        }
      }
    }
    // Le panier.
    final g = pr(cell(board.goal.$1.toDouble(), board.goal.$2.toDouble(), 0));
    final s = cam.scale * 0.42;
    canvas.drawOval(Rect.fromCenter(center: g, width: s * 2, height: s * 1.1), Paint()..color = const Color(0xFFC79A5E));
    canvas.drawOval(Rect.fromCenter(center: g + Offset(0, -s * 0.15), width: s * 1.6, height: s * 0.7), Paint()..color = const Color(0xFF8B6B47));
    // Les blocs, du fond vers l'avant, en relief.
    final blocks = board.blocks.toList()..sort((a, b) => a.$2.compareTo(b.$2));
    for (final (bx, by) in blocks) {
      final x = bx.toDouble(), y = by.toDouble();
      final top = [cell(x - 0.45, y - 0.45, 0.7), cell(x + 0.45, y - 0.45, 0.7), cell(x + 0.45, y + 0.45, 0.7), cell(x - 0.45, y + 0.45, 0.7)];
      final frontFace = [cell(x - 0.45, y + 0.45, 0.7), cell(x + 0.45, y + 0.45, 0.7), cell(x + 0.45, y + 0.45, 0), cell(x - 0.45, y + 0.45, 0)];
      canvas.drawPath(Path()..addPolygon([for (final p in frontFace) pr(p)], true), Paint()..color = const Color(0xFF6E8F4E));
      canvas.drawPath(Path()..addPolygon([for (final p in top) pr(p)], true), Paint()..color = const Color(0xFF8DBF73));
    }
    // La datte, avec son ombre.
    if (!won) {
      final d = pr(cell(date.dx, date.dy, 0));
      canvas.drawOval(Rect.fromCenter(center: d + Offset(0, s * 0.25), width: s * 1.2, height: s * 0.4),
          Paint()..color = Colors.black.withValues(alpha: 0.18));
      paintDate(canvas, d - Offset(0, s * 0.25), s * 0.55);
    } else {
      paintDate(canvas, g - Offset(0, s * 0.35), s * 0.5);
    }
  }

  @override
  bool shouldRepaint(covariant _BoardPainter old) => true;
}
