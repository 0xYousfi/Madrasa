import 'dart:async';
import 'dart:io' show Directory;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:google_fonts/google_fonts.dart';
import 'package:record/record.dart';

import '../theme.dart';
import 'common.dart';
import 'ecoute.dart';
import 'voix.dart';

/// « Je dis » : l'enfant écoute le modèle, s'enregistre, puis entend sa voix et le modèle
/// l'un après l'autre. Il compare lui-même : « C'était pareil ! » ou « Je réessaie ».
/// L'enregistrement reste sur le téléphone (rien n'est envoyé) et s'efface en quittant.
/// Sans micro (refusé ou absent) : il le dit à voix haute, puis touche « Je l'ai dit ».
class JeDis extends StatefulWidget {
  const JeDis({
    super.key,
    required this.texte,
    required this.dit,
    required this.voix,
    required this.couleur,
    required this.onFini,
    this.sens,
  });

  final String texte;
  final String dit;
  final String? sens;
  final String voix;
  final Color couleur;
  final void Function(bool reussi) onFini;

  static const voixConsigne = 'questions/atelier-je-dis.mp3';
  static const voixToi = 'questions/atelier-je-dis-toi.mp3';
  static const voixModele = 'questions/atelier-je-dis-modele.mp3';

  @override
  State<JeDis> createState() => _JeDisState();
}

class _JeDisState extends State<JeDis> {
  final _rec = AudioRecorder();
  final _player = AudioPlayer();
  Timer? _minuteur;
  bool _enregistre = false;
  bool _pasDeMicro = false;
  String? _maVoix;
  int _essais = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => Voix.jouer([JeDis.voixConsigne, widget.voix]));
  }

  @override
  void dispose() {
    _minuteur?.cancel();
    Ecoute.lacher(this);
    _rec.dispose();
    _player.dispose();
    super.dispose();
  }

  Future<void> _demarrer() async {
    try {
      if (!await _rec.hasPermission()) {
        setState(() => _pasDeMicro = true);
        return;
      }
      await Voix.arreter();
      await _player.stop();
      final chemin = kIsWeb ? '' : '${Directory.systemTemp.path}/je-dis-${DateTime.now().millisecondsSinceEpoch}.wav';
      await _rec.start(const RecordConfig(encoder: AudioEncoder.wav, numChannels: 1), path: chemin);
      HapticFeedback.selectionClick();
      setState(() => _enregistre = true);
      // Au plus 6 secondes : assez pour une phrase.
      _minuteur = Timer(const Duration(seconds: 6), _arreter);
    } catch (_) {
      if (mounted) setState(() => _pasDeMicro = true);
    }
  }

  Future<void> _arreter() async {
    _minuteur?.cancel();
    if (!_enregistre) return;
    String? chemin;
    try {
      chemin = await _rec.stop();
    } catch (_) {
      chemin = null;
    }
    if (!mounted) return;
    setState(() {
      _enregistre = false;
      _maVoix = chemin;
      _essais++;
    });
    await _comparer();
  }

  /// Ta voix, puis le modèle.
  Future<void> _comparer() async {
    final moi = _maVoix;
    if (moi == null) return;
    try {
      await Voix.jouer([JeDis.voixToi]);
      if (!mounted) return;
      Ecoute.prendre(this, () => _player.stop());
      final fini = _player.onPlayerComplete.first;
      await _player.play(kIsWeb ? UrlSource(moi) : DeviceFileSource(moi));
      await fini.timeout(const Duration(seconds: 8));
      Ecoute.lacher(this);
      if (!mounted) return;
      await Voix.jouer([JeDis.voixModele, widget.voix]);
    } catch (_) {
      // Lecture impossible : l'enfant peut réécouter avec les boutons.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Je dis', style: bodyStyle(14, weight: FontWeight.w700, color: widget.couleur)),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: Text('Écoute bien, puis dis-le à ton tour !', style: titleStyle(20))),
            const SizedBox(width: 10),
            VoiceButton(label: 'Écouter le modèle', color: widget.couleur, chemins: [widget.voix]),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: AppColors.line, width: 2)),
          child: Column(
            children: [
              Text(widget.texte,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  style: GoogleFonts.getFont('Amiri', fontSize: widget.texte.length > 6 ? 40 : 64, color: AppColors.ink, fontWeight: FontWeight.w700, height: 1.5)),
              Text('« ${widget.dit} »', style: titleStyle(18, color: widget.couleur)),
              if (widget.sens != null) Text(widget.sens!, style: bodyStyle(15, color: AppColors.muted)),
            ],
          ),
        ),
        const SizedBox(height: 18),
        if (_pasDeMicro) ...[
          Text('Le micro n\'est pas disponible. Dis-le à voix haute, puis touche « Je l\'ai dit ».',
              textAlign: TextAlign.center, style: bodyStyle(15, color: AppColors.muted)),
          const SizedBox(height: 12),
          PillButton(label: 'Je l\'ai dit !', background: widget.couleur, onPressed: () => widget.onFini(true)),
        ] else ...[
          Center(
            child: Semantics(
              button: true,
              label: _enregistre ? 'Arrêter' : 'Je parle',
              child: GestureDetector(
                onTap: _enregistre ? _arreter : _demarrer,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: _enregistre ? 104 : 92,
                  height: _enregistre ? 104 : 92,
                  decoration: BoxDecoration(
                    color: _enregistre ? const Color(0xFFD9534F) : widget.couleur,
                    shape: BoxShape.circle,
                    boxShadow: [if (_enregistre) const BoxShadow(color: Color(0x55D9534F), blurRadius: 24, spreadRadius: 6)],
                  ),
                  child: Icon(_enregistre ? Icons.stop_rounded : Icons.mic_rounded, color: Colors.white, size: 46),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(_enregistre ? 'Je t\'écoute… Touche pour arrêter.' : (_maVoix == null ? 'Touche le micro, et parle !' : 'Écoute-toi, puis le modèle.'),
              textAlign: TextAlign.center, style: bodyStyle(15, color: AppColors.muted)),
          if (_maVoix != null && !_enregistre) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(onPressed: _comparer, icon: const Icon(Icons.replay_rounded), label: const Text('Réécouter : moi, puis le modèle')),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(onPressed: _demarrer, child: const Text('Je réessaie')),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: () => widget.onFini(true),
                    style: FilledButton.styleFrom(backgroundColor: AppColors.green),
                    child: const Text('C\'était pareil !'),
                  ),
                ),
              ],
            ),
            if (_essais >= 3) TextButton(onPressed: () => widget.onFini(false), child: const Text('Passer pour cette fois')),
          ],
        ],
      ],
    );
  }
}
