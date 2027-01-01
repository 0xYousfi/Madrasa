import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/game_stats.dart';

import '../../theme.dart';
import '../../widgets/common.dart';
import '../../widgets/journey_map.dart';
import '../../widgets/tresors_ui.dart' show TresorsObserver, tresorsMomentCalme;

part 'game_confetti.dart';
part 'game_fin.dart';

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
  GameInfo(
    id: 'lanterne',
    title: 'Les pièces de la lanterne',
    skill: 'Vision dans l\'espace',
    route: '/jeux/lanterne',
    icon: Icons.extension_rounded,
    color: const Color(0xFF8A5A00),
    lowerIsBetter: true,
    recordLabel: (n) => n == 0 ? 'sans faute' : '$n pièces mal placées',
  ),
  GameInfo(
    id: 'echo',
    title: 'L\'écho des lettres',
    skill: 'Mémoire des sons',
    route: '/jeux/echo',
    icon: Icons.hearing_rounded,
    color: const Color(0xFF0F6B63),
    lowerIsBetter: false,
    recordLabel: (n) => '$n échos sur 4',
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
      tresorsMomentCalme();   // un trésor gagné s'annonce sur l'écran de fin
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
    TresorsObserver.calme = false;   // « Rejouer » : la partie recommence, on n'annonce plus
    _in.dispose();
    _fx.dispose();
    super.dispose();
  }

  String? get _levelLine {
    // Sur le chemin, chaque pause-jeu a son niveau fixe.
    if (widget.fromPath) return null;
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
    final c = widget.color;
    final levelLine = _levelLine;
    // Maquette 22 : la tuile du jeu en grand, l'étoile qui s'y pose ; une phrase ; le chiffre
    // qui compte, en une pastille ; les boutons en bas.
    final principal = widget.fromPath && ok ? 'Bravo : une étoile brille sur ton chemin !' : widget.title;
    return Stack(
      children: [
        if (ok) Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _ConfettiPainter(_fx)))),
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _in,
            builder: (context, child) {
              final t = Curves.easeOutBack.transform(_in.value.clamp(0.0, 1.0));
              return Opacity(
                opacity: _in.value.clamp(0.0, 1.0),
                child: Transform.translate(offset: Offset(0, 40 * (1 - t)), child: child),
              );
            },
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
              child: Column(
                children: [
                  Text(ok ? 'Gagné !' : 'Presque !', style: titleStyle(34, color: ok ? Color.lerp(c, Colors.black, 0.2)! : const Color(0xFFD9822B))),
                  const SizedBox(height: 18),
                  // La tuile du jeu, et l'étoile (ou le cœur) qui rebondit dessus.
                  SizedBox(
                    width: 190,
                    height: 190,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(54),
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color.lerp(c, Colors.white, 0.88)!, Color.lerp(c, Colors.white, 0.7)!],
                            ),
                            border: Border.all(color: Colors.white, width: 6),
                            boxShadow: [BoxShadow(color: Color.lerp(c, Colors.white, 0.5)!, offset: const Offset(0, 10))],
                          ),
                          alignment: Alignment.center,
                          child: Icon(widget.record ? Icons.emoji_events_rounded : Icons.extension_rounded, color: c, size: 86),
                        ),
                        Positioned(
                          top: -26,
                          right: -24,
                          child: AnimatedBuilder(
                            animation: _fx,
                            builder: (context, _) {
                              final v = _fx.value;
                              final scale = ok
                                  ? Curves.elasticOut.transform((v * 1.6).clamp(0.0, 1.0))
                                  : 1 + 0.08 * math.sin(v * math.pi * 4) * (1 - v);
                              return Transform.scale(
                                scale: scale.clamp(0.0, 1.4),
                                child: Icon(ok ? Icons.star_rounded : Icons.favorite_rounded,
                                    size: 76,
                                    color: ok ? const Color(0xFFFFD25A) : const Color(0xFFE8705F),
                                    shadows: const [Shadow(color: Color(0x55000000), offset: Offset(0, 3), blurRadius: 2)]),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 26),
                  Text(principal, textAlign: TextAlign.center, style: bodyStyle(20, weight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  Text(widget.message,
                      textAlign: TextAlign.center, style: bodyStyle(16, weight: FontWeight.w700, color: c, height: 1.35)),
                  if (widget.record) ...[
                    const SizedBox(height: 8),
                    Text('Nouveau record !', style: titleStyle(18, color: AppColors.sunInk)),
                  ],
                  if (widget.facts.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    // Le chiffre qui compte, en une pastille ; le reste du détail pour les parents.
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [BoxShadow(color: Color.lerp(c, Colors.white, 0.75)!, offset: const Offset(0, 4))],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(widget.facts.first.good == false ? Icons.radio_button_unchecked : Icons.check_circle_rounded,
                              color: widget.facts.first.good == false ? const Color(0xFFD9822B) : AppColors.green),
                          const SizedBox(width: 8),
                          Flexible(child: Text(widget.facts.first.label, style: bodyStyle(15, weight: FontWeight.w700))),
                          const SizedBox(width: 8),
                          Text(widget.facts.first.value, style: titleStyle(20, color: c)),
                        ],
                      ),
                    ),
                  ],
                  if (levelLine != null) ...[
                    const SizedBox(height: 14),
                    Text(levelLine,
                        textAlign: TextAlign.center, style: bodyStyle(14, weight: FontWeight.w800, color: AppColors.muted)),
                  ],
                  if (widget.fromPath && !ok) ...[
                    const SizedBox(height: 8),
                    Text('Gagne cette partie pour continuer ton chemin.',
                        textAlign: TextAlign.center, style: bodyStyle(14, weight: FontWeight.w700, color: AppColors.muted)),
                  ],
                  if (widget.facts.length > 1)
                    Theme(
                      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                      child: ExpansionTile(
                        title: Text('Le détail, pour les parents', style: bodyStyle(13, weight: FontWeight.w700, color: AppColors.muted)),
                        children: [for (final f in widget.facts) _FactRow(fact: f)],
                      ),
                    ),
                  const SizedBox(height: 22),
                  if (widget.fromPath && ok) ...[
                    SizedBox(width: double.infinity, child: PillButton(label: 'Continuer mon chemin', height: 62, onPressed: () => backToPath(context))),
                    const SizedBox(height: 10),
                    _Secondaire(label: 'Rejouer', color: c, onTap: widget.onReplay),
                  ] else if (widget.fromPath) ...[
                    SizedBox(width: double.infinity, child: PillButton(label: 'Rejouer', height: 62, onPressed: widget.onReplay, background: c)),
                    const SizedBox(height: 10),
                    _Secondaire(label: 'Revenir au chemin', color: c, onTap: () => backToPath(context)),
                  ] else ...[
                    SizedBox(width: double.infinity, child: PillButton(label: 'Rejouer', height: 62, onPressed: widget.onReplay, background: c)),
                    const SizedBox(height: 10),
                    _Secondaire(label: 'Revenir', color: c, onTap: () => Navigator.of(context).maybePop()),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
