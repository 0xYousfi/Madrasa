import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/common.dart';

/// Leçon « Dire la vérité » (univers Le Bon Caractère).
/// Aucun visage : la scène montre seulement le décor et le vase cassé.
class LessonScreen extends StatefulWidget {
  const LessonScreen({super.key});

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

enum _Choice { hide, truth }

class _LessonScreenState extends State<LessonScreen> {
  _Choice? _picked;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          children: [
            const ScreenHeader(
              overline: 'LE BON CARACTÈRE · LEÇON 3',
              title: 'Dire la vérité',
              overlineColor: Color(0xFFB4232A),
            ),
            const SizedBox(height: 12),
            const _StepDots(current: 3, total: 5),
            const SizedBox(height: 12),
            const _StoryCard(),
            const SizedBox(height: 16),
            Text('Que doit faire Yasmine ?', style: titleStyle(20)),
            const SizedBox(height: 10),
            _ChoiceButton(
              label: 'Cacher les morceaux sous le canapé',
              state: _picked == _Choice.hide ? _ChoiceState.wrong : _ChoiceState.idle,
              onTap: () => setState(() => _picked = _Choice.hide),
            ),
            const SizedBox(height: 10),
            _ChoiceButton(
              label: 'Aller voir maman et lui dire la vérité',
              state: _picked == _Choice.truth ? _ChoiceState.right : _ChoiceState.idle,
              onTap: () => setState(() => _picked = _Choice.truth),
            ),
            const SizedBox(height: 12),
            if (_picked == _Choice.truth)
              const FeedbackBanner(
                text:
                    'Bravo ! Dire la vérité, c\'est être courageux. Maman pardonne, et Yasmine se sent légère.',
                positive: true,
              ),
            if (_picked == _Choice.hide)
              const FeedbackBanner(
                text: 'Hmm… et si maman marchait sur un morceau ? Réfléchis encore !',
                positive: false,
              ),
            const SizedBox(height: 16),
            PillButton(
              label: 'Voir ma mission',
              onPressed: _picked == _Choice.truth ? () => Navigator.of(context).maybePop() : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _StepDots extends StatelessWidget {
  const _StepDots({required this.current, required this.total});

  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Étape $current sur $total',
      child: Row(
        children: [
          for (var i = 1; i <= total; i++) ...[
            Expanded(
              child: Container(
                height: 8,
                decoration: BoxDecoration(
                  color: i <= current ? AppColors.green : AppColors.line,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            if (i < total) const SizedBox(width: 6),
          ],
        ],
      ),
    );
  }
}

class _StoryCard extends StatelessWidget {
  const _StoryCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            label: 'Un salon : un vase cassé par terre près d\'une table',
            image: true,
            child: AspectRatio(
              aspectRatio: 350 / 150,
              child: CustomPaint(painter: _BrokenVasePainter()),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Yasmine a cassé le vase de maman en jouant au ballon. Elle a peur d\'être grondée…',
                  style: bodyStyle(17, weight: FontWeight.w600, height: 1.45),
                ),
                const SizedBox(height: 10),
                Text.rich(
                  TextSpan(
                    style: bodyStyle(15, weight: FontWeight.w500, color: AppColors.muted, height: 1.45),
                    children: [
                      const TextSpan(text: 'Le Prophète ﷺ était surnommé '),
                      TextSpan(
                        text: 'al-Amin',
                        style: bodyStyle(15, weight: FontWeight.w800, height: 1.45),
                      ),
                      const TextSpan(
                        text:
                            ', « le digne de confiance », parce qu\'il disait toujours la vérité, même quand c\'était difficile.',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    foregroundColor: AppColors.green,
                    side: const BorderSide(color: AppColors.green, width: 1.5),
                    shape: const StadiumBorder(),
                    textStyle: bodyStyle(15, weight: FontWeight.w800),
                  ),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('La narration audio arrivera bientôt.')),
                    );
                  },
                  icon: const Icon(Icons.volume_up_rounded),
                  label: const Text('Écouter l\'histoire'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BrokenVasePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Grille de dessin 350 x 150.
    canvas.scale(size.width / 350, size.height / 150);
    Paint p(int c) => Paint()..color = Color(c);

    canvas.drawRect(const Rect.fromLTWH(0, 0, 350, 150), p(0xFFFFF6E8));
    canvas.drawRect(const Rect.fromLTWH(0, 112, 350, 38), p(0xFFEBD9BF));

    // Fenêtre
    final frame = Paint()
      ..color = const Color(0xFFB48A5A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    final window = RRect.fromRectAndRadius(const Rect.fromLTWH(28, 22, 70, 52), const Radius.circular(6));
    canvas.drawRRect(window, p(0xFFCFE6F5));
    canvas.drawRRect(window, frame);
    canvas.drawLine(const Offset(63, 22), const Offset(63, 74), frame..strokeWidth = 3);

    // Table et plante
    final wood = p(0xFFA0673E);
    canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(170, 76, 120, 10), const Radius.circular(4)), wood);
    canvas.drawRect(const Rect.fromLTWH(180, 86, 8, 30), wood);
    canvas.drawRect(const Rect.fromLTWH(272, 86, 8, 30), wood);
    canvas.drawRect(const Rect.fromLTWH(214, 58, 4, 18), p(0xFF5DB383));
    canvas.drawOval(const Rect.fromLTWH(208, 48, 16, 12), p(0xFF7CC59A));

    // Morceaux du vase
    Path tri(double x1, double y1, double x2, double y2, double x3, double y3) => Path()
      ..moveTo(x1, y1)
      ..lineTo(x2, y2)
      ..lineTo(x3, y3)
      ..close();
    canvas.drawPath(tri(118, 134, 132, 116, 142, 132), p(0xFF5B8FD1));
    canvas.drawPath(tri(140, 136, 158, 122, 164, 136), p(0xFF4677B8));
    canvas.drawPath(tri(100, 140, 110, 130, 122, 140), p(0xFF6FA3E0));
    canvas.drawCircle(const Offset(128, 104), 4, p(0xFFE86A6A));
    canvas.drawCircle(const Offset(146, 110), 3, p(0xFFF5A524));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

enum _ChoiceState { idle, right, wrong }

class _ChoiceButton extends StatelessWidget {
  const _ChoiceButton({required this.label, required this.state, required this.onTap});

  final String label;
  final _ChoiceState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color border) = switch (state) {
      _ChoiceState.idle => (Colors.white, AppColors.line),
      _ChoiceState.right => (AppColors.goodBg, AppColors.green),
      _ChoiceState.wrong => (AppColors.sunBg, const Color(0xFFE0A23C)),
    };
    return Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: border, width: 2),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(label, style: bodyStyle(16, weight: FontWeight.w800, height: 1.3)),
            ),
          ),
        ),
      ),
    );
  }
}
