import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/journey.dart';
import '../models/profiles.dart';
import '../models/progress.dart';
import '../models/tree_stats.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/growing_tree.dart';
import '../widgets/narrator.dart';

/// « Mon arbre » (maquette 19, revue par le Designer et le Pédagogue).
///
/// Aucun texte dans l'arbre. En haut, comment l'arbre grandit (graine, pousse, arbuste, jeune
/// arbre, grand arbre) : l'enfant voit où il en est et ce qui vient. Les feuilles gagnées depuis
/// la dernière visite poussent sous ses yeux. En bas, chaque compteur dit ce qu'il compte :
/// une feuille = une leçon finie, une fleur = une mission validée, un fruit = un univers fini ;
/// le haut-parleur le dit à voix haute. Un peu de vie autour (papillons, une feuille qui tombe),
/// rien si « réduire les animations » est activé.
class TreeScreen extends StatelessWidget {
  const TreeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFD7ECFA), Color(0xFFEAF5E1)],
            stops: [0, 0.55],
          ),
        ),
        child: CustomPaint(
          painter: const _Collines(),
          child: SafeArea(
            child: FutureBuilder<List<Level>>(
              future: JourneyRepository.levels(),
              builder: (context, snap) {
                final levels = snap.data;
                if (levels == null) {
                  return const Center(child: CircularProgressIndicator(color: AppColors.green));
                }
                return ListenableBuilder(
                  listenable: Listenable.merge([profileStore, progressStore]),
                  builder: (context, _) {
                    final stats = TreeStats.of(levels, progressStore.done);
                    // Les feuilles gagnées depuis la dernière visite poussent sous ses yeux.
                    final seen = progressStore.treeSeen ?? 0;
                    if (seen != stats.leaves) {
                      WidgetsBinding.instance.addPostFrameCallback((_) => progressStore.setTreeSeen(stats.leaves));
                    }
                    final explication = 'Ton arbre est ${stats.stageName.toLowerCase()}. '
                        'Chaque feuille, c\'est une leçon finie : tu en as ${stats.leaves}. '
                        'Chaque fleur, c\'est une mission validée par Papa ou Maman : ${stats.flowers}. '
                        'Chaque fruit, c\'est un univers fini : ${stats.fruits}.';
                    return Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                          child: Row(
                            children: [
                              const RoundBackButton(),
                              const SizedBox(width: 12),
                              Expanded(child: Text('Mon arbre', style: titleStyle(26))),
                              ListenButton(text: explication, rond: AppColors.green, label: 'Écouter ce que veut dire mon arbre'),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 22),
                          child: _Etapes(stage: stats.stage),
                        ),
                        Expanded(
                          child: Stack(
                            children: [
                              Align(
                                alignment: Alignment.bottomCenter,
                                child: LayoutBuilder(
                                  builder: (context, box) {
                                    final cote = math.min(box.maxWidth, box.maxHeight).clamp(200.0, 380.0);
                                    // Un petit arbre est dessiné plus grand, pour remplir le ciel.
                                    final zoom = const [1.6, 1.8, 1.35, 1.12, 1.0][stats.stage.clamp(0, 4)];
                                    return Transform.scale(
                                      scale: zoom,
                                      alignment: Alignment.bottomCenter,
                                      child: GrowingTree(
                                          stats: stats, size: Size(cote, cote), animated: true, seenLeaves: seen),
                                    );
                                  },
                                ),
                              ),
                              if (!MediaQuery.of(context).disableAnimations)
                                const Positioned.fill(child: IgnorePointer(child: _Vie())),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                          child: Row(
                            children: [
                              _Compteur(
                                  n: stats.leaves,
                                  mot: 'leçon${stats.leaves > 1 ? 's' : ''} finie${stats.leaves > 1 ? 's' : ''}',
                                  icone: Icons.eco_rounded,
                                  couleur: AppColors.green,
                                  ombre: const Color(0xFFCFE3D3)),
                              const SizedBox(width: 10),
                              _Compteur(
                                  n: stats.flowers,
                                  mot: 'mission${stats.flowers > 1 ? 's' : ''} validée${stats.flowers > 1 ? 's' : ''}',
                                  icone: Icons.local_florist_rounded,
                                  couleur: const Color(0xFFB4232A),
                                  ombre: const Color(0xFFF3D7DE)),
                              const SizedBox(width: 10),
                              _Compteur(
                                  n: stats.fruits,
                                  mot: 'univers fini${stats.fruits > 1 ? 's' : ''}',
                                  icone: Icons.circle,
                                  couleur: const Color(0xFF9A4A0B),
                                  ombre: const Color(0xFFF3E1C2)),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                          child: SizedBox(
                            width: double.infinity,
                            child: PillButton(
                                label: 'Continuer mon chemin', height: 62, onPressed: () => Navigator.of(context).maybePop()),
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Comment l'arbre grandit : un rond par étape, l'étape d'aujourd'hui entourée et nommée.
class _Etapes extends StatelessWidget {
  const _Etapes({required this.stage});

  final int stage;

  static const _icones = [Icons.circle, Icons.spa_rounded, Icons.park_rounded, Icons.forest_rounded, Icons.nature_rounded];

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Ton arbre : ${TreeStats.stageNames[stage]}',
      child: ExcludeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var k = 0; k < 5; k++) ...[
              Column(
                children: [
                  Container(
                    width: k == stage ? 48 : 36,
                    height: k == stage ? 48 : 36,
                    decoration: BoxDecoration(
                      color: k <= stage ? Colors.white : Colors.white.withValues(alpha: 0.45),
                      shape: BoxShape.circle,
                      border: k == stage ? Border.all(color: AppColors.green, width: 3) : null,
                    ),
                    child: Icon(_icones[k],
                        size: k == 0 ? 12 : (k == stage ? 26 : 20),
                        color: k <= stage
                            ? (k == 0 ? const Color(0xFF8A5A2C) : const Color(0xFF3E9140))
                            : const Color(0xFFA9C4B0)),
                  ),
                  if (k == stage)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(TreeStats.stageNames[k].replaceFirst(RegExp(r'^(Une|Un) '), ''),
                          style: bodyStyle(12, weight: FontWeight.w800, color: AppColors.green)),
                    ),
                ],
              ),
              if (k < 4)
                Expanded(
                  child: Container(
                    height: 4,
                    margin: EdgeInsets.only(top: k == stage || k + 1 == stage ? 22 : 16),
                    decoration: BoxDecoration(
                      color: k < stage ? AppColors.green : Colors.white.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Compteur extends StatelessWidget {
  const _Compteur({required this.n, required this.mot, required this.icone, required this.couleur, required this.ombre});

  final int n;
  final String mot;
  final IconData icone;
  final Color couleur;
  final Color ombre;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 82,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: ombre, offset: const Offset(0, 4))],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icone, size: icone == Icons.circle ? 18 : 22, color: couleur),
                const SizedBox(width: 6),
                Text('$n', style: titleStyle(26, color: couleur)),
              ],
            ),
            Text(mot, textAlign: TextAlign.center, style: bodyStyle(12, weight: FontWeight.w800, color: couleur)),
          ],
        ),
      ),
    );
  }
}

/// Les collines du jardin, en bas de l'écran.
class _Collines extends CustomPainter {
  const _Collines();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    for (final (y, c) in [
      (h * 0.62, const Color(0xFFDDEFC8)),
      (h * 0.76, const Color(0xFFB5DE98)),
      (h * 0.9, const Color(0xFF8ECB6E)),
    ]) {
      canvas.drawPath(
          Path()
            ..moveTo(0, y)
            ..quadraticBezierTo(w * 0.3, y - 50, w * 0.55, y - 10)
            ..quadraticBezierTo(w * 0.8, y + 20, w, y - 20)
            ..lineTo(w, h)
            ..lineTo(0, h)
            ..close(),
          Paint()..color = c);
    }
  }

  @override
  bool shouldRepaint(covariant _Collines old) => false;
}

/// Un peu de vie autour de l'arbre : deux papillons, une feuille qui tombe. Une seule horloge, lente.
class _Vie extends StatefulWidget {
  const _Vie();

  @override
  State<_Vie> createState() => _VieState();
}

class _VieState extends State<_Vie> with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(vsync: this, duration: const Duration(seconds: 12))..repeat();

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(child: CustomPaint(painter: _ViePainter(_t)));
}

class _ViePainter extends CustomPainter {
  _ViePainter(this.t) : super(repaint: t);

  final Animation<double> t;

  void _papillon(Canvas canvas, Offset o, double battement, Color a, Color b) {
    final k = 0.55 + 0.45 * battement.abs();
    canvas.drawOval(Rect.fromCenter(center: o + Offset(-6 * k, 0), width: 12 * k, height: 10), Paint()..color = a);
    canvas.drawOval(Rect.fromCenter(center: o + Offset(6 * k, 0), width: 12 * k, height: 10), Paint()..color = b);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: 2.4, height: 12), const Radius.circular(1)),
        Paint()..color = const Color(0xFF5A3A00));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final v = t.value;
    final w = size.width, h = size.height;
    final a = v * 2 * math.pi;
    _papillon(canvas, Offset(w * 0.12 + 30 * math.sin(a), h * 0.72 + 14 * math.sin(a * 2)), math.sin(a * 18),
        const Color(0xFFF7A072), const Color(0xFFFFD25A));
    _papillon(canvas, Offset(w * 0.86 - 24 * math.sin(a + 1), h * 0.22 + 12 * math.cos(a * 2)), math.sin(a * 16 + 1),
        const Color(0xFFB99BE0), const Color(0xFF9ED9C0));
    // Une feuille qui tombe en se balançant.
    final f = (v * 1.6) % 1.0;
    if (f < 0.85) {
      final p = f / 0.85;
      final o = Offset(w * 0.68 + 20 * math.sin(p * 9), h * 0.3 + p * h * 0.6);
      final alpha = p < 0.1 ? p * 10 : (p > 0.85 ? (1 - p) / 0.15 : 1.0);
      canvas.save();
      canvas.translate(o.dx, o.dy);
      canvas.rotate(math.sin(p * 7) * 0.9);
      canvas.drawPath(
          Path()
            ..moveTo(0, -6)
            ..quadraticBezierTo(6, 0, 0, 6)
            ..quadraticBezierTo(-6, 0, 0, -6),
          Paint()..color = const Color(0xFF3E8E3A).withValues(alpha: alpha.clamp(0.0, 1.0)));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ViePainter old) => false;
}
