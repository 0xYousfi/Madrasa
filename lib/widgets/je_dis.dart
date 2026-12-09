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

/// « Je dis » : trois gros boutons, dans l'ordre : « Le modèle », « Je parle » (le micro),
/// « Ma voix ». L'enfant compare lui-même, puis touche « C'est pareil, j'ai réussi ! »
/// (ou « Je recommence »). Chaque son part d'un toucher : les navigateurs l'exigent.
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

  @override
  State<JeDis> createState() => _JeDisState();
}

class _JeDisState extends State<JeDis> {
  final _rec = AudioRecorder();
  final _player = AudioPlayer();
  Timer? _minuteur;
  Timer? _decompte;
  int _reste = 0;
  bool _ecoute = false;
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
    _decompte?.cancel();
    Ecoute.lacher(this);
    _rec.dispose();
    _player.dispose();
    super.dispose();
  }

  Future<void> _demarrer() async {
    try {
      // Si le navigateur ne répond pas (autorisation du micro jamais donnée), on ne reste
      // pas bloqué : au bout de 4 s, l'enfant le dit à voix haute et touche « Je l'ai dit ».
      if (!await _rec.hasPermission().timeout(const Duration(seconds: 4), onTimeout: () => false)) {
        if (!mounted) return;
        setState(() => _pasDeMicro = true);
        return;
      }
      await Voix.arreter();
      await _player.stop();
      final chemin = kIsWeb ? '' : '${Directory.systemTemp.path}/je-dis-${DateTime.now().millisecondsSinceEpoch}.wav';
      await _rec
          .start(const RecordConfig(encoder: AudioEncoder.wav, numChannels: 1), path: chemin)
          .timeout(const Duration(seconds: 4));
      HapticFeedback.selectionClick();
      // Au plus 6 secondes (assez pour une phrase), avec le décompte affiché.
      setState(() {
        _enregistre = true;
        _reste = 6;
      });
      _decompte = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted && _reste > 1) setState(() => _reste--);
      });
      _minuteur = Timer(const Duration(seconds: 6), _arreter);
    } catch (_) {
      if (mounted) setState(() => _pasDeMicro = true);
    }
  }

  Future<void> _arreter() async {
    _minuteur?.cancel();
    _decompte?.cancel();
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
  }

  /// Ta voix (touchée par l'enfant : les navigateurs ne jouent un son qu'après un toucher).
  Future<void> _ecouterMoi() async {
    final moi = _maVoix;
    if (moi == null) return;
    try {
      await Voix.arreter();
      Ecoute.prendre(this, () => _player.stop());
      setState(() => _ecoute = true);
      final fini = _player.onPlayerComplete.first;
      await _player.play(kIsWeb ? UrlSource(moi) : DeviceFileSource(moi));
      await fini.timeout(const Duration(seconds: 8));
    } catch (_) {
      // Lecture impossible : on peut réessayer.
    }
    Ecoute.lacher(this);
    if (mounted) setState(() => _ecoute = false);
  }

  Widget _rond({required IconData icone, required String texte, required Color couleur, VoidCallback? onTap, double taille = 72, bool actif = false}) {
    return Expanded(
      child: Semantics(
        button: true,
        label: texte,
        child: GestureDetector(
          onTap: onTap,
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: taille,
                height: taille,
                decoration: BoxDecoration(
                  color: onTap == null ? const Color(0xFFDDE3DF) : couleur,
                  shape: BoxShape.circle,
                  boxShadow: [if (actif) BoxShadow(color: couleur.withValues(alpha: 0.4), blurRadius: 20, spreadRadius: 4)],
                ),
                child: Icon(icone, color: Colors.white, size: taille * 0.48),
              ),
              const SizedBox(height: 6),
              Text(texte, textAlign: TextAlign.center, style: bodyStyle(13, weight: FontWeight.w700, color: AppColors.ink)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const rouge = Color(0xFFD9534F);
    final aide = _enregistre
        ? 'Je t\'écoute… ($_reste)'
        : (_maVoix == null ? '1. Écoute le modèle.  2. Touche le micro et parle !' : 'Écoute ta voix, puis le modèle. C\'est pareil ?');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Je dis', style: bodyStyle(14, weight: FontWeight.w700, color: widget.couleur)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: AppColors.line, width: 2)),
          child: Column(
            children: [
              Text(widget.texte,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  style: GoogleFonts.getFont('Amiri',
                      fontSize: widget.texte.length > 6 ? 36 : 56, color: AppColors.ink, fontWeight: FontWeight.w700, height: 1.4)),
              Text('« ${widget.dit} »', style: titleStyle(18, color: widget.couleur)),
              if (widget.sens != null) Text(widget.sens!, style: bodyStyle(14, color: AppColors.muted)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (_pasDeMicro) ...[
          Text('Le micro n\'est pas disponible. Dis-le à voix haute, puis touche « Je l\'ai dit ».',
              textAlign: TextAlign.center, style: bodyStyle(15, color: AppColors.muted)),
          const SizedBox(height: 10),
          Row(children: [
            _rond(icone: Icons.volume_up_rounded, texte: 'Le modèle', couleur: widget.couleur, onTap: () => Voix.jouer([widget.voix])),
          ]),
          const SizedBox(height: 10),
          PillButton(label: 'Je l\'ai dit !', background: AppColors.green, onPressed: () => widget.onFini(true)),
        ] else ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _rond(
                  icone: Icons.volume_up_rounded,
                  texte: 'Le modèle',
                  couleur: widget.couleur,
                  onTap: _enregistre ? null : () => Voix.jouer([widget.voix])),
              _rond(
                  icone: _enregistre ? Icons.stop_rounded : Icons.mic_rounded,
                  texte: _enregistre ? 'Stop' : (_maVoix == null ? 'Je parle' : 'Je recommence'),
                  couleur: _enregistre ? rouge : AppColors.sunInk,
                  taille: 88,
                  actif: _enregistre,
                  onTap: _enregistre ? _arreter : _demarrer),
              _rond(
                  icone: _ecoute ? Icons.graphic_eq_rounded : Icons.play_circle_rounded,
                  texte: 'Ma voix',
                  couleur: const Color(0xFF7A5AA6),
                  actif: _maVoix != null && !_enregistre && !_ecoute,
                  onTap: _maVoix == null || _enregistre ? null : _ecouterMoi),
            ],
          ),
          const SizedBox(height: 10),
          Text(aide, textAlign: TextAlign.center, style: bodyStyle(15, color: AppColors.muted)),
          if (_maVoix != null && !_enregistre) ...[
            const SizedBox(height: 12),
            PillButton(label: 'C\'est pareil, j\'ai réussi !', background: AppColors.green, onPressed: () => widget.onFini(true)),
            if (_essais >= 3)
              TextButton(onPressed: () => widget.onFini(false), child: const Text('Passer pour cette fois')),
          ],
        ],
      ],
    );
  }
}
