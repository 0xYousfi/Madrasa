import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:google_fonts/google_fonts.dart';

import '../models/revision.dart';
import '../models/revision_seance.dart';
import '../theme.dart';
import 'common.dart';
import 'voix.dart';

part 'question/reactions.dart';

/// Une question à choix, tout en voix : question de leçon, de révision, « Écoute et retrouve »,
/// ou exercice d'un atelier d'arabe. La question et les réponses sont lues dès qu'elles
/// s'affichent ; le retour est dit après la réponse.

/// L'arabe en grand (une lettre, une syllabe, un mot), avec ses voyelles.
TextStyle arabeGrand(double size) =>
    GoogleFonts.getFont('Amiri', fontSize: size, color: AppColors.ink, height: 1.5, fontWeight: FontWeight.w700);


class QuestionChoix extends StatefulWidget {
  const QuestionChoix(
      {super.key, required this.q, required this.dernier, required this.onFini, this.couleur = const Color(0xFF3558A8)});

  final QuestionRevision q;
  final bool dernier;
  final void Function(bool juste) onFini;
  final Color couleur;

  @override
  State<QuestionChoix> createState() => _QuestionChoixState();
}

class _QuestionChoixState extends State<QuestionChoix> {
  int? _choisi;
  int? _lue;

  QuestionRevision get q => widget.q;

  /// Le verset (s'il y en a un), la question, puis chaque réponse qui a sa voix.
  List<String> get _lecture => [
        if (q.sonAvant != null) q.sonAvant!,
        q.voixPrompt,
        if (q.sonApres != null) q.sonApres!,
        for (final c in q.choix)
          if (c.voix != null) c.voix!,
      ];

  /// Pour chaque morceau lu : la réponse à montrer (ou -1).
  List<int> get _montre => [
        if (q.sonAvant != null) -1,
        -1,
        if (q.sonApres != null) -1,
        for (var i = 0; i < q.choix.length; i++)
          if (q.choix[i].voix != null) i,
      ];

  void _lire() {
    final montre = _montre;
    Voix.jouer(_lecture, quand: (k) {
      if (mounted) setState(() => _lue = k >= 0 && k < montre.length && montre[k] >= 0 ? montre[k] : null);
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _lire();
    });
  }

  void _repondre(int i) {
    if (_choisi != null) return;
    final c = q.choix[i];
    c.juste ? HapticFeedback.mediumImpact() : HapticFeedback.selectionClick();
    if (q.lecon != null) revisions.repondre(q.lecon!, juste: c.juste);
    if (q.lettre != null) revisions.repondreLettre(q.lettre!, juste: c.juste);
    setState(() {
      _choisi = i;
      _lue = null;
    });
    Voix.jouer([if (c.voixRetour != null) c.voixRetour!, ...c.retourSons, if (c.juste) Voix.bravo()]);
  }

  /// Des réponses courtes en arabe (lettres, syllabes, mots) : de grosses tuiles, deux par deux.
  bool get _enTuiles =>
      q.choix.length <= 4 &&
      q.choix.every((c) => RegExp(r'[؀-ۿ]').hasMatch(c.texte)
          ? c.texte.replaceAll(RegExp(r'[ً-ْ\s]'), '').length <= 6
          : c.texte.length <= 9 && !c.texte.contains(' '));

  _EtatChoix _etat(int i) {
    final choisi = _choisi;
    if (choisi == null) return _lue == i ? _EtatChoix.lu : _EtatChoix.libre;
    if (q.choix[i].juste) return _EtatChoix.juste;
    return choisi == i ? _EtatChoix.faux : _EtatChoix.efface;
  }

  Widget _tuile(int i, {required bool grande}) => _Choix(
        key: ValueKey('c$i'),
        texte: q.choix[i].texte,
        etat: _etat(i),
        fete: _choisi == i && q.choix[i].juste,
        grande: grande,
        onTap: () => _repondre(i),
      );

  @override
  Widget build(BuildContext context) {
    final choisi = _choisi;
    final tuiles = _enTuiles;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(q.titre, style: bodyStyle(14, weight: FontWeight.w700, color: widget.couleur)),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            VoiceButton(
              label: q.sonAvant != null ? 'Réécouter le verset et la question' : 'Écouter la question et les réponses',
              color: widget.couleur,
              chemins: _lecture,
              quand: (k) {
                final montre = _montre;
                if (mounted) setState(() => _lue = k >= 0 && k < montre.length && montre[k] >= 0 ? montre[k] : null);
              },
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(q.prompt, style: titleStyle(21))),
          ],
        ),
        if (q.affiche != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Center(
              child: Text(q.affiche!, textDirection: TextDirection.rtl, style: arabeGrand(q.affiche!.length > 3 ? 56 : 80)),
            ),
          ),
        const SizedBox(height: 16),
        if (tuiles)
          for (var r = 0; r < q.choix.length; r += 2)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                children: [
                  Expanded(child: _tuile(r, grande: true)),
                  const SizedBox(width: 14),
                  Expanded(child: r + 1 < q.choix.length ? _tuile(r + 1, grande: true) : const SizedBox()),
                ],
              ),
            )
        else
          for (var i = 0; i < q.choix.length; i++)
            Padding(padding: const EdgeInsets.only(bottom: 12), child: _tuile(i, grande: false)),
        if (choisi != null) ...[
          const SizedBox(height: 6),
          BandeauReponse(
            juste: q.choix[choisi].juste,
            retour: q.choix[choisi].retour,
            dernier: widget.dernier,
            reecouter: [
              if (q.choix[choisi].voixRetour != null) q.choix[choisi].voixRetour!,
              ...q.choix[choisi].retourSons,
            ],
            onSuite: () => widget.onFini(q.choix[choisi].juste),
          ),
        ],
      ],
    );
  }
}
