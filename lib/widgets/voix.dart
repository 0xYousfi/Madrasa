import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

import '../content/contenu.dart';
import '../theme.dart';

/// Les petites voix de l'appli, hors vidéos (tools/voix/questions.py) : la question d'une leçon,
/// ses réponses, le retour de chaque réponse, les encouragements, le texte des chapitres.
/// Une seule voix à la fois : une nouvelle lecture arrête la précédente.
class Voix {
  Voix._();

  static AudioPlayer? _player;
  static int _jeton = 0;

  /// Les fichiers présents dans le pack de contenu (une réponse en arabe n'a pas de voix).
  static Future<Set<String>> _connus() async {
    try {
      return (await Contenu.manifeste()).fichiers.keys.toSet();
    } catch (_) {
      return const {};
    }
  }

  static String question(String lecon) => 'assets/audio/questions/$lecon-q.mp3';
  static String reponse(String lecon, int i) => 'assets/audio/questions/$lecon-c${i + 1}.mp3';
  static String retour(String lecon, int i) => 'assets/audio/questions/$lecon-r${i + 1}.mp3';
  static String chapitre(String niveau) => 'assets/audio/chapitres/chapitre-$niveau.mp3';
  static String bravo() => 'assets/audio/questions/bravo-${1 + math.Random().nextInt(6)}.mp3';

  /// Joue les fichiers l'un après l'autre. [quand] reçoit la position de celui qui est joué
  /// (dans [chemins]), puis -1 à la fin. Les fichiers absents sont sautés.
  static Future<void> jouer(List<String> chemins, {void Function(int)? quand}) async {
    final jeton = ++_jeton;
    final connus = await _connus();
    try {
      final player = _player ??= AudioPlayer();
      await player.stop();
      for (var i = 0; i < chemins.length; i++) {
        if (jeton != _jeton) return;
        if (connus.isNotEmpty && !connus.contains(chemins[i])) continue;
        quand?.call(i);
        final fini = player.onPlayerComplete.first;
        await player.play(Contenu.audio(chemins[i]));
        await fini.timeout(const Duration(seconds: 40));
      }
    } catch (_) {
      // Pas de son sur cet appareil (ou dans les tests) : l'écrit suffit.
    }
    if (jeton == _jeton) quand?.call(-1);
  }

  static Future<void> arreter() async {
    _jeton++;
    try {
      await _player?.stop();
    } catch (_) {}
  }
}

/// Le petit haut-parleur rond : il lit une ou plusieurs voix, et s'anime pendant la lecture.
class VoiceButton extends StatefulWidget {
  const VoiceButton({super.key, required this.chemins, this.color = AppColors.green, this.quand, this.size = 40,
      this.label = 'Écouter'});

  final List<String> chemins;
  final Color color;
  final void Function(int)? quand;
  final double size;
  final String label;

  @override
  State<VoiceButton> createState() => _VoiceButtonState();
}

class _VoiceButtonState extends State<VoiceButton> {
  bool _joue = false;

  Future<void> _toggle() async {
    if (_joue) {
      await Voix.arreter();
      widget.quand?.call(-1);
      if (mounted) setState(() => _joue = false);
      return;
    }
    setState(() => _joue = true);
    await Voix.jouer(widget.chemins, quand: (i) {
      widget.quand?.call(i);
      if (i < 0 && mounted) setState(() => _joue = false);
    });
    if (mounted) setState(() => _joue = false);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: widget.label,
      child: Material(
        color: _joue ? widget.color : widget.color.withValues(alpha: 0.12),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: _toggle,
          child: SizedBox(
            width: widget.size,
            height: widget.size,
            child: Icon(_joue ? Icons.stop_rounded : Icons.volume_up_rounded,
                size: widget.size * 0.55, color: _joue ? Colors.white : widget.color),
          ),
        ),
      ),
    );
  }
}
