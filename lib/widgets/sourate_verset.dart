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
/// pour savoir où on en est, puis « Verset suivant » (et la flèche pour revenir). Une sourate entière
/// (leçons) ou quelques versets d'une grande sourate (le Coran du soir).
class SourateVerset extends StatefulWidget {
  const SourateVerset({
    super.key,
    required this.number,
    required this.color,
    this.onFini,
    this.finLabel = 'À toi de répondre',
    this.de,
    this.a,
    this.versets,
    this.sens,
    this.nom,
    this.nomAr,
    this.encre = AppColors.ink,
  });

  final int number;
  final Color color;

  /// Après le dernier verset : la suite (null : rien après, on reste sur le dernier verset).
  final VoidCallback? onFini;
  final String finLabel;

  /// Quelques versets seulement (le Coran du soir) : du verset [de] au verset [a], avec leur
  /// texte et leur sens donnés ici (sinon ceux de la sourate entière).
  final int? de;
  final int? a;
  final List<String>? versets;
  final List<String>? sens;
  final String? nom;
  final String? nomAr;

  /// La couleur du titre (blanc sur le ciel de la veillée).
  final Color encre;

  @override
  State<SourateVerset> createState() => _SourateVersetState();
}

class _SourateVersetState extends State<SourateVerset> {
  late final Future<_Donnees> _donnees = _charger();

  Future<_Donnees> _charger() async {
    final w = widget;
    if (w.versets != null) {
      final de = w.de ?? 1;
      return _Donnees(w.nom ?? '', w.nomAr ?? '', [
        for (var k = 0; k < w.versets!.length; k++)
          (de + k, uthmani(w.versets![k]), w.sens != null && k < w.sens!.length ? withoutNoteMarks(w.sens![k]) : null),
      ]);
    }
    final s = await Surah.load(w.number);
    final de = w.de ?? 1, a = w.a ?? s.verses.length;
    return _Donnees(s.name, s.nameAr, [
      if (s.basmala != null && w.de == null) (0, s.basmala!, null),
      for (var v = de; v <= a; v++)
        (v, s.verses[v - 1], s.translation == null ? null : withoutNoteMarks(s.translation![v - 1])),
    ]);
  }
  final _player = AudioPlayer();
  late final StreamSubscription<void> _fin;

  /// La place du verset montré dans la liste (le Bismillah à part compte pour un).
  int _ici = 0;
  bool _lit = false;
  bool _tout = false;
  List<(int, String, String?)> _liste = const [];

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

  Future<void> _lire(int place, {bool tout = false}) async {
    setState(() {
      _ici = place;
      _lit = true;
      _tout = tout;
    });
    final numero = _liste[place].$1;
    final fichier = numero == 0 ? QuranAudio.asset(1, 1) : QuranAudio.asset(widget.number, numero);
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
    if (_tout && _ici < _liste.length - 1) {
      _lire(_ici + 1, tout: true);
      return;
    }
    if (_lit && _ici == _liste.length - 1) tresors.noter('sourate');
    setState(() => _lit = _tout = false);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.color;
    return FutureBuilder<_Donnees>(
      future: _donnees,
      builder: (context, snap) {
        final d = snap.data;
        if (d == null || d.versets.isEmpty) {
          return const SizedBox(height: 200, child: Center(child: CircularProgressIndicator()));
        }
        _liste = d.versets;
        final i = _ici.clamp(0, _liste.length - 1);
        final (numero, texte, sens) = _liste[i];
        final dernier = i >= _liste.length - 1;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(d.nom, style: titleStyle(25, color: widget.encre))),
                Text(d.nomAr, textDirection: TextDirection.rtl, style: quranStyle(28, color: widget.encre == AppColors.ink ? c : widget.encre).copyWith(height: 1.4)),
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
                              backgroundColor: Colors.white,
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
                    child: Text(numero == 0 ? '•' : '$numero', style: bodyStyle(16, weight: FontWeight.w800, color: Colors.white)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            // Où on en est.
            Semantics(
              label: 'Verset ${i + 1} sur ${_liste.length}',
              child: Wrap(
                alignment: WrapAlignment.center,
                runSpacing: 6,
                children: [
                  for (var k = 0; k < _liste.length; k++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: k == i ? 22 : 10,
                      height: 10,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        color: k <= i ? c : c.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                if (i > 0) ...[
                  SizedBox(
                    width: 58,
                    height: 58,
                    child: OutlinedButton(
                      onPressed: () {
                        _player.stop();
                        setState(() {
                          _ici = i - 1;
                          _lit = _tout = false;
                        });
                      },
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.zero,
                        backgroundColor: Colors.white,
                        side: const BorderSide(color: AppColors.line, width: 2),
                        shape: const CircleBorder(),
                      ),
                      child: const Icon(Icons.arrow_back_rounded, color: AppColors.muted),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: dernier && widget.onFini == null
                      ? const SizedBox(height: 58)
                      : FilledButton(
                          onPressed: () {
                            if (dernier) {
                              widget.onFini!();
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
                          child: Text(dernier ? widget.finLabel : 'Verset suivant'),
                        ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Récitation : ${QuranAudio.reciter}'
                '${_liste.any((v) => v.$3 != null) ? ' · Sens : Muhammad Hamidullah, Complexe du Roi Fahd (Médine)' : ''}',
                textAlign: TextAlign.center,
                style: bodyStyle(11, weight: FontWeight.w500, color: widget.encre == AppColors.ink ? AppColors.muted : widget.encre)),
          ],
        );
      },
    );
  }
}

class _Donnees {
  const _Donnees(this.nom, this.nomAr, this.versets);

  final String nom;
  final String nomAr;

  /// (numéro du verset, 0 pour le Bismillah ; texte ; sens)
  final List<(int, String, String?)> versets;
}
