import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

import '../content/contenu.dart';
import '../models/quran.dart';
import '../models/tresors.dart';
import '../theme.dart';
import 'ecoute.dart';
import 'surah_card.dart' show quranStyle;

/// La sourate d'une leçon, un verset à la fois (maquette 17) : le verset en grand, son sens
/// dessous, « Écouter » et « Je répète » (on réécoute pour répéter après le récitant), des points
/// pour savoir où on en est, puis « Verset suivant ». « Toute la sourate » la récite d'un trait.
class SourateVerset extends StatefulWidget {
  const SourateVerset({super.key, required this.number, required this.color, required this.onFini});

  final int number;
  final Color color;

  /// Après le dernier verset : la suite de la leçon.
  final VoidCallback onFini;

  @override
  State<SourateVerset> createState() => _SourateVersetState();
}

class _SourateVersetState extends State<SourateVerset> {
  late final Future<Surah> _surah = Surah.load(widget.number);
  final _player = AudioPlayer();
  late final StreamSubscription<void> _fin;

  /// Le verset montré : 0 = Bismillah (si la sourate l'a à part), puis 1, 2…
  int _ici = -1;
  bool _lit = false;
  bool _tout = false;
  int _dernier = 0;

  @override
  void initState() {
    super.initState();
    _fin = _player.onPlayerComplete.listen((_) => _apres());
  }

  @override
  void dispose() {
    Ecoute.lacher(this);
    _fin.cancel();
    _player.dispose();
    super.dispose();
  }

  Future<void> _lire(int i, {bool tout = false}) async {
    setState(() {
      _ici = i;
      _lit = true;
      _tout = tout;
    });
    final fichier = i == 0 ? QuranAudio.asset(1, 1) : QuranAudio.asset(widget.number, i);
    Ecoute.prendre(this, () {
      _player.stop();
      if (mounted) setState(() => _lit = _tout = false);
    });
    try {
      await _player.stop();
      await _player.play(Contenu.audio('assets/$fichier'));
    } catch (_) {
      if (mounted) setState(() => _lit = _tout = false);
    }
  }

  void _apres() {
    if (!mounted) return;
    if (_tout && _ici < _dernier) {
      _lire(_ici + 1, tout: true);
      return;
    }
    if (_tout) tresors.noter('sourate');
    setState(() => _lit = _tout = false);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.color;
    return FutureBuilder<Surah>(
      future: _surah,
      builder: (context, snap) {
        final s = snap.data;
        if (s == null) return const SizedBox(height: 200, child: Center(child: CircularProgressIndicator()));
        final premier = s.basmala != null ? 0 : 1;
        _dernier = s.verses.length;
        if (_ici < 0) _ici = premier;
        final i = _ici;
        final texte = i == 0 ? s.basmala! : s.verses[i - 1];
        final sens = i == 0 || s.translation == null ? null : withoutNoteMarks(s.translation![i - 1]);
        final total = _dernier - premier + 1;
        final rang = i - premier;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(s.name, style: titleStyle(25))),
                Text(s.nameAr, textDirection: TextDirection.rtl, style: quranStyle(28, color: c).copyWith(height: 1.4)),
              ],
            ),
            const SizedBox(height: 18),
            // Le verset, en grand, dans sa carte.
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.topCenter,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding: const EdgeInsets.fromLTRB(16, 26, 16, 18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: _lit ? c : c.withValues(alpha: 0.25), width: 3),
                    boxShadow: [BoxShadow(color: c.withValues(alpha: 0.25), offset: const Offset(0, 7))],
                  ),
                  child: Column(
                    children: [
                      Text(texte,
                          textDirection: TextDirection.rtl,
                          textAlign: TextAlign.center,
                          style: quranStyle(texte.length > 60 ? 30 : 38)),
                      if (sens != null) ...[
                        const SizedBox(height: 6),
                        Text(sens,
                            textAlign: TextAlign.center,
                            style: bodyStyle(16, weight: FontWeight.w700, color: AppColors.muted, height: 1.35)),
                      ],
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Semantics(
                            button: true,
                            label: _lit ? 'En lecture' : 'Écouter ce verset',
                            child: GestureDetector(
                              onTap: () => _lire(i),
                              child: Container(
                                width: 64,
                                height: 64,
                                decoration: BoxDecoration(
                                  color: c,
                                  shape: BoxShape.circle,
                                  boxShadow: [BoxShadow(color: Color.lerp(c, Colors.black, 0.35)!, offset: const Offset(0, 5))],
                                ),
                                child: Icon(_lit ? Icons.volume_up_rounded : Icons.graphic_eq_rounded, color: Colors.white, size: 32),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          OutlinedButton.icon(
                            onPressed: () => _lire(i),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 52),
                              foregroundColor: c,
                              side: BorderSide(color: c, width: 3),
                              shape: const StadiumBorder(),
                              textStyle: bodyStyle(16, weight: FontWeight.w800),
                            ),
                            icon: const Icon(Icons.replay_rounded),
                            label: const Text('Je répète'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: -16,
                  child: Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: c, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 3)),
                    child: Text(i == 0 ? '•' : '$i', style: bodyStyle(16, weight: FontWeight.w800, color: Colors.white)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            // Où on en est.
            Semantics(
              label: 'Verset ${rang + 1} sur $total',
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var k = 0; k < total; k++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: k == rang ? 22 : 10,
                      height: 10,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        color: k <= rang ? c : c.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  flex: 10,
                  child: OutlinedButton(
                    onPressed: () => _lire(premier, tout: true),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(58),
                      foregroundColor: AppColors.muted,
                      side: const BorderSide(color: AppColors.line, width: 2),
                      shape: const StadiumBorder(),
                      textStyle: bodyStyle(15, weight: FontWeight.w800),
                    ),
                    child: const Text('Toute la sourate'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 13,
                  child: FilledButton(
                    onPressed: () {
                      if (i >= _dernier) {
                        widget.onFini();
                      } else {
                        _player.stop();
                        setState(() {
                          _ici = i + 1;
                          _lit = _tout = false;
                        });
                      }
                    },
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(58),
                      backgroundColor: c,
                      shape: const StadiumBorder(),
                      textStyle: bodyStyle(17, weight: FontWeight.w800),
                    ),
                    child: Text(i >= _dernier ? 'À toi de répondre' : 'Verset suivant'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Récitation : ${QuranAudio.reciter}'
                '${s.translation != null ? ' · Sens : Muhammad Hamidullah, Complexe du Roi Fahd (Médine)' : ''}',
                textAlign: TextAlign.center,
                style: bodyStyle(11, weight: FontWeight.w500, color: AppColors.muted)),
          ],
        );
      },
    );
  }
}
