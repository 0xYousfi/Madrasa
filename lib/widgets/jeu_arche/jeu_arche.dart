import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../../content/contenu.dart';
import '../../models/profiles.dart';
import '../../theme.dart';
import '../voix.dart';

part 'animaux.dart';
part 'scene.dart';
part 'planches.dart';
part 'habillage.dart';

/// « Deux par deux », joué DANS la vidéo de Nouh (docs/jeux/arche.md) : la vidéo s'arrête sur l'arche, l'image
/// figée devient le décor, les animaux entrent dans le pré. L'enfant touche un animal : il marche jusqu'à la rampe ;
/// il touche son pareil : le couple saute de joie et monte. Le temps est généreux et invisible ; quand il est
/// écoulé, les couples qui restent montent tout seuls. Puis [onFini] : la vidéo reprend.
/// Coran 11:40 : « un couple de chaque espèce » ; aucune liste d'animaux n'est donnée par les sources, le jeu n'en
/// donne pas. Nouh n'est jamais montré ; la pluie reste douce, l'eau ne monte pas pendant le jeu.
class JeuArche extends StatefulWidget {
  const JeuArche({super.key, required this.onFini, this.etroit = true, this.fond = true});

  /// La fin (tous les couples sont montés) : la vidéo reprend.
  final VoidCallback onFini;

  /// Téléphone : le cadre devient un carré centré sur l'arche ; sinon, tout le décor (16:9).
  final bool etroit;

  /// Le jeu dessine son décor et sa pluie. Faux quand la vidéo tourne en boucle dessous : elle les donne déjà.
  final bool fond;

  /// À lancer dès que la vidéo démarre : les planches d'animaux sont prêtes quand le jeu arrive.
  static Future<void> precharger() => _Planches.cache();

  @override
  State<JeuArche> createState() => _JeuArcheState();
}

/// Le nombre de couples selon l'âge : 2 pour les 3-5 ans, 3 pour les 6-7 ans, 4 pour les 8-10 ans.
int coupleArche(AgeBand age) => switch (age) {
      AgeBand.petits => 2,
      AgeBand.moyens => 3,
      AgeBand.grands => 4,
    };

/// Le temps avant que les couples restants montent tout seuls (secondes) : plus long pour les petits.
double tempsArche(AgeBand age) => age == AgeBand.petits ? 90 : 60;

enum _Etat { entre, pre, va, attend, joie, monte, parti, non }

class _Bete {
  _Bete(this.species, this.maison, this.pos);

  final Species species;

  /// Sa place dans le pré (fractions du décor), et où il est maintenant.
  final Offset maison;
  Offset pos;
  bool petit = false; // le second du couple, un peu plus petit (un mâle et une femelle)
  bool aide = false; // son pareil attend et l'enfant s'est trompé deux fois : il sautille
  _Etat etat = _Etat.entre;
  final chemin = <Offset>[];
  double debut = 0; // instant où le mouvement actuel a commencé (pour les images)
  double fondu = 1;
  bool versGauche = false;
}

class _JeuArcheState extends State<JeuArche> with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  final _rnd = math.Random();
  final _bruits = _Bruits();
  final _grains = <_Grain>[];
  List<_Bete> _betes = [];
  final _montes = <Species>[];
  _Bete? _premier, _second;
  int _total = 0, _suite = 0;
  double _t = 0, _dernier = 0, _toucher = 0, _limite = 60, _porte = 0, _finT = -1;
  bool _auto = false, _aideDite = false;
  String? _derniereVoix;
  _Planches? _planches;
  Size _taille = Size.zero;

  @override
  void initState() {
    super.initState();
    final age = profileStore.active?.age ?? AgeBand.moyens;
    _total = coupleArche(age);
    _limite = tempsArche(age);
    _Scene.etroit = widget.etroit;
    final especes = [...Species.values]..shuffle(_rnd);
    final liste = [for (final s in especes.take(_total)) ...[s, s]]..shuffle(_rnd);
    final places = _Scene.places(liste.length);
    final (x0, x1) = _Scene.cadreFinal;
    _betes = [
      for (var i = 0; i < liste.length; i++)
        // Chaque animal entre par le côté le plus proche de sa place, en marchant.
        _Bete(liste[i], places[i], Offset(places[i].dx < (x0 + x1) / 2 ? x0 - 0.08 : x1 + 0.08, places[i].dy)),
    ];
    for (final b in _betes) {
      b.chemin.add(b.maison);
    }
    _Planches.cache().then((p) {
      if (mounted) setState(() => _planches = p);
    });
    _ticker.start();
    Future.delayed(const Duration(milliseconds: 400), () => _dire('entree'));
  }

  @override
  void dispose() {
    _ticker.dispose();
    _bruits.fermer();
    Voix.arreter();
    super.dispose();
  }

  void _dire(String id) {
    if (!mounted) return;
    _derniereVoix = id;
    Voix.jouer(['jeux/arche/$id.mp3']);
  }

  /// Une phrase parmi [ids], jamais la même deux fois de suite.
  void _direUne(List<String> ids) {
    final choix = ids.where((i) => i != _derniereVoix).toList();
    _dire(choix[_rnd.nextInt(choix.length)]);
  }

  void _tick(Duration d) {
    final t = d.inMicroseconds / 1e6;
    final dt = (t - _dernier).clamp(0.0, 0.1);
    _dernier = t;
    _t = t;
    for (final b in _betes) {
      if ((b.etat == _Etat.entre || b.etat == _Etat.va || b.etat == _Etat.monte) && b.chemin.isNotEmpty) {
        final cible = b.chemin.first;
        final delta = cible - b.pos;
        final pas = _Scene.vitesse * dt * (b.etat == _Etat.entre ? 1.4 : 1);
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
    _grains.removeWhere((g) => !g.avance(dt));
    _porte = math.max(0, _porte - dt * 1.5);
    if (_finT < 0) {
      // L'aide si rien ne se passe pendant 8 s ; les couples montent tout seuls quand le temps est écoulé.
      if (!_auto && !_aideDite && t - _toucher > 8 && t > 4) {
        _aideDite = true;
        _dire(_premier == null ? 'aide1' : 'aide2');
      }
      if (!_auto && t > _limite) {
        _auto = true;
        _dire('tous');
      }
      if (_auto) _avancerSeul();
    }
    setState(() {});
  }

  /// Le temps est écoulé : les couples se forment un à un, comme si l'enfant les touchait.
  void _avancerSeul() {
    if (_second != null) return;
    final libres = _betes.where((b) => b.etat == _Etat.pre).toList();
    final p = _premier;
    if (p == null) {
      if (libres.isNotEmpty) _choisirPremier(libres.first, parle: false);
    } else if (p.etat == _Etat.attend) {
      final pareil = libres.where((b) => b.species == p.species);
      if (pareil.isNotEmpty) _choisirSecond(pareil.first);
    }
  }

  void _arrive(_Bete b) {
    switch (b.etat) {
      case _Etat.entre:
        b.etat = _Etat.pre;
      case _Etat.monte:
        b.etat = _Etat.parti;
        _porte = 1;
        _montes.add(b.species);
        if (b.petit) _bruits.jouer('ding');
        if (_montes.length == _total * 2) _fin();
      default:
        b
          ..etat = _Etat.attend
          ..debut = _t
          ..versGauche = false;
        final p = _premier, s = _second;
        if (p != null && s != null && p.etat == _Etat.attend && s.etat == _Etat.attend) _joie(p, s);
    }
  }

  void _joie(_Bete p, _Bete s) {
    HapticFeedback.mediumImpact();
    for (final b in [p, s]) {
      b
        ..etat = _Etat.joie
        ..debut = _t
        ..aide = false;
    }
    _bruits.jouer('carillon');
    _semer(Offset.lerp(p.pos, s.pos, 0.5)!, 18, const Color(0xFFF2C14E), monte: true);
    final restants = _total - (_montes.length ~/ 2) - 1;
    if (!_auto) {
      if (restants == 1) {
        _dire('encore');
      } else if (_montes.isEmpty) {
        _dire('oui3'); // la première fois : « Deux par deux, comme Allah l'a dit. »
      } else {
        _direUne(const ['oui1', 'oui2']);
      }
    }
    Future.delayed(const Duration(milliseconds: 1700), () {
      if (!mounted) return;
      for (final b in [p, s]) {
        b
          ..etat = _Etat.monte
          ..debut = _t
          ..chemin.addAll([_Scene.piedRampe, _Scene.porte]);
      }
      _bruits.jouer('sabots');
      _premier = _second = null;
      _suite = 0;
    });
  }

  void _fin() {
    _finT = _t;
    _semer(const Offset(0.585, 0.5), 30, const Color(0xFFF2C14E), monte: false);
    Future.delayed(const Duration(milliseconds: 600), () => _dire('fin2'));
    Future.delayed(const Duration(milliseconds: 3200), () => _dire('suite'));
    Future.delayed(const Duration(milliseconds: 5600), () {
      if (mounted) widget.onFini();
    });
  }

  void _touche(Offset p) {
    _toucher = _t;
    _aideDite = false;
    if (_finT >= 0 || _auto || _second != null) return;
    _Bete? choisi;
    for (final b in _betes.reversed) {
      if (b.etat != _Etat.pre) continue;
      if (_Scene.rect(b, _taille, _hauteur).inflate(12).contains(p)) {
        choisi = b;
        break;
      }
    }
    if (choisi == null) {
      // Le décor répond aussi : quelques grains d'herbe ou la porte qui brille.
      final f = _Scene.decor(p, _taille);
      if ((f - _Scene.porte).distance < 0.06) {
        _porte = 1;
      } else if (f.dy > 0.8) {
        _semer(f, 5, const Color(0xFF9CC45A), monte: true);
      }
      return;
    }
    final premier = _premier;
    if (premier == null) {
      _choisirPremier(choisi);
    } else if (choisi.species == premier.species) {
      _choisirSecond(choisi);
    } else {
      HapticFeedback.lightImpact();
      choisi
        ..etat = _Etat.non
        ..debut = _t;
      _bruits.jouer('toc');
      _semer(choisi.pos, 8, const Color(0xFFD9C29A), monte: true);
      _suite++;
      if (_suite >= 2) {
        for (final b in _betes) {
          if (b != premier && b.species == premier.species && b.etat == _Etat.pre) b.aide = true;
        }
      }
      _direUne(const ['pas-celui', 'non2', 'non3']);
    }
  }

  void _choisirPremier(_Bete b, {bool parle = true}) {
    HapticFeedback.selectionClick();
    _bruits.jouer('pop');
    _semer(b.pos, 6, Colors.white, monte: true);
    _partir(b, _Scene.attente1);
    _premier = b;
    if (parle) _dire('autre-${b.species.name}');
  }

  void _choisirSecond(_Bete b) {
    HapticFeedback.selectionClick();
    _bruits.jouer('pop');
    b
      ..petit = true
      ..aide = false;
    _partir(b, _Scene.attente2);
    _second = b;
  }

  void _partir(_Bete b, Offset vers) {
    b
      ..etat = _Etat.va
      ..debut = _t
      ..chemin.add(vers);
  }

  void _semer(Offset f, int n, Color c, {required bool monte}) {
    for (var i = 0; i < n; i++) {
      final a = _rnd.nextDouble() * math.pi * 2;
      final v = 0.03 + _rnd.nextDouble() * 0.06;
      _grains.add(_Grain(f.translate(0, -0.03), Offset(math.cos(a) * v, monte ? -v * 1.4 : v * 0.6), c));
    }
  }

  double get _hauteur => _taille.height * 0.2;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      _taille = box.biggest;
      _Scene.aspect = _taille.width / math.max(1, _taille.height);
      return Stack(fit: StackFit.expand, children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (d) => _touche(d.localPosition),
          child: CustomPaint(
            painter: _ScenePainter(
              betes: _betes,
              grains: _grains,
              t: _t,
              planches: _planches,
              hauteur: _hauteur,
              porte: _porte,
              attend: _premier?.etat == _Etat.attend ? _premier : null,
              fond: widget.fond,
            ),
          ),
        ),
        _Habillage(
          t: _t,
          total: _total,
          montes: _montes,
          planches: _planches,
          finT: _finT,
          onEcouter: () => _dire(_premier == null ? 'entree' : 'autre-${_premier!.species.name}'),
          onPasser: widget.onFini,
        ),
      ]);
    });
  }
}
