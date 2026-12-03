import 'package:flutter/material.dart';

import '../models/progress.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/journey_map.dart';

/// Mini-jeu : toucher les étapes des ablutions dans le bon ordre.
class AblutionsGameScreen extends StatefulWidget {
  const AblutionsGameScreen({super.key});

  @override
  State<AblutionsGameScreen> createState() => _AblutionsGameScreenState();
}

class _Step {
  const _Step(this.id, this.label, this.icon);

  final String id;
  final String label;
  final IconData icon;
}

/// Ordre correct (version simplifiée pour les 6-7 ans, à faire valider par le comité).
const _order = ['bismillah', 'mains', 'bouche', 'visage', 'bras', 'tete', 'pieds'];

/// Ordre d'affichage mélangé.
const _shown = [
  _Step('visage', 'Laver le visage', Icons.face_outlined),
  _Step('pieds', 'Laver les pieds jusqu\'aux chevilles', Icons.directions_walk_rounded),
  _Step('bismillah', 'Dire « Bismillah »', Icons.record_voice_over_outlined),
  _Step('bras', 'Laver les bras jusqu\'aux coudes', Icons.front_hand_outlined),
  _Step('mains', 'Laver les mains', Icons.back_hand_outlined),
  _Step('tete', 'Passer l\'eau sur la tête et les oreilles', Icons.hearing_outlined),
  _Step('bouche', 'Rincer la bouche et le nez', Icons.water_drop_outlined),
];

class _AblutionsGameScreenState extends State<AblutionsGameScreen> {
  final List<String> _done = [];
  bool _wrong = false;

  bool get _finished => _done.length == _order.length;

  void _pick(_Step s) {
    if (_done.contains(s.id) || _finished) return;
    setState(() {
      if (_order[_done.length] == s.id) {
        _done.add(s.id);
        _wrong = false;
      } else {
        _wrong = true;
      }
    });
  }

  void _reset() => setState(() {
        _done.clear();
        _wrong = false;
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.tealBg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          children: [
            const ScreenHeader(
              overline: 'MA PRATIQUE · MINI-JEU',
              title: 'Les ablutions dans l\'ordre',
              overlineColor: AppColors.teal,
              borderColor: AppColors.tealLine,
            ),
            const SizedBox(height: 12),
            SoftCard(
              borderColor: AppColors.tealLine,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  const Icon(Icons.water_drop_outlined, size: 34, color: AppColors.teal),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Touche les étapes dans le bon ordre, de la première à la dernière.',
                      style: bodyStyle(15),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ProgressBar(
                    value: _done.length / _order.length,
                    color: AppColors.teal,
                    track: const Color(0xFFD6EAE7),
                  ),
                ),
                const SizedBox(width: 10),
                Text('${_done.length} / ${_order.length}',
                    style: bodyStyle(14, weight: FontWeight.w800, color: AppColors.teal)),
              ],
            ),
            const SizedBox(height: 12),
            for (final s in _shown) ...[
              _StepCard(
                label: s.label,
                icon: s.icon,
                position: _done.contains(s.id) ? _done.indexOf(s.id) + 1 : null,
                onTap: () => _pick(s),
              ),
              const SizedBox(height: 8),
            ],
            const SizedBox(height: 4),
            if (_wrong)
              const FeedbackBanner(
                text: 'Presque ! Ce n\'est pas encore cette étape. Essaie une autre.',
                positive: false,
              ),
            if (_finished)
              const FeedbackBanner(
                text: 'Bravo ! Maintenant, fais tes ablutions pour de vrai avec papa ou maman.',
                positive: true,
              ),
            const SizedBox(height: 16),
            Row(
              children: [
                SizedBox(
                  height: 52,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.teal,
                      side: const BorderSide(color: AppColors.teal, width: 1.5),
                      shape: const StadiumBorder(),
                      textStyle: bodyStyle(16, weight: FontWeight.w800),
                    ),
                    onPressed: _reset,
                    child: const Text('Recommencer'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: PillButton(
                    label: 'Terminer',
                    onPressed: () {
                      final review = ModalRoute.of(context)?.settings.arguments is Review;
                      if (_finished && !review) {
                        progressStore.markDone('jeu:ablutions');
                        backToPath(context);
                      } else {
                        Navigator.of(context).maybePop();
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard(
      {required this.label, required this.icon, required this.position, required this.onTap});

  final String label;
  final IconData icon;
  final int? position;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final done = position != null;
    return Material(
      color: done ? AppColors.goodBg : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: done ? AppColors.green : AppColors.tealLine, width: 2),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: done ? AppColors.green : AppColors.tealBg,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    done ? '$position' : '?',
                    style: bodyStyle(15,
                        weight: FontWeight.w800, color: done ? Colors.white : AppColors.muted),
                  ),
                ),
                const SizedBox(width: 10),
                Icon(icon, size: 26, color: AppColors.teal),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(label, style: bodyStyle(15, weight: FontWeight.w800, height: 1.25)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
