import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/game_stats.dart';
import '../../models/progress.dart';
import '../../theme.dart';
import '../../widgets/three_d.dart';
import 'game_common.dart';

/// La tour de cubes (docs/jeux/cubes.md) : compter des cubes en 3D, même ceux qu'on ne voit
/// pas tout de suite. Nombres et vision dans l'espace ; on apprend aussi les chiffres arabes.
class TowerGameScreen extends StatefulWidget {
  const TowerGameScreen({super.key});

  @override
  State<TowerGameScreen> createState() => _TowerGameScreenState();
}

/// Niveaux : nombre de cubes, largeur et profondeur du socle, hauteur maximale, choix proposés.
const _levels = <int, ({int min, int max, int w, int d, int h, int choices})>{
  1: (min: 3, max: 4, w: 4, d: 1, h: 1, choices: 3),
  2: (min: 4, max: 6, w: 2, d: 2, h: 2, choices: 3),
  3: (min: 6, max: 8, w: 3, d: 2, h: 2, choices: 3),
  4: (min: 7, max: 10, w: 3, d: 3, h: 3, choices: 4),
  5: (min: 9, max: 13, w: 3, d: 3, h: 3, choices: 4),
  6: (min: 11, max: 15, w: 3, d: 3, h: 4, choices: 4),
  7: (min: 13, max: 17, w: 4, d: 3, h: 4, choices: 5),
  8: (min: 15, max: 20, w: 4, d: 4, h: 4, choices: 5),
  9: (min: 17, max: 22, w: 4, d: 4, h: 4, choices: 5),
  10: (min: 19, max: 25, w: 4, d: 4, h: 5, choices: 5),
  11: (min: 22, max: 28, w: 4, d: 4, h: 5, choices: 5),
  12: (min: 25, max: 32, w: 5, d: 4, h: 5, choices: 5),
};

const _rounds = 5;
const _arabicDigits = '٠١٢٣٤٥٦٧٨٩';
String arabicNumber(int n) => n.toString().split('').map((c) => _arabicDigits[int.parse(c)]).join();

class _TowerGameScreenState extends State<TowerGameScreen> with SingleTickerProviderStateMixin {
  static const _id = 'cubes';
  late int _level;
  int _round = 0;
  int _good = 0;
  List<(int, int, int)> _cubes = [];
  List<int> _choices = [];
  int? _picked;
  double _yaw = 0.6;
  late final AnimationController _spin =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2400));
  double _spinFrom = 0;
  ({int level, bool record, int change})? _result;
  bool _ok = false;
  String? _pause;
  final _rnd = math.Random();

  GameInfo get info => games.firstWhere((g) => g.id == _id);

  @override
  void initState() {
    super.initState();
    _spin.addListener(() => setState(() => _yaw = _spinFrom + 2 * math.pi * Curves.easeInOut.transform(_spin.value)));
  }

  bool _ready = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    _ready = true;
    // La pause-jeu du chemin fixe le niveau : on prépare la partie une fois qu'on la connaît.
    final arg = ModalRoute.of(context)?.settings.arguments;
    if (arg is String) _pause = arg;
    _newGame();
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  void _newGame() {
    _level = gameStats.levelFor(_id, _pause);
    _round = 0;
    _good = 0;
    _result = null;
    _newTower();
  }

  /// Une tour : des colonnes posées sur le socle, sans cube en l'air.
  void _newTower() {
    final cfg = _levels[_level]!;
    final n = cfg.min + _rnd.nextInt(cfg.max - cfg.min + 1);
    final heights = <(int, int), int>{};
    var placed = 0;
    while (placed < n) {
      final x = _rnd.nextInt(cfg.w), z = _rnd.nextInt(cfg.d);
      final h = heights[(x, z)] ?? 0;
      if (h >= cfg.h) continue;
      // Un cube ne se pose en hauteur que sur un autre cube (on le voit en tournant la tour).
      heights[(x, z)] = h + 1;
      placed++;
    }
    _cubes = [
      for (final e in heights.entries)
        for (var y = 0; y < e.value; y++) (e.key.$1, y, e.key.$2),
    ];
    final answer = _cubes.length;
    final options = <int>{answer};
    final deltas = [-1, 1, 2, -2, 3]..shuffle(_rnd);
    for (final dlt in deltas) {
      if (options.length >= cfg.choices) break;
      if (answer + dlt >= 1) options.add(answer + dlt);
    }
    _choices = options.toList()..sort();
    _picked = null;
    _yaw = 0.6;
  }

  void _answer(int value) {
    if (_picked != null) return;
    final right = value == _cubes.length;
    setState(() {
      _picked = value;
      if (right) _good++;
    });
    if (right) {
      HapticFeedback.mediumImpact();
    } else {
      // On fait faire un tour complet à la tour, pour voir les cubes cachés.
      _spinFrom = _yaw;
      _spin.forward(from: 0);
    }
  }

  void _next() {
    if (_round + 1 >= _rounds) {
      _ok = _good >= 4;
      if (_pause != null) progressStore.markPause(_pause!, ok: _ok);
      final r = gameStats.recordGame(_id, level: _level, ok: _ok, score: _good, pause: _pause);
      setState(() => _result = r);
      return;
    }
    setState(() {
      _round++;
      _newTower();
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
                      title: '$_good tours bien comptées sur $_rounds',
                      facts: [
                        GameFact('Bonnes réponses', '$_good / $_rounds', good: _ok),
                        const GameFact('Pour gagner', '4 bonnes réponses'),
                      ],
                      level: _level,
                      game: _id,
                      message: _ok
                          ? 'Bravo, tu as l\'œil : même les cubes cachés, tu les as trouvés.'
                          : 'Pense aux cubes cachés : tourne la tour avec ton doigt avant de répondre.',
                      record: r.record,
                      change: r.change,
                      onReplay: () => setState(_newGame),
                      color: info.color,
                      fromPath: _pause != null,
                    )
                  : Column(
                      children: [
                        Text('Tour ${_round + 1} sur $_rounds', style: bodyStyle(14, weight: FontWeight.w800, color: AppColors.muted)),
                        Text('Combien de cubes ?', style: titleStyle(24, color: info.color)),
                        Text('Tourne la tour avec ton doigt.', style: bodyStyle(13, weight: FontWeight.w600, color: AppColors.muted)),
                        Expanded(
                          child: GestureDetector(
                            onHorizontalDragUpdate: (d) {
                              if (_spin.isAnimating) return;
                              setState(() => _yaw += d.delta.dx * 0.012);
                            },
                            child: CustomPaint(
                              size: Size.infinite,
                              painter: _TowerPainter(_cubes, _yaw, _levels[_level]!, info.color),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                          child: Row(
                            children: [
                              for (final c in _choices)
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.all(5),
                                    child: _NumberButton(
                                      value: c,
                                      state: _picked == null
                                          ? 0
                                          : (c == _cubes.length ? 1 : (c == _picked ? -1 : 0)),
                                      color: info.color,
                                      onTap: () => _answer(c),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 64,
                          child: _picked == null
                              ? null
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        _picked == _cubes.length
                                            ? 'Oui ! ${_cubes.length} cubes.'
                                            : 'Il y en a ${_cubes.length} : regarde la tour tourner.',
                                        textAlign: TextAlign.center,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: bodyStyle(15, weight: FontWeight.w800),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    FilledButton(
                                      onPressed: _spin.isAnimating ? null : _next,
                                      style: FilledButton.styleFrom(backgroundColor: info.color, shape: const StadiumBorder()),
                                      child: const Text('Suivant'),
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

/// Un bouton-réponse : le chiffre, et en dessous le même en chiffres arabes.
class _NumberButton extends StatelessWidget {
  const _NumberButton({required this.value, required this.state, required this.color, required this.onTap});

  final int value;

  /// 0 : neutre ; 1 : la bonne réponse ; -1 : la réponse choisie, à revoir.
  final int state;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = switch (state) { 1 => AppColors.goodBg, -1 => AppColors.sunBg, _ => Colors.white };
    final border = switch (state) { 1 => AppColors.green, -1 => const Color(0xFFE0A23C), _ => AppColors.line };
    return Material(
      color: bg,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: border, width: 2)),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: [
              Text('$value', style: titleStyle(30, color: color)),
              Text(arabicNumber(value), style: titleStyle(20, color: AppColors.muted)),
            ],
          ),
        ),
      ),
    );
  }
}

class _TowerPainter extends CustomPainter {
  _TowerPainter(this.cubes, this.yaw, this.cfg, this.color);

  final List<(int, int, int)> cubes;
  final double yaw;
  final ({int min, int max, int w, int d, int h, int choices}) cfg;
  final Color color;

  static const _corners = [
    V3(-0.5, -0.5, -0.5), V3(0.5, -0.5, -0.5), V3(0.5, 0.5, -0.5), V3(-0.5, 0.5, -0.5),
    V3(-0.5, -0.5, 0.5), V3(0.5, -0.5, 0.5), V3(0.5, 0.5, 0.5), V3(-0.5, 0.5, 0.5),
  ];

  /// Les 6 faces : leurs coins, leur normale, et leur lumière.
  static const _faces = [
    ([0, 1, 2, 3], V3(0, 0, -1), 0.0),   // devant
    ([5, 4, 7, 6], V3(0, 0, 1), -0.25),  // derrière
    ([1, 5, 6, 2], V3(1, 0, 0), -0.15),  // droite
    ([4, 0, 3, 7], V3(-1, 0, 0), -0.1),  // gauche
    ([3, 2, 6, 7], V3(0, 1, 0), 0.25),   // dessus
    ([4, 5, 1, 0], V3(0, -1, 0), -0.35), // dessous
  ];

  V3 _view(V3 p) => p.rotY(yaw).rotX(-0.5);

  @override
  void paint(Canvas canvas, Size size) {
    final cam = Camera3(center: Offset(size.width / 2, size.height * 0.62), scale: math.min(size.width, size.height) / (3.2 + math.max(cfg.h, math.max(cfg.w, cfg.d))));
    final off = V3((cfg.w - 1) / 2, 0, (cfg.d - 1) / 2);
    // Le socle.
    final base = [
      V3(-cfg.w / 2 - 0.3, -0.5, -cfg.d / 2 - 0.3), V3(cfg.w / 2 + 0.3, -0.5, -cfg.d / 2 - 0.3),
      V3(cfg.w / 2 + 0.3, -0.5, cfg.d / 2 + 0.3), V3(-cfg.w / 2 - 0.3, -0.5, cfg.d / 2 + 0.3),
    ];
    final bp = Path()..addPolygon([for (final p in base) cam.project(_view(p))], true);
    canvas.drawPath(bp, Paint()..color = const Color(0xFFE6DCC8));
    canvas.drawPath(bp, Paint()
      ..color = const Color(0xFFCDBF9F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2);
    // Les cubes, du plus loin au plus proche.
    final placed = [
      for (final (x, y, z) in cubes) V3(x - off.x, y.toDouble(), z - off.z),
    ]..sort((a, b) => _view(b).z.compareTo(_view(a).z));
    for (final c in placed) {
      for (final (idx, normal, light) in _faces) {
        final n = _view(normal);
        if (n.z >= -0.02) continue;   // face tournée vers le fond : cachée
        final pts = [for (final i in idx) cam.project(_view(c + _corners[i]))];
        final path = Path()..addPolygon(pts, true);
        canvas.drawPath(path, Paint()..color = shade(color, 0.35 + light));
        canvas.drawPath(path, Paint()
          ..color = shade(color, -0.3)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..strokeJoin = StrokeJoin.round);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TowerPainter old) => true;
}
