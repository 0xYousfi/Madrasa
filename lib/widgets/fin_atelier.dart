import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';
import 'common.dart';
import 'question_choix.dart' show arabeGrand;

/// La fin d'un atelier d'arabe (maquette 7).
///
/// Réussi : des confettis tombent, trois étoiles (l'effort, jamais la vitesse), les lettres
/// apprises en grand, et ce que l'enfant a fait, en icônes. Pas encore : « Presque ! »,
/// on recommence avec d'autres exercices, sans reproche.
class FinAtelier extends StatelessWidget {
  const FinAtelier({
    super.key,
    required this.reussi,
    required this.etoiles,
    required this.appris,
    required this.justes,
    required this.ecrits,
    required this.dits,
    required this.onContinuer,
    required this.onRecommencer,
  });

  final bool reussi;

  /// 1 à 3.
  final int etoiles;

  /// Les lettres (ou le titre de l'atelier) à montrer en grand.
  final String appris;
  final int justes;
  final int ecrits;
  final int dits;
  final VoidCallback onContinuer;
  final VoidCallback onRecommencer;

  @override
  Widget build(BuildContext context) {
    final reduit = MediaQuery.of(context).disableAnimations;
    const brun = Color(0xFF9A4A0B);
    return Stack(
      children: [
        if (reussi && !reduit) const Positioned.fill(child: IgnorePointer(child: _Confettis())),
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 28, 22, 22),
          child: Column(
            children: [
              Text(reussi ? 'Atelier réussi !' : 'Presque !', textAlign: TextAlign.center, style: titleStyle(32, color: brun)),
              const SizedBox(height: 18),
              if (reussi)
                Semantics(
                  label: '$etoiles étoile${etoiles > 1 ? 's' : ''} sur 3',
                  child: ExcludeSemantics(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (var i = 0; i < 3; i++)
                          _Etoile(allumee: i < etoiles, taille: i == 1 ? 84 : 64, retard: i * 220, reduit: reduit),
                      ],
                    ),
                  ),
                )
              else
                const Icon(Icons.refresh_rounded, color: AppColors.sunInk, size: 64),
              const SizedBox(height: 18),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFF0E2D0), width: 3),
                ),
                child: Column(
                  children: [
                    Text(reussi ? 'Tu connais maintenant' : 'On recommence, avec d\'autres exercices ?',
                        textAlign: TextAlign.center,
                        style: bodyStyle(14, weight: FontWeight.w800, color: AppColors.sunInk)),
                    if (reussi)
                      Text(appris,
                          textAlign: TextAlign.center,
                          textDirection: RegExp(r'[؀-ۿ]').hasMatch(appris) ? TextDirection.rtl : null,
                          style: RegExp(r'[؀-ۿ]').hasMatch(appris) ? arabeGrand(64) : titleStyle(24)),
                  ],
                ),
              ),
              if (reussi) ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    _Fait(n: justes, mot: justes > 1 ? 'bonnes réponses' : 'bonne réponse', icone: Icons.check_circle_rounded,
                        fond: const Color(0xFFE3F4E8), encre: AppColors.green),
                    const SizedBox(width: 10),
                    _Fait(n: ecrits, mot: ecrits > 1 ? 'lettres écrites' : 'lettre écrite', icone: Icons.draw_rounded,
                        fond: const Color(0xFFFFF1D6), encre: AppColors.sunInk),
                    const SizedBox(width: 10),
                    _Fait(n: dits, mot: dits > 1 ? 'mots dits' : 'mot dit', icone: Icons.mic_rounded,
                        fond: const Color(0xFFEFE6FF), encre: const Color(0xFF5B3A9E)),
                  ],
                ),
              ],
              const Spacer(),
              if (reussi)
                PillButton(label: 'Continuer mon chemin', height: 60, onPressed: onContinuer)
              else ...[
                PillButton(label: 'Recommencer', height: 60, background: brun, onPressed: onRecommencer),
                const SizedBox(height: 8),
                TextButton(onPressed: onContinuer, child: Text('Plus tard', style: bodyStyle(16, color: AppColors.muted))),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Fait extends StatelessWidget {
  const _Fait({required this.n, required this.mot, required this.icone, required this.fond, required this.encre});

  final int n;
  final String mot;
  final IconData icone;
  final Color fond;
  final Color encre;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          height: 104,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          decoration: BoxDecoration(color: fond, borderRadius: BorderRadius.circular(20)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icone, size: 18, color: encre),
                  const SizedBox(width: 4),
                  Text('$n', style: titleStyle(24, color: encre)),
                ],
              ),
              const SizedBox(height: 4),
              Text(mot, textAlign: TextAlign.center, style: bodyStyle(12, weight: FontWeight.w800, color: encre, height: 1.15)),
            ],
          ),
        ),
      );
}

/// Une étoile qui apparaît avec un petit « pop ».
class _Etoile extends StatelessWidget {
  const _Etoile({required this.allumee, required this.taille, required this.retard, required this.reduit});

  final bool allumee;
  final double taille;
  final int retard;
  final bool reduit;

  @override
  Widget build(BuildContext context) {
    final etoile = Stack(
      alignment: Alignment.center,
      children: [
        Icon(Icons.star_rounded, size: taille + 6, color: allumee ? const Color(0xFFB07A10) : const Color(0xFFE6D6BC)),
        Icon(Icons.star_rounded, size: taille, color: allumee ? const Color(0xFFF5A524) : const Color(0xFFF3E6D2)),
      ],
    );
    if (reduit || !allumee) return etoile;
    final total = 500 + retard;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      builder: (context, t, child) {
        final p = ((t * total - retard) / 500).clamp(0.0, 1.0);
        final k = p < 0.7 ? 1.15 * p / 0.7 : 1.15 - 0.15 * (p - 0.7) / 0.3;
        return Transform.scale(scale: k, child: child);
      },
      child: etoile,
    );
  }
}

/// Des confettis qui tombent une fois, doucement.
class _Confettis extends StatelessWidget {
  const _Confettis();

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 3200),
        builder: (context, t, _) => CustomPaint(painter: _ConfettisPainter(t)),
      );
}

class _ConfettisPainter extends CustomPainter {
  _ConfettisPainter(this.t);

  final double t;

  static const _couleurs = [Color(0xFFF5A524), Color(0xFF2E8B57), Color(0xFF9A4A0B), Color(0xFF7CC46A), Color(0xFFFFD25A)];

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    for (var i = 0; i < 28; i++) {
      final x0 = ((i * 37 + 11) % 100) / 100 * size.width;
      final delay = (i % 7) * 0.05;
      final p = ((t - delay) / (1 - delay)).clamp(0.0, 1.0);
      if (p <= 0) continue;
      final y = -20 + p * (size.height + 40);
      final x = x0 + math.sin(p * 6 + i) * 16;
      final fade = p > 0.85 ? (1 - p) / 0.15 : 1.0;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p * 5 + i);
      canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-5, -7, 10, 14), const Radius.circular(3)),
          Paint()..color = _couleurs[i % _couleurs.length].withValues(alpha: fade));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettisPainter old) => old.t != t;
}
