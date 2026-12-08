import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;

import '../models/bilan.dart';
import '../models/progress.dart';
import '../theme.dart';
import '../content/contenu.dart';
import 'ecoute.dart';

/// Sur le chemin, le lendemain du petit bilan : la bonne intention choisie hier soir.
/// Jamais de reproche : si l'enfant ne la fait pas, le bandeau disparaît simplement demain.
class IntentionBanner extends StatefulWidget {
  const IntentionBanner({super.key});

  @override
  State<IntentionBanner> createState() => _IntentionBannerState();
}

class _IntentionBannerState extends State<IntentionBanner> {
  final _player = AudioPlayer();

  @override
  void dispose() {
    Ecoute.lacher(this);
    _player.dispose();
    super.dispose();
  }

  Future<void> _say(String key) async {
    Ecoute.prendre(this, () => _player.stop());
    try {
      await _player.stop();
      await _player.play(Contenu.audio('assets/${BilanContent.audio(key)}'));
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final id = progressStore.intentionFor(DateTime.now());
    if (id == null) return const SizedBox.shrink();
    return FutureBuilder<BilanContent>(
      future: BilanContent.load(),
      builder: (context, snap) {
        final i = snap.data?.intention(id);
        if (i == null) return const SizedBox.shrink();
        final done = progressStore.intentionDone;
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 2, 20, 4),
          child: Material(
            color: done ? const Color(0xFFE3F4E1) : const Color(0xFFFFF4D6),
            borderRadius: BorderRadius.circular(18),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => _say('intention-$id'),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
                child: Row(
                  children: [
                    Icon(done ? Icons.check_circle_rounded : BilanContent.icon(i['icone'] as String?),
                        color: done ? AppColors.green : const Color(0xFFB7791F), size: 30),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(done ? 'Bravo, c\'est fait !' : 'Ma bonne intention d\'aujourd\'hui',
                              style: bodyStyle(12, weight: FontWeight.w800, color: const Color(0xFF7A5A12))),
                          Text(i['texte'] as String,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: bodyStyle(15, weight: FontWeight.w800)),
                        ],
                      ),
                    ),
                    if (!done)
                      FilledButton(
                        onPressed: () {
                          HapticFeedback.mediumImpact();
                          progressStore.markIntentionDone();
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.green,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                        ),
                        child: const Text('C\'est fait !'),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
