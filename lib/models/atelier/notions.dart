part of '../atelier.dart';

/// Les exercices sur les notions des niveaux 4 et 5 (docs/arabe/programme.md), fabriqués avec
/// les lettres et les mots qui existent déjà (lettres.json, mots.json), sans image :
/// - « forme », « forme-lettre » (a11) : la forme de la lettre au début, au milieu, à la fin
///   d'un mot, écrite avec le tatweel (بـ ـبـ ـب) ; ا د ذ ر ز و ne donnent pas la main
///   (champ « lie ») : on ne montre que leur forme de fin ;
/// - « soukoun-chadda », « qui-signe » (a13, a15) : repérer le soukoun ou la chadda d'un mot ;
/// - « longue », « qui-allonge » (a14, a15) : la voyelle longue (بَا بِي بُو) ou courte.
extension _ExercicesNotions on Exercices {
  static const _tatweel = 'ـ';
  static const _soukoun = 'ْ';
  static const _chadda = 'ّ';
  static final _signe = RegExp('[ً-ْٰ]');

  static const _places = ['Au début', 'Au milieu', 'À la fin'];
  static const _placesDit = ['au début', 'au milieu', 'à la fin'];
  static const _placesVoix = [
    'questions/atelier-au-debut.mp3',
    'questions/atelier-au-milieu.mp3',
    'questions/atelier-a-la-fin.mp3',
  ];
  static const _formeVoix = [
    'questions/atelier-forme-debut.mp3',
    'questions/atelier-forme-milieu.mp3',
    'questions/atelier-forme-fin.mp3',
  ];

  /// La voyelle courte et la lettre qui l'allonge : بَ → بَا, بِ → بِي, بُ → بُو.
  static const _allonge = {'a': 'ا', 'i': 'ي', 'u': 'و'};
  static const _voyelleDe = {'ا': 'َ', 'ي': 'ِ', 'و': 'ُ'};

  /// La lettre [c] au début (0), au milieu (1) ou à la fin (2) d'un mot.
  String _formeA(Lettre c, int place) => switch (place) {
        0 => '${c.lettre}$_tatweel',
        1 => '$_tatweel${c.lettre}$_tatweel',
        _ => '$_tatweel${c.lettre}',
      };

  QuestionRevision? _forme(String titre) {
    final c = _cible((x) => x.lie);
    final p = r.nextInt(3);
    if (r.nextBool()) {
      // On montre une forme : où la trouve-t-on dans un mot ?
      final f = _formeA(c, p);
      return QuestionRevision(
        titre: titre,
        prompt: 'Cette forme de ${c.lettre}, où la trouve-t-on dans un mot ?',
        voixPrompt: 'questions/atelier-forme-place.mp3',
        sonAvant: c.voixNom,
        affiche: f,
        lettre: c.id,
        cle: 'forme:${c.id}:$p',
        choix: [
          for (var k = 0; k < 3; k++)
            _choix(_places[k], k == p, voix: _placesVoix[k], retour: '$f : ${c.lettre} ${_placesDit[p]} d\'un mot.'),
        ],
      );
    }
    // On dit une place : quelle est la bonne forme ?
    final formes = [for (var k = 0; k < 3; k++) k]..shuffle(r);
    return QuestionRevision(
      titre: titre,
      prompt: '${_places[p]} d\'un mot, comment s\'écrit ${c.lettre} ?',
      voixPrompt: _formeVoix[p],
      sonApres: c.voixNom,
      lettre: c.id,
      cle: 'forme-ecrit:${c.id}:$p',
      choix: [
        for (final k in formes)
          _choix(_formeA(c, k), k == p, retour: '${_places[p]} d\'un mot, ${c.lettre} s\'écrit ${_formeA(c, p)}.'),
      ],
    );
  }

  QuestionRevision? _formeLettre(String titre) {
    final c = _cible();
    final p = c.lie ? r.nextInt(3) : 2;
    final opts = [c, ..._autres(c, 2)]..shuffle(r);
    if (opts.length < 2) return null;
    final f = _formeA(c, p);
    return QuestionRevision(
      titre: titre,
      prompt: 'Quelle lettre se cache dans cette forme ?',
      voixPrompt: 'questions/atelier-forme-lettre.mp3',
      affiche: f,
      lettre: c.id,
      cle: 'forme-lettre:${c.id}:$p',
      choix: [
        for (final x in opts)
          _choix(x.lettre, x.id == c.id, retour: '$f, c\'est ${c.lettre}, ${c.nom}, ${_placesDit[p]} d\'un mot.', sons: [c.voixNom]),
      ],
    );
  }

  /// Les lettres d'un mot avec leurs signes : (lettre, signes). أ إ آ comptent comme ا.
  List<(String, String)> _unites(String mot) {
    final out = <(String, String)>[];
    for (final ch in mot.split('')) {
      if (_signe.hasMatch(ch) && out.isNotEmpty) {
        final (l, s) = out.last;
        out[out.length - 1] = (l, s + ch);
      } else {
        out.add((ch, ''));
      }
    }
    return [for (final (l, s) in out) ('أإآ'.contains(l) ? 'ا' : l, s)];
  }

  /// La place de la seule lettre du mot qui répond à [ok], si cette lettre n'est qu'une fois
  /// dans le mot (sinon, on ne saurait pas laquelle toucher).
  int? _seule(List<(String, String)> u, bool Function(int) ok) {
    final ix = [for (var i = 0; i < u.length; i++) if (ok(i)) i];
    if (ix.length != 1 || u.length < 2) return null;
    final l = u[ix.first].$1;
    return u.where((x) => x.$1 == l).length == 1 ? ix.first : null;
  }

  /// Une lettre qui allonge la voyelle d'avant : ا après une fatha, ي après une kasra, و après une damma.
  bool _allongeEn(List<(String, String)> u, int k) {
    if (k == 0 || u[k].$2.isNotEmpty) return false;
    final v = _voyelleDe[u[k].$1];
    return v != null && u[k - 1].$2.contains(v);
  }

  /// « Dans ce mot, quelle lettre … ? » : la bonne lettre et deux autres lettres du mot.
  QuestionRevision? _quelleLettre(String titre,
      {required bool Function(List<(String, String)>, int) ok,
      required String prompt,
      required String voix,
      required String cle,
      required String Function(Mot, String) retour}) {
    final candidats = <(Mot, List<(String, String)>, int)>[];
    for (final m in arabe.motsLisibles(connues)) {
      if (!_libre(m)) continue;
      final u = _unites(m.mot);
      final i = _seule(u, (k) => ok(u, k));
      if (i != null) candidats.add((m, u, i));
    }
    if (candidats.isEmpty) return null;
    final (m, u, i) = candidats[r.nextInt(candidats.length)];
    final bonne = u[i].$1;
    final autres = [for (final l in {for (final x in u) x.$1}) if (l != bonne) l]..shuffle(r);
    final opts = [bonne, ...autres.take(2)]..shuffle(r);
    return QuestionRevision(
      titre: titre,
      prompt: prompt,
      voixPrompt: voix,
      affiche: m.mot,
      lettre: arabe.deCaractere(bonne)?.id,
      cle: '$cle:${m.mot}',
      choix: [for (final x in opts) _choix(x, x == bonne, retour: retour(m, bonne), sons: [m.voix])],
    );
  }

  QuestionRevision? _quiSigne(String titre) {
    final chadda = r.nextBool();
    final signe = chadda ? _chadda : _soukoun;
    final nom = chadda ? 'la chadda' : 'le soukoun';
    return _quelleLettre(titre,
        ok: (u, k) => u[k].$2.contains(signe),
        prompt: 'Dans ce mot, quelle lettre porte $nom ?',
        voix: chadda ? 'questions/atelier-qui-chadda.mp3' : 'questions/atelier-qui-soukoun.mp3',
        cle: chadda ? 'qui-chadda' : 'qui-soukoun',
        retour: (m, l) => 'Dans ${m.mot} (« ${m.dit} »), $nom est sur $l.');
  }

  QuestionRevision? _quiAllonge(String titre) => _quelleLettre(titre,
      ok: _allongeEn,
      prompt: 'Dans ce mot, quelle lettre allonge le son ?',
      voix: 'questions/atelier-qui-allonge.mp3',
      cle: 'qui-allonge',
      retour: (m, l) => 'Dans ${m.mot} (« ${m.dit} »), $l allonge le son.');

  QuestionRevision? _soukounChadda(String titre) {
    final chadda = r.nextBool();
    final mots = [
      for (final m in arabe.motsLisibles(connues))
        if (_libre(m) && m.mot.contains(_chadda) == chadda && m.mot.contains(_soukoun) == !chadda) m,
    ];
    if (mots.isEmpty) return null;
    final m = mots[r.nextInt(mots.length)];
    final verite = '${m.mot} a ${chadda ? 'une chadda' : 'un soukoun'} : « ${m.dit} ».';
    return QuestionRevision(
      titre: titre,
      prompt: 'Dans ce mot, vois-tu un soukoun ou une chadda ?',
      voixPrompt: 'questions/atelier-soukoun-chadda.mp3',
      affiche: m.mot,
      lettre: arabe.deCaractere(arabe.lettresDu(m.mot).first)?.id,
      cle: 'soukoun-chadda:${m.mot}',
      choix: [
        _choix('Un soukoun', !chadda, voix: 'questions/atelier-un-soukoun.mp3', retour: verite, sons: [m.voix]),
        _choix('Une chadda', chadda, voix: 'questions/atelier-une-chadda.mp3', retour: verite, sons: [m.voix]),
      ],
    );
  }

  QuestionRevision? _longue(String titre) {
    // Pas ا و ي : أَا ou يِي se liraient mal.
    final c = _cible((x) => !_allonge.containsValue(x.lettre));
    final v = Exercices._v[r.nextInt(3)];
    final w = ([...Exercices._v]..remove(v))[r.nextInt(2)];
    final longue = r.nextBool();
    String court(String x) => c.syllabes[x]!;
    String long(String x) => '${c.syllabes[x]!}${_allonge[x]!}';
    final bonne = longue ? long(v) : court(v);
    final opts = (longue ? [bonne, court(v), court(w)] : [bonne, long(v), long(w)])..shuffle(r);
    return QuestionRevision(
      titre: titre,
      prompt: longue ? 'Touche la syllabe avec une voyelle longue.' : 'Touche la syllabe avec une voyelle courte.',
      voixPrompt: longue ? 'questions/atelier-longue.mp3' : 'questions/atelier-courte.mp3',
      lettre: c.id,
      cle: 'longue:${c.id}$v:$longue',
      choix: [
        for (final x in opts)
          _choix(x, x == bonne,
              retour: '${long(v)} : la voyelle est longue, on tire le son. ${court(v)} : elle est courte.',
              sons: [c.son(v)]),
      ],
    );
  }
}
