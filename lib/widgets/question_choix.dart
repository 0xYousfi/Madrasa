import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:google_fonts/google_fonts.dart';

import '../models/revision.dart';
import '../models/revision_seance.dart';
import '../theme.dart';
import 'common.dart';
import 'voix.dart';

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

  @override
  Widget build(BuildContext context) {
    final choisi = _choisi;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(q.titre, style: bodyStyle(14, weight: FontWeight.w700, color: widget.couleur)),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Text(q.prompt, style: titleStyle(21))),
            const SizedBox(width: 10),
            VoiceButton(
              label: q.sonAvant != null ? 'Réécouter le verset et la question' : 'Écouter la question et les réponses',
              color: widget.couleur,
              chemins: _lecture,
              quand: (k) {
                final montre = _montre;
                if (mounted) setState(() => _lue = k >= 0 && k < montre.length && montre[k] >= 0 ? montre[k] : null);
              },
            ),
          ],
        ),
        if (q.affiche != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Center(
              child: Text(q.affiche!, textDirection: TextDirection.rtl, style: arabeGrand(q.affiche!.length > 3 ? 56 : 80)),
            ),
          ),
        const SizedBox(height: 12),
        for (var i = 0; i < q.choix.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _Choix(
              texte: q.choix[i].texte,
              etat: choisi == null
                  ? (_lue == i ? _EtatChoix.lu : _EtatChoix.libre)
                  : (q.choix[i].juste ? _EtatChoix.juste : (choisi == i ? _EtatChoix.faux : _EtatChoix.libre)),
              onTap: () => _repondre(i),
            ),
          ),
        if (choisi != null) ...[
          const SizedBox(height: 4),
          Text(q.choix[choisi].retour, style: bodyStyle(16, weight: FontWeight.w700, height: 1.4)),
          const SizedBox(height: 16),
          PillButton(
            label: widget.dernier ? 'Terminer' : 'Question suivante',
            background: widget.couleur,
            onPressed: () => widget.onFini(q.choix[choisi].juste),
          ),
        ],
      ],
    );
  }
}

enum _EtatChoix { libre, lu, juste, faux }

class _Choix extends StatelessWidget {
  const _Choix({required this.texte, required this.etat, required this.onTap});

  final String texte;
  final _EtatChoix etat;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (fond, bord) = switch (etat) {
      _EtatChoix.libre => (Colors.white, AppColors.line),
      _EtatChoix.lu => (const Color(0xFFF3F7FF), const Color(0xFF4C7BD0)),
      _EtatChoix.juste => (const Color(0xFFE3F4E1), AppColors.green),
      _EtatChoix.faux => (const Color(0xFFFBE6E2), const Color(0xFFE8705F)),
    };
    final arabe = RegExp(r'[؀-ۿ]').hasMatch(texte);
    return Material(
      color: fond,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: bord, width: 2)),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: Text(texte,
                    textDirection: arabe ? TextDirection.rtl : null,
                    style: arabe ? arabeGrand(30) : bodyStyle(17, weight: FontWeight.w800)),
              ),
              if (etat == _EtatChoix.juste) const Icon(Icons.check_circle_rounded, color: AppColors.green),
              if (etat == _EtatChoix.faux) const Icon(Icons.cancel_rounded, color: Color(0xFFE8705F)),
            ],
          ),
        ),
      ),
    );
  }
}
