import 'package:flutter/material.dart';

import '../models/screen_time.dart';
import '../screens/parent_gate.dart';
import '../theme.dart';
import 'tree.dart';

/// La pause douce quand le temps d'écran du jour est fini.
/// Posée au-dessus de toute l'appli : seul un parent peut ajouter du temps.
class ScreenTimePause extends StatelessWidget {
  const ScreenTimePause({super.key, required this.navigatorKey});

  final GlobalKey<NavigatorState> navigatorKey;

  Future<void> _parent() async {
    final ctx = navigatorKey.currentContext;
    if (ctx == null) return;
    screenTime.pause(); // la porte parentale s'ouvre sous la pause : on la retire le temps de répondre
    final ok = await openParentGate(ctx);
    if (ok) screenTime.grantExtra(15);
    screenTime.resume();
  }

  void _changeChild() {
    navigatorKey.currentState?.pushNamedAndRemoveUntil('/', (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.ground,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            children: [
              const Spacer(),
              const TreeIllustration(flowers: 4, size: Size(150, 170)),
              const SizedBox(height: 18),
              Text('C\'est l\'heure de la pause !',
                  textAlign: TextAlign.center, style: titleStyle(30)),
              const SizedBox(height: 10),
              Text(
                'Tu as bien appris aujourd\'hui. Va vivre ta mission : ton arbre t\'attend demain.',
                textAlign: TextAlign.center,
                style: bodyStyle(17, color: AppColors.muted, height: 1.4),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton(
                  onPressed: _changeChild,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.green,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                    textStyle: titleStyle(20, color: Colors.white),
                  ),
                  child: const Text('Changer d\'enfant'),
                ),
              ),
              const SizedBox(height: 10),
              TextButton.icon(
                onPressed: _parent,
                icon: const Icon(Icons.lock_outline_rounded),
                label: const Text('Parents : 15 minutes de plus'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.ink,
                  minimumSize: const Size(0, 48),
                  textStyle: bodyStyle(15, weight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
