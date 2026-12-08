import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/game_stats.dart';

import '../../theme.dart';
import '../../widgets/common.dart';
import '../../widgets/journey_map.dart';

/// Les jeux de l'esprit construits (docs/jeux/programme.md).
class GameInfo {
  const GameInfo({
    required this.id,
    required this.title,
    required this.skill,
    required this.route,
    required this.icon,
    required this.color,
    required this.lowerIsBetter,
    required this.recordLabel,
  });

  final String id;
  final String title;
  final String skill;
  final String route;
  final IconData icon;
  final Color color;

  /// Record : le plus petit score (essais) ou le plus grand (dattes).
  final bool lowerIsBetter;
  final String Function(int) recordLabel;
}

final games = <GameInfo>[
  GameInfo(
    id: 'paires',
    title: 'Les paires',
    skill: 'Mémoire',
    route: '/jeux/paires',
    icon: Icons.style_rounded,
    color: const Color(0xFF5B3A9E),
    lowerIsBetter: true,
    recordLabel: (n) => '$n essais',
  ),
  GameInfo(
    id: 'dattes',
    title: 'Attrape les dattes',
    skill: 'Contrôle de soi',
    route: '/jeux/dattes',
    icon: Icons.touch_app_rounded,
    color: const Color(0xFF8A4B00),
    lowerIsBetter: false,
    recordLabel: (n) => '$n dattes',
  ),
  GameInfo(
    id: 'cubes',
    title: 'La tour de cubes',
    skill: 'Nombres et espace',
    route: '/jeux/cubes',
    icon: Icons.view_in_ar_rounded,
    color: const Color(0xFF0F6B63),
    lowerIsBetter: false,
    recordLabel: (n) => '$n tours sur 5',
  ),
  GameInfo(
    id: 'cube',
    title: 'Le cube des formes',
    skill: 'Tourner dans sa tête',
    route: '/jeux/cube',
    icon: Icons.threed_rotation_rounded,
    color: const Color(0xFFB4232A),
    lowerIsBetter: false,
    recordLabel: (n) => '$n cubes sur 5',
  ),
  GameInfo(
    id: 'labyrinthe',
    title: 'Le labyrinthe en relief',
    skill: 'Logique',
    route: '/jeux/labyrinthe',
    icon: Icons.route_rounded,
    color: const Color(0xFF1F6F4A),
    lowerIsBetter: false,
    recordLabel: (n) => '$n labyrinthes sur 3',
  ),
];

/// L'en-tête d'un jeu : retour, titre, compétence et niveau.
class GameHeader extends StatelessWidget {
  const GameHeader({super.key, required this.info, required this.level});

  final GameInfo info;
  final int level;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
      child: Row(
        children: [
          const RoundBackButton(),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(info.title, style: titleStyle(22)),
                Text('${info.skill} · niveau $level', style: bodyStyle(13, weight: FontWeight.w700, color: info.color)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Une ligne du résultat : ce qui a été fait, et si c'est réussi (vert) ou pas encore (orange).
class GameFact {
  const GameFact(this.label, this.value, {this.good});

  final String label;
  final String value;

  /// true : objectif atteint ; false : pas encore ; null : simple information.
  final bool? good;
}

/// La fin d'une partie, très claire pour l'enfant :
/// - gagné : « Gagné ! », des confettis, une étoile qui rebondit ;
/// - pas encore : « Presque ! », un cœur qui bat doucement, et ce qu'il manquait ;
/// puis le détail (objectif et score), le niveau (et combien de victoires avant le suivant),
/// et, depuis le chemin, si la pause-jeu a gagné son étoile.
class GameEnd extends StatefulWidget {
  const GameEnd({
    super.key,
    required this.ok,
    required this.title,
    required this.message,
    required this.facts,
    required this.record,
    required this.change,
    required this.level,
    required this.game,
    required this.onReplay,
    required this.color,
    this.fromPath = false,
  });

  final bool ok;
  final String title;
  final String message;
  final List<GameFact> facts;
  final bool record;
  final int change;

  /// Niveau de la partie jouée, et le jeu (pour dire combien de victoires avant le niveau suivant).
  final int level;
  final String game;

  /// Partie lancée depuis une pause-jeu du chemin : on y retourne ensuite.
  final bool fromPath;
  final VoidCallback onReplay;
  final Color color;

  @override
  State<GameEnd> createState() => _GameEndState();
}

class _GameEndState extends State<GameEnd> with TickerProviderStateMixin {
  late final AnimationController _in =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 650));
  late final AnimationController _fx =
      AnimationController(vsync: this, duration: Duration(milliseconds: widget.ok ? 2200 : 1400));

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.of(context).disableAnimations) {
        _in.value = 1;
        return;
      }
      if (widget.ok) {
        HapticFeedback.heavyImpact();
      } else {
        HapticFeedback.lightImpact();
      }
      _in.forward();
      _fx.forward();
    });
  }

  @override
  void dispose() {
    _in.dispose();
    _fx.dispose();
    super.dispose();
  }

  String? get _levelLine {
    // Sur le chemin, chaque pause-jeu a son niveau : la suivante sera un peu plus difficile.
    if (widget.fromPath) {
      return widget.ok ? null : 'Pas grave : chaque partie t\'entraîne. Rejoue, tu vas y arriver !';
    }
    if (widget.change > 0) return 'Tu passes au niveau ${widget.level + 1} !';
    if (widget.change < 0) return 'On revient au niveau ${widget.level - 1}, plus doux, pour t\'entraîner.';
    if (widget.ok && widget.level < GameStats.maxOf(widget.game)) {
      final left = 3 - gameStats.streakOf(widget.game);
      return 'Encore $left victoire${left > 1 ? 's' : ''} de suite pour passer au niveau ${widget.level + 1}.';
    }
    if (!widget.ok) return 'Pas grave : chaque partie t\'entraîne. Rejoue, tu vas y arriver !';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final ok = widget.ok;
    final accent = ok ? AppColors.green : const Color(0xFFD9822B);
    final levelLine = _levelLine;
    return Stack(
      children: [
        if (ok)
          Positioned.fill(
            child: IgnorePointer(child: CustomPaint(painter: _ConfettiPainter(_fx))),
          ),
        Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: AnimatedBuilder(
              animation: _in,
              builder: (context, child) {
                final t = Curves.easeOutBack.transform(_in.value.clamp(0.0, 1.0));
                return Opacity(
                  opacity: _in.value.clamp(0.0, 1.0),
                  child: Transform.translate(offset: Offset(0, 60 * (1 - t)), child: child),
                );
              },
              child: SoftCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedBuilder(
                      animation: _fx,
                      builder: (context, _) {
                        final v = _fx.value;
                        final scale = ok
                            ? Curves.elasticOut.transform((v * 1.6).clamp(0.0, 1.0)) * 1.0
                            : 1 + 0.08 * math.sin(v * math.pi * 4) * (1 - v);
                        return Transform.scale(
                          scale: scale.clamp(0.0, 1.4),
                          child: Container(
                            width: 92,
                            height: 92,
                            decoration: BoxDecoration(
                              color: (ok ? AppColors.sun : const Color(0xFFFFE3C7)).withValues(alpha: 0.35),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              ok ? (widget.record ? Icons.emoji_events_rounded : Icons.star_rounded) : Icons.favorite_rounded,
                              color: ok ? AppColors.sun : const Color(0xFFE8705F),
                              size: 64,
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                    Text(ok ? 'Gagné !' : 'Presque !', style: titleStyle(30, color: accent)),
                    const SizedBox(height: 2),
                    Text(widget.title, textAlign: TextAlign.center, style: titleStyle(19, color: widget.color)),
                    const SizedBox(height: 12),
                    for (final f in widget.facts) _FactRow(fact: f),
                    const SizedBox(height: 8),
                    Text(widget.message,
                        textAlign: TextAlign.center, style: bodyStyle(15, weight: FontWeight.w600, height: 1.4)),
                    if (widget.record) ...[
                      const SizedBox(height: 8),
                      Text('Nouveau record !', style: titleStyle(18, color: AppColors.sunInk)),
                    ],
                    if (levelLine != null) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: widget.color.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(widget.change > 0 ? Icons.trending_up_rounded : Icons.flag_rounded,
                                color: widget.color, size: 22),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(levelLine,
                                  style: bodyStyle(14, weight: FontWeight.w800, color: widget.color)),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (widget.fromPath) ...[
                      const SizedBox(height: 10),
                      Text(
                        ok
                            ? 'Pause-jeu réussie : une étoile brille sur ton chemin !'
                            : 'Ta pause-jeu compte quand même. Rejoue si tu veux gagner l\'étoile.',
                        textAlign: TextAlign.center,
                        style: bodyStyle(14, weight: FontWeight.w800, color: ok ? AppColors.sunInk : AppColors.muted),
                      ),
                    ],
                    const SizedBox(height: 16),
                    if (widget.fromPath) ...[
                      PillButton(
                          label: 'Continuer mon chemin', onPressed: () => backToPath(context), background: widget.color),
                      const SizedBox(height: 6),
                      TextButton(
                        onPressed: widget.onReplay,
                        child: Text('Rejouer', style: bodyStyle(15, weight: FontWeight.w800, color: widget.color)),
                      ),
                    ] else ...[
                      PillButton(label: 'Rejouer', onPressed: widget.onReplay, background: widget.color),
                      const SizedBox(height: 6),
                      TextButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        child: Text('Revenir',
                            style: bodyStyle(15, weight: FontWeight.w800, color: widget.color)),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FactRow extends StatelessWidget {
  const _FactRow({required this.fact});

  final GameFact fact;

  @override
  Widget build(BuildContext context) {
    final good = fact.good;
    final color = good == null ? AppColors.muted : (good ? AppColors.green : const Color(0xFFD9822B));
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Icon(
            good == null ? Icons.info_outline_rounded : (good ? Icons.check_circle_rounded : Icons.radio_button_unchecked),
            color: color,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(fact.label, style: bodyStyle(14, weight: FontWeight.w700))),
          Text(fact.value, style: bodyStyle(14, weight: FontWeight.w800, color: color)),
        ],
      ),
    );
  }
}

/// Des confettis qui tombent quand l'enfant gagne.
class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.t) : super(repaint: t);

  final Animation<double> t;
  static const _colors = [Color(0xFFF4C542), Color(0xFF3FA36B), Color(0xFF5B9BD5), Color(0xFFE8705F), Color(0xFF8E6CC9)];

  @override
  void paint(Canvas canvas, Size size) {
    final v = t.value;
    if (v <= 0 || v >= 1) return;
    final rnd = math.Random(7);
    for (var i = 0; i < 46; i++) {
      final x0 = rnd.nextDouble() * size.width;
      final delay = rnd.nextDouble() * 0.3;
      final k = ((v - delay) / 0.7).clamp(0.0, 1.0);
      if (k <= 0) continue;
      final y = -20 + k * (size.height * 0.9) * (0.6 + rnd.nextDouble() * 0.5);
      final x = x0 + math.sin(k * 8 + i) * 18;
      final paint = Paint()..color = _colors[i % _colors.length].withValues(alpha: 1 - k * 0.6);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(k * 9 + i);
      canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-5, -3, 10, 6), const Radius.circular(2)), paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter old) => false;
}
