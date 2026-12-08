import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/quran.dart';
import '../theme.dart';
import '../content/contenu.dart';
import '../models/tresors.dart';
import 'ecoute.dart';

/// Police du texte coranique (Amiri Quran, ou Amiri si elle n'est pas disponible).
TextStyle quranStyle(double size, {Color color = AppColors.ink}) {
  try {
    return GoogleFonts.getFont('Amiri Quran', fontSize: size, color: color, height: 2.1);
  } catch (_) {
    return GoogleFonts.getFont('Amiri', fontSize: size, color: color, height: 2.1);
  }
}

/// La sourate de la leçon : chaque verset se touche pour l'écouter,
/// et un bouton fait écouter toute la sourate, verset après verset.
class SurahCard extends StatefulWidget {
  const SurahCard({super.key, required this.number, required this.color, required this.bg});

  final int number;
  final Color color;
  final Color bg;

  @override
  State<SurahCard> createState() => _SurahCardState();
}

class _SurahCardState extends State<SurahCard> {
  late final Future<Surah> _surah = Surah.load(widget.number);
  final _player = AudioPlayer();
  late final StreamSubscription<void> _done;

  /// Ce qui est en train d'être lu : 0 = Bismillah, 1, 2… = numéro du verset.
  int? _playing;
  bool _all = false;
  int _count = 0;
  bool _hasBasmala = false;

  @override
  void initState() {
    super.initState();
    _done = _player.onPlayerComplete.listen((_) => _next());
  }

  @override
  void dispose() {
    Ecoute.lacher(this);
    _done.cancel();
    _player.dispose();
    super.dispose();
  }

  Future<void> _play(int index, {bool all = false}) async {
    setState(() {
      _playing = index;
      _all = all;
    });
    final file = index == 0 ? QuranAudio.asset(1, 1) : QuranAudio.asset(widget.number, index);
    Ecoute.prendre(this, () {
      _player.stop();
      if (mounted) {
        setState(() {
          _playing = null;
          _all = false;
        });
      }
    });
    try {
      await _player.stop();
      await _player.play(Contenu.audio('assets/$file'));
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _playing = null;
        _all = false;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(
            content: Text('La récitation de ce verset n\'est pas encore disponible.')));
    }
  }

  void _next() {
    final current = _playing;
    if (!mounted) return;
    if (!_all || current == null || current >= _count) {
      // Écoutée en entier, du premier au dernier verset.
      if (_all && current != null && current >= _count) tresors.noter('sourate');
      setState(() {
        _playing = null;
        _all = false;
      });
      return;
    }
    _play(current + 1, all: true);
  }

  Future<void> _stop() async {
    await _player.stop();
    if (mounted) {
      setState(() {
        _playing = null;
        _all = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Surah>(
      future: _surah,
      builder: (context, snap) {
        final surah = snap.data;
        if (surah == null) {
          return const SizedBox(height: 80, child: Center(child: CircularProgressIndicator()));
        }
        _count = surah.verses.length;
        _hasBasmala = surah.basmala != null;
        return Container(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
          decoration: BoxDecoration(
            color: widget.bg,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: widget.color.withValues(alpha: 0.35), width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(Icons.menu_book_rounded, color: widget.color, size: 26),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text('La sourate ${surah.name}',
                        style: titleStyle(19, color: widget.color)),
                  ),
                  Text(surah.nameAr, style: quranStyle(22, color: widget.color)),
                ],
              ),
              const SizedBox(height: 2),
              Text('Touche un verset pour l\'écouter.',
                  style: bodyStyle(13, weight: FontWeight.w600, color: AppColors.muted)),
              const SizedBox(height: 10),
              _ListenAllButton(
                playing: _all,
                color: widget.color,
                onPressed: _all ? _stop : () => _play(_hasBasmala ? 0 : 1, all: true),
              ),
              const SizedBox(height: 10),
              if (surah.basmala != null)
                _VerseTile(
                  text: surah.basmala!,
                  number: null,
                  playing: _playing == 0,
                  color: widget.color,
                  onTap: () => _playing == 0 ? _stop() : _play(0),
                ),
              for (var i = 0; i < surah.verses.length; i++)
                _VerseTile(
                  text: surah.verses[i],
                  meaning: surah.translation == null
                      ? null
                      : withoutNoteMarks(surah.translation![i]),
                  number: i + 1,
                  playing: _playing == i + 1,
                  color: widget.color,
                  onTap: () => _playing == i + 1 ? _stop() : _play(i + 1),
                ),
              const SizedBox(height: 6),
              Text(
                  'Récitation : ${QuranAudio.reciter}'
                  '${surah.translation != null ? ' · Traduction du sens : Muhammad Hamidullah, '
                      'Complexe du Roi Fahd (Médine)' : ''}',
                  style: bodyStyle(11, weight: FontWeight.w500, color: AppColors.muted)),
            ],
          ),
        );
      },
    );
  }
}

class _ListenAllButton extends StatelessWidget {
  const _ListenAllButton({required this.playing, required this.color, required this.onPressed});

  final bool playing;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(26),
      child: InkWell(
        borderRadius: BorderRadius.circular(26),
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(playing ? Icons.stop_rounded : Icons.play_arrow_rounded,
                  color: Colors.white, size: 24),
              const SizedBox(width: 8),
              Text(playing ? 'Arrêter' : 'Écouter toute la sourate',
                  style: bodyStyle(15, weight: FontWeight.w800, color: Colors.white)),
            ],
          ),
        ),
      ),
    );
  }
}

class _VerseTile extends StatelessWidget {
  const _VerseTile({
    required this.text,
    this.meaning,
    required this.number,
    required this.playing,
    required this.color,
    required this.onTap,
  });

  final String text;

  /// Traduction française du sens, affichée sous le verset.
  final String? meaning;

  /// Numéro du verset ; null pour « Bismillah ».
  final int? number;
  final bool playing;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = number == null ? 'Bismillah' : 'Verset $number';
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Semantics(
        button: true,
        label: playing ? '$label, en lecture. Touche pour arrêter.' : '$label. Touche pour écouter.',
        child: Material(
          color: playing ? Colors.white : Colors.white.withValues(alpha: 0.7),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
                color: playing ? color : Colors.transparent, width: playing ? 2.5 : 1),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                children: [
                  Icon(playing ? Icons.volume_up_rounded : Icons.play_circle_outline_rounded,
                      color: color, size: 26),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ExcludeSemantics(
                          child: Text(
                            text,
                            textDirection: TextDirection.rtl,
                            textAlign: TextAlign.right,
                            style: quranStyle(number == null ? 22 : 26),
                          ),
                        ),
                        if (meaning != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Text(meaning!,
                                style: bodyStyle(14,
                                    weight: FontWeight.w600, color: AppColors.muted, height: 1.35)),
                          ),
                      ],
                    ),
                  ),
                  if (number != null) ...[
                    const SizedBox(width: 10),
                    Container(
                      width: 30,
                      height: 30,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: color, width: 1.5),
                      ),
                      child: Text('$number', style: bodyStyle(13, color: color)),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
