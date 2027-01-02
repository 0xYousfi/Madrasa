import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/arabe.dart';
import '../../models/game_stats.dart';
import '../../models/progress.dart';
import '../../theme.dart';
import '../../widgets/voix.dart';
import 'game_common.dart';

/// L'écho des lettres (docs/jeux/echo.md) : la mémoire auditive, en arabe.
/// La voix dit quelques syllabes (بَ، تُ…) ; l'enfant touche les lettres dans le même ordre.
class EchoGameScreen extends StatefulWidget {
  const EchoGameScreen({super.key, this.lettres});

  /// Les lettres déjà chargées (tests) ; sinon celles d'assets/arabe/lettres.json.
  final List<Lettre>? lettres;

  /// Faux dans les tests : l'écho se joue en silence, au même rythme.
  static bool sons = true;

  @override
  State<EchoGameScreen> createState() => _EchoGameScreenState();
}

/// Un niveau : le nombre de lettres sur la table, la longueur de l'écho, si la lettre s'allume pendant
/// qu'on l'entend (aide des yeux), si les voyelles se mélangent (بَ بِ بُ ensemble), et les lettres permises
/// (les 12 premières, puis toutes).
typedef NiveauEcho = ({int cases, int longueur, bool lumiere, bool voyelles, int lettres});

const niveauxEcho = <int, NiveauEcho>{
  1: (cases: 3, longueur: 2, lumiere: true, voyelles: false, lettres: 12),
  2: (cases: 3, longueur: 3, lumiere: true, voyelles: false, lettres: 12),
  3: (cases: 4, longueur: 3, lumiere: true, voyelles: false, lettres: 12),
  4: (cases: 4, longueur: 4, lumiere: true, voyelles: false, lettres: 12),
  5: (cases: 4, longueur: 3, lumiere: false, voyelles: false, lettres: 12),
  6: (cases: 5, longueur: 4, lumiere: true, voyelles: false, lettres: 28),
  7: (cases: 5, longueur: 4, lumiere: false, voyelles: false, lettres: 28),
  8: (cases: 5, longueur: 5, lumiere: true, voyelles: false, lettres: 28),
  9: (cases: 6, longueur: 5, lumiere: false, voyelles: false, lettres: 28),
  10: (cases: 6, longueur: 5, lumiere: false, voyelles: true, lettres: 28),
  11: (cases: 6, longueur: 6, lumiere: false, voyelles: false, lettres: 28),
  12: (cases: 6, longueur: 6, lumiere: false, voyelles: true, lettres: 28),
};

/// Une partie : 4 échos ; 3 réussis pour gagner.
const echosParPartie = 4, echosPourGagner = 3;

const missionEcho = 'Avec Papa ou Maman, dites trois lettres l\'un après l\'autre. '
    'L\'autre les répète dans le même ordre. Puis on échange !';

/// Une case de la table : une lettre avec sa voyelle.
class CaseEcho {
  const CaseEcho(this.lettre, this.voyelle);

  final Lettre lettre;
  final String voyelle;

  String get ecrit => lettre.syllabes[voyelle]!;
  String get dit => lettre.dit[voyelle]!;
  String get son => lettre.son(voyelle);
}

/// Les cases d'un niveau : jamais deux syllabes que la voix provisoire dit pareil.
List<CaseEcho> tirerCases(List<Lettre> toutes, NiveauEcho n, math.Random rnd) {
  final pool = [...toutes.take(n.lettres)]..shuffle(rnd);
  final cases = <CaseEcho>[];
  final entendus = <String>{};
  if (n.voyelles) {
    // Une même lettre avec deux ou trois voyelles : il faut écouter la voyelle.
    final l = pool.removeAt(0);
    for (final v in ['a', 'i', 'u']) {
      cases.add(CaseEcho(l, v));
    }
    entendus.add(l.oreille);
  }
  for (final l in pool) {
    if (cases.length >= n.cases) break;
    if (entendus.contains(l.oreille)) continue;
    entendus.add(l.oreille);
    cases.add(CaseEcho(l, n.voyelles ? ['a', 'i', 'u'][rnd.nextInt(3)] : 'a'));
  }
  return cases..shuffle(rnd);
}

enum _Phase { charge, ecoute, joue, bravo, rate, fin }

class _EchoGameScreenState extends State<EchoGameScreen> {
  static const _id = 'echo';
  late int _level;
  String? _pause;
  bool _ready = false;
  _Phase _phase = _Phase.charge;
  List<CaseEcho> _cases = [];
  List<int> _suite = [];
  int _pos = 0;
  int? _allumee;
  int? _touchee;
  bool _touchOk = true;
  int _echo = 0;
  int _reussis = 0;
  int _jeton = 0;
  ({int level, bool record, int change})? _result;
  bool _ok = false;
  final _rnd = math.Random();

  GameInfo get info => games.firstWhere((g) => g.id == _id);
  NiveauEcho get _cfg => niveauxEcho[_level]!;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    _ready = true;
    final arg = ModalRoute.of(context)?.settings.arguments;
    if (arg is String) _pause = arg;
    _nouvelle();
  }

  @override
  void dispose() {
    _jeton++;
    Voix.arreter();
    super.dispose();
  }

  Future<void> _nouvelle() async {
    _level = gameStats.levelFor(_id, _pause);
    _echo = 0;
    _reussis = 0;
    _result = null;
    _phase = _Phase.charge;
    final lettres = widget.lettres ?? (await Arabe.load()).lettres;
    if (!mounted) return;
    setState(() => _cases = tirerCases(lettres, _cfg, _rnd));
    _echoSuivant();
  }

  Future<void> _echoSuivant() async {
    final jeton = ++_jeton;
    _suite = [for (var i = 0; i < _cfg.longueur; i++) _rnd.nextInt(_cases.length)];
    // Jamais trois fois de suite la même syllabe : l'écho reste une vraie suite.
    for (var i = 2; i < _suite.length; i++) {
      if (_suite[i] == _suite[i - 1] && _suite[i] == _suite[i - 2]) _suite[i] = (_suite[i] + 1) % _cases.length;
    }
    _pos = 0;
    setState(() => _phase = _Phase.ecoute);
    await Future.delayed(const Duration(milliseconds: 700));
    await _rejouer(jeton);
  }

  /// La voix dit la suite ; la case s'allume pendant qu'on l'entend (si le niveau l'aide).
  Future<void> _rejouer(int jeton) async {
    for (final i in _suite) {
      if (jeton != _jeton || !mounted) return;
      setState(() => _allumee = _cfg.lumiere ? i : null);
      // On attend la fin du son (1,6 s au plus : un son qui ne se charge pas ne bloque pas le jeu).
      await Future.wait([
        if (EchoGameScreen.sons)
          Future.any([Voix.jouer([_cases[i].son]), Future.delayed(const Duration(milliseconds: 1600))])
              .catchError((_) {}),
        Future.delayed(const Duration(milliseconds: 750)),
      ]);
      if (jeton != _jeton || !mounted) return;
      setState(() => _allumee = null);
      await Future.delayed(const Duration(milliseconds: 280));
    }
    if (jeton != _jeton || !mounted) return;
    setState(() => _phase = _Phase.joue);
  }

  void _reecouter() {
    if (_phase != _Phase.joue || _pos > 0) return;
    final jeton = ++_jeton;
    setState(() => _phase = _Phase.ecoute);
    _rejouer(jeton);
  }

  void _toucher(int i) {
    if (_phase != _Phase.joue) return;
    if (EchoGameScreen.sons) Voix.jouer([_cases[i].son]);
    final bon = _suite[_pos] == i;
    HapticFeedback.selectionClick();
    setState(() {
      _touchee = i;
      _touchOk = bon;
    });
    Future.delayed(const Duration(milliseconds: 350), () {
      if (mounted && _touchee == i) setState(() => _touchee = null);
    });
    if (!bon) {
      _finEcho(false);
      return;
    }
    _pos++;
    if (_pos == _suite.length) _finEcho(true);
  }

  void _finEcho(bool reussi) {
    _echo++;
    if (reussi) _reussis++;
    setState(() => _phase = reussi ? _Phase.bravo : _Phase.rate);
    Future.delayed(Duration(milliseconds: reussi ? 1100 : 1800), () {
      if (!mounted) return;
      if (_echo < echosParPartie) {
        _echoSuivant();
      } else {
        _terminer();
      }
    });
  }

  void _terminer() {
    _ok = _reussis >= echosPourGagner;
    if (_pause != null) progressStore.markPause(_pause!, ok: _ok);
    final r = gameStats.recordGame(_id, level: _level, ok: _ok, score: _reussis, lowerIsBetter: false, pause: _pause);
    setState(() {
      _phase = _Phase.fin;
      _result = r;
    });
  }

  String get _consigne => switch (_phase) {
        _Phase.charge => '',
        _Phase.ecoute => 'Écoute bien…',
        _Phase.joue => 'À toi : touche les lettres dans le même ordre.',
        _Phase.bravo => 'Bravo, c\'est le même écho !',
        _Phase.rate => 'Presque ! Écoute : ${_suite.map((i) => _cases[i].dit).join(', ')}.',
        _Phase.fin => '',
      };

  @override
  Widget build(BuildContext context) {
    final r = _result;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            GameHeader(info: info, level: _level),
            if (r != null)
              Expanded(
                child: GameEnd(
                  ok: _ok,
                  title: _ok ? 'Quelle belle oreille !' : 'Tu as bien écouté',
                  message: _ok
                      ? 'Tu as répété les lettres dans le bon ordre.\n\n$missionEcho'
                      : 'Pour gagner, redis les lettres dans ta tête pendant que tu écoutes.',
                  facts: [
                    GameFact('Échos réussis', '$_reussis sur $echosParPartie', good: _ok),
                    GameFact('Pour gagner', '$echosPourGagner sur $echosParPartie'),
                  ],
                  level: _level,
                  game: _id,
                  record: r.record,
                  change: r.change,
                  onReplay: () => setState(() {
                    _nouvelle();
                  }),
                  color: info.color,
                  fromPath: _pause != null,
                ),
              )
            else ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < echosParPartie; i++)
                      Container(
                        width: 14,
                        height: 14,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i < _echo ? info.color : info.color.withValues(alpha: 0.18),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 48,
                child: Text(_consigne,
                    textAlign: TextAlign.center, style: bodyStyle(16, weight: FontWeight.w800, color: AppColors.muted)),
              ),
              // Les points de l'écho : combien de lettres il faut toucher, et combien sont faites.
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < _suite.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 22,
                      height: 8,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        color: i < _pos ? AppColors.green : const Color(0x22000000),
                      ),
                    ),
                ],
              ),
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 16,
                      runSpacing: 16,
                      children: [for (var i = 0; i < _cases.length; i++) _case(i)],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 18),
                child: TextButton.icon(
                  onPressed: _phase == _Phase.joue && _pos == 0 ? _reecouter : null,
                  icon: const Icon(Icons.replay_rounded),
                  label: Text('Réécouter', style: bodyStyle(15, weight: FontWeight.w800)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _case(int i) {
    final c = _cases[i];
    final allumee = _allumee == i;
    final touchee = _touchee == i;
    final couleur = touchee ? (_touchOk ? AppColors.green : const Color(0xFFD9822B)) : info.color;
    return Semantics(
      button: true,
      label: 'Lettre ${c.dit}',
      child: GestureDetector(
        onTap: () => _toucher(i),
        child: AnimatedScale(
          scale: allumee || touchee ? 1.12 : 1,
          duration: const Duration(milliseconds: 160),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: 96,
            height: 96,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: allumee ? const Color(0xFFFFE08A) : (touchee ? couleur.withValues(alpha: 0.2) : Colors.white),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: allumee ? const Color(0xFFE0A93B) : couleur.withValues(alpha: 0.55), width: 3),
              boxShadow: [
                BoxShadow(
                  color: allumee ? const Color(0x88FFD36B) : const Color(0x22000000),
                  blurRadius: allumee ? 22 : 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Text(c.ecrit, textDirection: TextDirection.rtl, style: titleStyle(46, color: const Color(0xFF1F2A44))),
          ),
        ),
      ),
    );
  }
}
