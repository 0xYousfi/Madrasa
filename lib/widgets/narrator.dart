import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../theme.dart';

/// Prépare un texte de leçon pour la voix de synthèse française :
/// retire le gras, les mots en arabe (que la voix française prononcerait mal)
/// et dit la formule après le nom du Prophète.
String speakableText(String text) {
  var t = text.replaceAll('**', '').replaceAll('ﷺ', ', paix et bénédiction sur lui,');
  // Parenthèses qui contiennent de l'arabe, puis les mots arabes restants.
  t = t.replaceAll(RegExp(r'\([^)]*[؀-ۿ][^)]*\)'), '');
  t = t.replaceAll(RegExp(r'[؀-ۿ]+'), '');
  t = t.replaceAllMapped(RegExp(r'\s+([,.;:!?…])'), (m) => m[1]!);
  t = t.replaceAll(RegExp(r',\s*,'), ',');
  t = t.replaceAllMapped(RegExp(r',\s*([.!?])'), (m) => m[1]!);
  return t.replaceAll(RegExp(r'\s+'), ' ').trim();
}

/// Bouton « Écouter l'histoire ».
/// Voix de synthèse provisoire, en attendant les enregistrements d'une vraie voix.
class ListenButton extends StatefulWidget {
  const ListenButton({super.key, required this.text, this.rond, this.label = 'Écouter l\'histoire'});

  final String text;

  /// Un gros bouton rond de cette couleur (au lieu du bouton « Écouter l'histoire »).
  final Color? rond;
  final String label;

  @override
  State<ListenButton> createState() => _ListenButtonState();
}

class _ListenButtonState extends State<ListenButton> {
  final FlutterTts _tts = FlutterTts();
  bool _speaking = false;
  bool _ready = false;

  Future<void> _setup() async {
    if (_ready) return;
    await _tts.setLanguage('fr-FR');
    await _tts.setSpeechRate(kIsWeb ? 0.9 : 0.45);
    await _tts.setPitch(1.05);
    _tts.setCompletionHandler(() {
      if (mounted) setState(() => _speaking = false);
    });
    _tts.setCancelHandler(() {
      if (mounted) setState(() => _speaking = false);
    });
    _ready = true;
  }

  Future<void> _toggle() async {
    try {
      await _setup();
      if (_speaking) {
        await _tts.stop();
        if (mounted) setState(() => _speaking = false);
      } else {
        setState(() => _speaking = true);
        await _tts.speak(speakableText(widget.text));
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _speaking = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('La lecture à voix haute n\'est pas disponible sur cet appareil.')),
      );
    }
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rond = widget.rond;
    if (rond != null) {
      return Semantics(
        button: true,
        label: _speaking ? 'Arrêter' : widget.label,
        child: GestureDetector(
          onTap: _toggle,
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: rond,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Color.lerp(rond, Colors.black, 0.35)!, offset: const Offset(0, 5))],
            ),
            child: Icon(_speaking ? Icons.stop_rounded : Icons.graphic_eq_rounded, color: Colors.white, size: 32),
          ),
        ),
      );
    }
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 44),
        foregroundColor: AppColors.green,
        side: const BorderSide(color: AppColors.green, width: 1.5),
        shape: const StadiumBorder(),
        textStyle: bodyStyle(15, weight: FontWeight.w800),
      ),
      onPressed: _toggle,
      icon: Icon(_speaking ? Icons.stop_rounded : Icons.volume_up_rounded),
      label: Text(_speaking ? 'Arrêter' : widget.label),
    );
  }
}
