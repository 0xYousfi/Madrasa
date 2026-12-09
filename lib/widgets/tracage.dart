import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:google_fonts/google_fonts.dart';

import '../models/trace_score.dart';
import '../theme.dart';
import 'common.dart';
import 'question_choix.dart' show BandeauReponse, Jaillit;
import 'voix.dart';

/// « J'écris » : l'enfant écrit au doigt une lettre, une syllabe ou un mot arabe.
/// - « dessus » : par-dessus le modèle en pâle ;
/// - « copie » : le modèle est en haut, l'enfant écrit dans le cadre vide ;
/// - « dictee » : il entend le mot et l'écrit de mémoire (le modèle apparaît à la fin).
/// Pas de « faux » : « Encore un petit bout ! » ; après 3 essais, on peut passer.
class TracageLettre extends StatefulWidget {
  const TracageLettre({
    super.key,
    required this.texte,
    required this.consigne,
    required this.couleur,
    required this.onFini,
    this.mode = 'dessus',
    this.voixConsigne = voixTrace,
    this.voix,
  });

  /// Ce qu'on écrit : ب, بَ, بَاب…
  final String texte;
  final String consigne;
  final String mode;
  final String voixConsigne;

  /// Le son de ce qu'on écrit (le nom de la lettre, la syllabe, le mot).
  final String? voix;
  final Color couleur;
  final void Function(bool reussi) onFini;

  static const voixTrace = 'questions/atelier-trace.mp3';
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

  /// Le côté de la zone d'écriture (le dessin et la vérification utilisent le même).
  double _cote = 300;

  bool get _dessus => widget.mode == 'dessus';
  bool get _dictee => widget.mode == 'dictee';

  List<String> get _lecture => [widget.voixConsigne, if (widget.voix != null) widget.voix!];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => Voix.jouer(_lecture));
  }

  /// La taille du texte : grande pour une lettre, plus petite pour qu'un mot tienne en largeur.
  TextPainter _peintre(double cote, Color couleur) {
    TextPainter tp(double taille) => TextPainter(
          text: TextSpan(
            text: widget.texte,
            style: GoogleFonts.getFont('Amiri', fontSize: taille, color: couleur, height: 1.0, fontWeight: FontWeight.w700),
          ),
          textDirection: TextDirection.rtl,
        )..layout();
    final p = tp(cote * 0.5);
    return p.width <= cote * 0.86 ? p : tp(cote * 0.5 * cote * 0.86 / p.width);
  }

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
    final epais = tp.height * 0.09;
    final s = _dessus
        ? scoreTrace(encre: encre, colonnes: n, lignes: n, cote: case_, traits: _traits, rayon: epais.clamp(8.0, 16.0))
        : scoreTrace(
            encre: encre,
            colonnes: n,
            lignes: n,
            cote: case_,
            traits: recaler(_traits, boiteEncre(encre, n, n, case_)),
            rayon: epais.clamp(9.0, 18.0),
            tolerance: 3);
    final reussi = _dessus ? s.reussi : (s.couverture >= 0.45 && s.justesse >= 0.6);
    if (!mounted) return;
    _essais++;
    reussi ? HapticFeedback.mediumImpact() : HapticFeedback.selectionClick();
    setState(() {
      _calcul = false;
      _reussi = reussi;
    });
    Voix.jouer([reussi ? TracageLettre.voixBravo : TracageLettre.voixEncore]);
  }

  void _effacer() => setState(() {
        _traits.clear();
        _reussi = null;
      });

  @override
  Widget build(BuildContext context) {
    final montreModele = !_dictee || _reussi == true || _essais >= 3;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(_dessus ? 'J\'écris' : (_dictee ? 'Dictée' : 'Je recopie'),
            style: bodyStyle(14, weight: FontWeight.w700, color: widget.couleur)),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: Text(widget.consigne, style: titleStyle(20))),
            const SizedBox(width: 10),
            VoiceButton(label: 'Écouter', color: widget.couleur, chemins: _lecture),
          ],
        ),
        if (!_dessus && montreModele) ...[
          const SizedBox(height: 10),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 4),
              decoration: BoxDecoration(color: AppColors.ground, borderRadius: BorderRadius.circular(18)),
              child: Text(widget.texte,
                  textDirection: TextDirection.rtl,
                  style: GoogleFonts.getFont('Amiri', fontSize: 44, color: AppColors.ink, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
        const SizedBox(height: 12),
        LayoutBuilder(builder: (context, box) {
          final cote = box.maxWidth.clamp(200.0, 420.0);
          _cote = cote;
          final fete = _reussi == true && !MediaQuery.of(context).disableAnimations;
          return Center(
            child: Stack(
              children: [
                Container(
              width: cote,
              height: cote,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: _reussi == true ? AppColors.green : AppColors.line, width: _reussi == true ? 3 : 2),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                // Les points du doigt, sans attendre (l'écran ne défile pas pendant l'écriture).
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
                    painter: _Dessin(
                      _dessus ? _peintre(cote, const Color(0xFFDCE4DF)) : null,
                      _origine,
                      _traits,
                      widget.couleur,
                      cote,
                      _dessus ? _peintre(cote, Colors.black).height * 0.12 : cote * 0.05,
                    ),
                  ),
                ),
              ),
            ),
                // La même fête qu'une bonne réponse : les étoiles jaillissent de la lettre.
                if (fete) const Positioned.fill(child: IgnorePointer(child: Jaillit())),
              ],
            ),
          );
        }),
        const SizedBox(height: 12),
        if (_reussi == true) ...[
          // Le bandeau vert monte, comme pour une bonne réponse.
          BandeauReponse(
            juste: true,
            retour: 'C\'est bien écrit !',
            dernier: false,
            reecouter: const [],
            onSuite: () => widget.onFini(true),
          ),
        ] else ...[
          if (_reussi == false)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                  _dessus ? 'Encore un petit bout ! Suis bien la lettre grise.' : 'Encore un petit bout ! Regarde bien le modèle.',
                  textAlign: TextAlign.center,
                  style: bodyStyle(16, color: AppColors.sunInk)),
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
          if (_essais >= 3) TextButton(onPressed: () => widget.onFini(false), child: const Text('Passer pour cette fois')),
        ],
      ],
    );
  }
}

class _Dessin extends CustomPainter {
  _Dessin(this.modele, this.origine, this.traits, this.couleur, this.cote, this.epaisseur);

  /// Le modèle en pâle (« dessus »), ou null (recopier, dictée).
  final TextPainter? modele;
  final Offset Function(double, TextPainter) origine;
  final List<List<Offset>> traits;
  final Color couleur;
  final double cote;
  final double epaisseur;

  @override
  void paint(Canvas canvas, Size size) {
    // Une ligne de base discrète, comme sur un cahier.
    final ligne = Paint()
      ..color = const Color(0xFFEFF3F0)
      ..strokeWidth = 2;
    canvas.drawLine(Offset(16, size.height * 0.66), Offset(size.width - 16, size.height * 0.66), ligne);
    final m = modele;
    if (m != null) m.paint(canvas, origine(cote, m));
    final p = Paint()
      ..color = couleur.withValues(alpha: 0.85)
      ..strokeWidth = epaisseur.clamp(6.0, cote * 0.07)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (final t in traits) {
      if (t.length == 1) {
        canvas.drawCircle(t.first, p.strokeWidth / 2, Paint()..color = p.color);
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
