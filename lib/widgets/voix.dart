import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

import '../content/contenu.dart';
import '../theme.dart';
import 'ecoute.dart';

/// Les petites voix de l'appli, hors vidéos (tools/voix/questions.py) : la question d'une leçon,
/// ses réponses, le retour de chaque réponse, les encouragements, le texte des chapitres.
/// Une seule voix à la fois : une nouvelle lecture arrête la précédente.
class Voix {
  Voix._();

  static AudioPlayer? _player;
  static int _jeton = 0;

  /// Le propriétaire des voix pour [Ecoute] : une voix arrête la vidéo, la récitation…
  static final Object _moi = Object();

  static void _taire() {
    _jeton++;
    try {
      _player?.stop();
    } catch (_) {}
  }

  /// Les fichiers présents dans le pack de contenu (une réponse en arabe n'a pas de voix).
  static Future<Set<String>> _connus() async {
    try {
      return (await Contenu.manifeste()).fichiers.keys.toSet();
    } catch (_) {
      return const {};
    }
  }

  // Les voix des questions sont en ligne (Cloudflare R2, audio/questions/) ;
  // celles des chapitres sont dans l'appli (assets/).
  static String question(String lecon) => 'questions/$lecon-q.mp3';
  static String reponse(String lecon, int i) => 'questions/$lecon-c${i + 1}.mp3';
  static String retour(String lecon, int i) => 'questions/$lecon-r${i + 1}.mp3';
  static String chapitre(String niveau) => 'assets/audio/chapitres/chapitre-$niveau.mp3';
  static String bravo() => 'questions/bravo-${1 + math.Random().nextInt(6)}.mp3';

  /// Joue les fichiers l'un après l'autre. [quand] reçoit la position de celui qui est joué
  /// (dans [chemins]), puis -1 à la fin. Un fichier « assets/… » absent de l'appli est sauté ;
  /// les autres sont lus en ligne. Un son qui ne se charge pas est sauté aussi.
  static Future<void> jouer(List<String> chemins, {void Function(int)? quand}) async {
    final jeton = ++_jeton;
    Ecoute.prendre(_moi, _taire);
    final connus = await _connus();
    try {
      final player = _player ??= AudioPlayer();
      await player.stop();
      for (var i = 0; i < chemins.length; i++) {
        if (jeton != _jeton) {
          quand?.call(-1);
          return;
        }
        final embarque = chemins[i].startsWith('assets/');
        if (embarque && connus.isNotEmpty && !connus.contains(chemins[i])) continue;
        quand?.call(i);
        try {
          final fini = player.onPlayerComplete.first;
          await player.play(embarque ? Contenu.audio(chemins[i]) : Contenu.audioEnLigne(chemins[i]));
          await fini.timeout(const Duration(seconds: 40));
        } catch (_) {
          // Ce son ne se charge pas (hors ligne, ou pas de son dans les tests) : on passe au suivant.
          if (jeton != _jeton) {
            quand?.call(-1);
            return;
          }
        }
      }
    } catch (_) {
      // Pas de son sur cet appareil (ou dans les tests) : l'écrit suffit.
    }
    if (jeton == _jeton) {
      quand?.call(-1);
      Ecoute.lacher(_moi);
    }
  }

  static Future<void> arreter() async {
    Ecoute.lacher(_moi);
    _taire();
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
