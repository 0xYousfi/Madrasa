import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:google_fonts/google_fonts.dart';

import '../models/trace_score.dart';
import '../theme.dart';
import 'common.dart';
import 'voix.dart';

/// « Je trace » : l'enfant trace une lettre arabe au doigt, par-dessus son modèle en pâle.
/// Pas de « faux » : « Encore un petit bout ! » tant que le tracé ne suit pas assez la lettre.
/// Après 3 essais, on peut passer (models/trace_score.dart).
class TracageLettre extends StatefulWidget {
  const TracageLettre({
    super.key,
    required this.lettre,
    required this.nom,
    required this.couleur,
    required this.onFini,
    this.voixNom,
  });

  /// Ce qu'on trace : une lettre (ب) ou une de ses formes (بـ).
  final String lettre;
  final String nom;
  final Color couleur;
  final String? voixNom;
  final void Function(bool reussi) onFini;

  static const voixConsigne = 'questions/atelier-trace.mp3';
  static const voixBravo = 'questions/atelier-trace-bravo.mp3';
  static const voixEncore = 'questions/atelier-trace-encore.mp3';

  @override
  State<TracageLettre> createState() => _TracageLettreState();
}

class _TracageLettreState extends State<TracageLettre> {
  final _traits = <List<Offset>>[];
  int _essais = 0;
  bool? _reussi;
  bool _calcul = false;

  /// Le côté de la zone de tracé (le dessin et la vérification utilisent le même).
  double _cote = 300;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _consigne());
  }

  void _consigne() => Voix.jouer([TracageLettre.voixConsigne, if (widget.voixNom != null) widget.voixNom!]);

  TextPainter _peintre(double cote, Color couleur) => TextPainter(
        text: TextSpan(
          text: widget.lettre,
          style: GoogleFonts.getFont('Amiri', fontSize: cote * 0.5, color: couleur, height: 1.0, fontWeight: FontWeight.w700),
        ),
        textDirection: TextDirection.rtl,
      )..layout();

  static Offset _origine(double cote, TextPainter tp) => Offset((cote - tp.width) / 2, (cote - tp.height) / 2);

  Future<void> _verifier(double cote) async {
    if (_traits.isEmpty || _calcul) return;
    setState(() => _calcul = true);
    const n = 48;
    final case_ = cote / n;
    final rec = ui.PictureRecorder();
    final tp = _peintre(cote, Colors.black);
    tp.paint(Canvas(rec), _origine(cote, tp));
    final img = await rec.endRecording().toImage(cote.ceil(), cote.ceil());
    final data = await img.toByteData(format: ui.ImageByteFormat.rawRgba);
    final w = cote.ceil();
    bool alpha(double x, double y) {
      final px = x.clamp(0, w - 1).toInt(), py = y.clamp(0, w - 1).toInt();
      return data!.getUint8((py * w + px) * 4 + 3) > 90;
    }

    final encre = [
      for (var y = 0; y < n; y++)
        for (var x = 0; x < n; x++)
          alpha((x + 0.5) * case_, (y + 0.5) * case_) ||
              alpha((x + 0.2) * case_, (y + 0.2) * case_) ||
              alpha((x + 0.8) * case_, (y + 0.8) * case_),
    ];
    final s = scoreTrace(encre: encre, colonnes: n, lignes: n, cote: case_, traits: _traits, rayon: cote * 0.045);
    if (!mounted) return;
    _essais++;
    s.reussi ? HapticFeedback.mediumImpact() : HapticFeedback.selectionClick();
    setState(() {
      _calcul = false;
      _reussi = s.reussi;
    });
    Voix.jouer([s.reussi ? TracageLettre.voixBravo : TracageLettre.voixEncore]);
  }

  void _effacer() => setState(() {
        _traits.clear();
        _reussi = null;
      });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Je trace', style: bodyStyle(14, weight: FontWeight.w700, color: widget.couleur)),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: Text('Trace la lettre « ${widget.nom} » avec ton doigt. Commence à droite !', style: titleStyle(20))),
            const SizedBox(width: 10),
            VoiceButton(
              label: 'Écouter la consigne',
              color: widget.couleur,
              chemins: [TracageLettre.voixConsigne, if (widget.voixNom != null) widget.voixNom!],
            ),
          ],
        ),
        const SizedBox(height: 12),
        LayoutBuilder(builder: (context, box) {
          final cote = box.maxWidth.clamp(200.0, 420.0);
          _cote = cote;
          return Center(
            child: Container(
              width: cote,
              height: cote,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                    color: _reussi == true ? AppColors.green : AppColors.line, width: _reussi == true ? 3 : 2),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                // Les points du doigt, sans attendre (l'écran ne défile pas pendant le tracé).
                child: Listener(
                  onPointerDown: (d) {
                    if (_reussi == true) return;
                    setState(() {
                      _traits.add([d.localPosition]);
                      if (_reussi == false) _reussi = null;
                    });
                  },
                  onPointerMove: (d) {
                    if (_reussi == true || _traits.isEmpty) return;
                    setState(() => _traits.last.add(d.localPosition));
                  },
                  child: CustomPaint(
                    size: Size(cote, cote),
                    painter: _Dessin(_peintre(cote, const Color(0xFFDCE4DF)), _origine, _traits, widget.couleur, cote),
                  ),
                ),
              ),
            ),
          );
        }),
        const SizedBox(height: 12),
        if (_reussi == true) ...[
          Text('Bravo, belle lettre !', textAlign: TextAlign.center, style: titleStyle(20, color: AppColors.green)),
          const SizedBox(height: 12),
          PillButton(label: 'Suivant', background: widget.couleur, onPressed: () => widget.onFini(true)),
        ] else ...[
          if (_reussi == false)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text('Encore un petit bout ! Suis bien la lettre grise.',
                  textAlign: TextAlign.center, style: bodyStyle(16, color: AppColors.sunInk)),
            ),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _traits.isEmpty ? null : _effacer,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Effacer'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _traits.isEmpty ? null : () => _verifier(_cote),
                  style: FilledButton.styleFrom(backgroundColor: widget.couleur),
                  icon: const Icon(Icons.check_rounded),
                  label: const Text("J'ai fini"),
                ),
              ),
            ],
          ),
          if (_essais >= 3)
            TextButton(onPressed: () => widget.onFini(false), child: const Text('Passer pour cette fois')),
        ],
      ],
    );
  }
}

class _Dessin extends CustomPainter {
  _Dessin(this.modele, this.origine, this.traits, this.couleur, this.cote);

  final TextPainter modele;
  final Offset Function(double, TextPainter) origine;
  final List<List<Offset>> traits;
  final Color couleur;
  final double cote;

  @override
  void paint(Canvas canvas, Size size) {
    // Une ligne de base discrète, comme sur un cahier.
    final ligne = Paint()
      ..color = const Color(0xFFEFF3F0)
      ..strokeWidth = 2;
    canvas.drawLine(Offset(16, size.height * 0.66), Offset(size.width - 16, size.height * 0.66), ligne);
    modele.paint(canvas, origine(cote, modele));
    final p = Paint()
      ..color = couleur.withValues(alpha: 0.85)
      ..strokeWidth = cote * 0.06
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (final t in traits) {
      if (t.length == 1) {
        canvas.drawCircle(t.first, cote * 0.03, p..style = PaintingStyle.fill);
        p.style = PaintingStyle.stroke;
        continue;
      }
      final path = Path()..moveTo(t.first.dx, t.first.dy);
      for (final o in t.skip(1)) {
        path.lineTo(o.dx, o.dy);
      }
      canvas.drawPath(path, p);
    }
  }

  @override
  bool shouldRepaint(covariant _Dessin old) => true;
}
