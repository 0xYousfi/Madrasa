import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../../content/contenu.dart';
import '../../models/profiles.dart';
import '../../theme.dart';
import '../common.dart';
import '../voix.dart';

part 'animaux.dart';
part 'scene.dart';
part 'planches.dart';

/// « Deux par deux » : le moment de jeu de la leçon de Nouh (docs/jeux/arche.md), entre la vidéo et la question.
/// L'enfant touche un animal : il marche jusqu'au pied de la rampe de l'arche ; il touche son pareil : le couple
/// saute de joie et monte dans l'arche. Coran 11:40 : « un couple de chaque espèce » ; aucune liste d'animaux
/// n'est donnée par les sources, le jeu n'en donne pas. Nouh n'est jamais montré ; ni eau, ni pluie.
class JeuArche extends StatefulWidget {
  const JeuArche({super.key, required this.color, required this.onFini, this.finLabel = 'À toi de répondre'});

  final Color color;

  /// Le bouton de la fin (dans la vidéo : « La suite de l'histoire »).
  final String finLabel;

  /// Tous les couples sont montés : on passe à la question de la leçon.
  final VoidCallback onFini;

  @override
  State<JeuArche> createState() => _JeuArcheState();
}

/// Le nombre de couples selon l'âge : 2 pour les 3-5 ans, 3 pour les 6-7 ans, 4 pour les 8-10 ans.
int coupleArche(AgeBand age) => switch (age) {
      AgeBand.petits => 2,
      AgeBand.moyens => 3,
      AgeBand.grands => 4,
    };

enum _Etat { pre, va, attend, joie, monte, parti, non }

class _Bete {
  _Bete(this.species, this.maison, {this.petit = false});

  final Species species;

  /// Sa place dans le pré (fractions du décor), et où il est maintenant.
  final Offset maison;
  late Offset pos = maison;
  bool petit; // le second du couple, un peu plus petit (un mâle et une femelle)
  _Etat etat = _Etat.pre;
  final chemin = <Offset>[];
  double debut = 0; // instant où le mouvement actuel a commencé (pour les images)
  double fondu = 1;
  bool versGauche = false;
}

class _JeuArcheState extends State<JeuArche> with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  final _rnd = math.Random();
  List<_Bete> _betes = [];
  _Bete? _premier, _second;
  int _couples = 0, _total = 0, _erreurs = 0;
  double _t = 0, _dernier = 0;
  bool _parti = false, _fini = false;
  _Planches? _planches; // chargées pendant l'accueil ; en attendant, les animaux dessinés

  @override
  void initState() {
    super.initState();
    _Planches.charger().then((p) {
      if (!mounted) return;
      setState(() => _planches = p);
    });
  }

  @override
  void dispose() {
    _ticker.dispose();
    Voix.arreter();
    super.dispose();
  }

  void _commencer() {
    final n = coupleArche(profileStore.active?.age ?? AgeBand.moyens);
    final especes = [...Species.values]..shuffle(_rnd);
    final liste = [for (final s in especes.take(n)) ...[s, s]]..shuffle(_rnd);
    // Le pré : deux rangées devant l'arche, réparties sur toute la largeur visible.
    final places = _Scene.places(liste.length);
    _betes = [for (var i = 0; i < liste.length; i++) _Bete(liste[i], places[i])];
    _total = n;
    _couples = _erreurs = 0;
    _premier = _second = null;
    setState(() => _parti = true);
    _ticker.start();
    Voix.jouer(const ['jeux/arche/consigne.mp3']);
  }

  void _tick(Duration d) {
    final t = d.inMicroseconds / 1e6;
    final dt = (t - _dernier).clamp(0.0, 0.1);
    _dernier = t;
    _t = t;
    for (final b in _betes) {
      if ((b.etat == _Etat.va || b.etat == _Etat.monte) && b.chemin.isNotEmpty) {
        final cible = b.chemin.first;
        final delta = cible - b.pos;
        final pas = _Scene.vitesse * dt;
        if (delta.distance <= pas) {
          b.pos = cible;
          b.chemin.removeAt(0);
          if (b.chemin.isEmpty) _arrive(b);
        } else {
          b.pos += delta / delta.distance * pas;
          b.versGauche = delta.dx < 0;
        }
        if (b.etat == _Etat.monte && b.chemin.length <= 1) b.fondu = (b.fondu - dt * 0.9).clamp(0.0, 1.0);
      }
      if (b.etat == _Etat.non && t - b.debut > 0.6) b.etat = _Etat.pre;
    }
    setState(() {});
  }

  void _arrive(_Bete b) {
    if (b.etat == _Etat.monte) {
      b.etat = _Etat.parti;
      return;
    }
    b
      ..etat = _Etat.attend
      ..debut = _t
      ..versGauche = false;
    final p = _premier, s = _second;
    if (p != null && s != null && p.etat == _Etat.attend && s.etat == _Etat.attend) _joie(p, s);
  }

  void _joie(_Bete p, _Bete s) {
    HapticFeedback.mediumImpact();
    for (final b in [p, s]) {
      b
        ..etat = _Etat.joie
        ..debut = _t;
    }
    Voix.jouer(const ['jeux/arche/bravo.mp3']);
    Future.delayed(const Duration(milliseconds: 1800), () {
      if (!mounted) return;
      for (final b in [p, s]) {
        b
          ..etat = _Etat.monte
          ..debut = _t
          ..chemin.addAll([_Scene.piedRampe, _Scene.porte]);
      }
      setState(() {
        _couples++;
        _premier = _second = null;
      });
      if (_couples == _total) {
        Future.delayed(const Duration(milliseconds: 2600), () {
          if (!mounted) return;
          _ticker.stop();
          setState(() => _fini = true);
          Voix.jouer(const ['jeux/arche/fin.mp3']);
        });
      }
    });
  }

  void _toucher(Offset p, Size taille) {
    if (!_parti || _fini || _second != null) return;
    _Bete? choisi;
    for (final b in _betes.reversed) {
      if (b.etat != _Etat.pre) continue;
      if (_Scene.rect(b, taille, _hauteur(taille)).inflate(10).contains(p)) {
        choisi = b;
        break;
      }
    }
    if (choisi == null) return;
    final premier = _premier;
    if (premier == null) {
      HapticFeedback.selectionClick();
      _partir(choisi, _Scene.attente1);
      _premier = choisi;
      Voix.jouer(['jeux/arche/autre-${choisi.species.name}.mp3']);
    } else if (choisi.species == premier.species) {
      HapticFeedback.selectionClick();
      choisi.petit = true;
      _partir(choisi, _Scene.attente2);
      _second = choisi;
    } else {
      HapticFeedback.lightImpact();
      choisi
        ..etat = _Etat.non
        ..debut = _t;
      _erreurs++;
      Voix.jouer(const ['jeux/arche/pas-celui.mp3']);
    }
  }

  void _partir(_Bete b, Offset vers) {
    b
      ..etat = _Etat.va
      ..debut = _t
      ..chemin.add(vers);
  }

  /// La hauteur de référence d'un animal à l'écran (la taille 1.0 de Species).
  double _hauteur(Size s) => s.height * 0.2;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final large = box.maxWidth >= 640;
      _Scene.large = large;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            Expanded(child: Text('Deux par deux !', style: titleStyle(24, color: widget.color))),
            if (_parti) _Compteur(couples: _couples, total: _total, color: widget.color),
          ]),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: AspectRatio(
              aspectRatio: large ? 16 / 9 : 1,
              child: LayoutBuilder(builder: (context, c) {
                final taille = c.biggest;
                return Stack(fit: StackFit.expand, children: [
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: (d) => _toucher(d.localPosition, taille),
                    child: CustomPaint(
                      painter: _ScenePainter(
                        betes: _betes,
                        t: _t,
                        planches: _planches,
                        hauteur: _hauteur(taille),
                      ),
                    ),
                  ),
                  if (!_parti)
                    _Accueil(color: widget.color, onStart: _commencer),
                  if (_fini) _Fin(color: widget.color, label: widget.finLabel, onFini: widget.onFini),
                ]);
              }),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            _fini
                ? 'Tous les animaux sont montés deux par deux.'
                : (_premier == null
                    ? 'Touche un animal : il va à l\'arche.'
                    : 'Où est l\'autre ${_premier!.species.nom} ?'),
            style: bodyStyle(16, weight: FontWeight.w800, color: AppColors.muted),
          ),
        ],
      );
    });
  }
}
