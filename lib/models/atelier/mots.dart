part of '../atelier.dart';

/// Les exercices sur les mots, et les questions écrites à la main par l'Enseignant d'arabe.
extension _ExercicesMots on Exercices {
  static final _arabe = RegExp('[؀-ۿ]');

  /// Des mots aux sens différents (deux mots peuvent vouloir dire « la maison »).
  List<Mot> _sensDifferents(Mot m, List<Mot> parmi, int n) {
    final pris = [m];
    final memeTheme = [for (final x in parmi) if (x.theme == m.theme) x]..shuffle(r);
    final autres = [...parmi]..shuffle(r);
    for (final x in [...memeTheme, ...autres]) {
      if (pris.length > n) break;
      if (pris.any((p) => p.sens == x.sens || p.mot == x.mot || p.dit == x.dit)) continue;
      pris.add(x);
    }
    return pris;
  }

  QuestionRevision? _debut(String titre) {
    final mots = [for (final m in arabe.motsDebutConnu(connues)) if (_libre(m)) m];
    final c = _cible((x) => mots.any((m) => arabe.lettresDu(m.mot).first == x.lettre));
    final bons = [for (final m in mots) if (arabe.lettresDu(m.mot).first == c.lettre) m];
    final bon = bons[r.nextInt(bons.length)];
    final autres = [for (final m in arabe.mots) if (arabe.lettresDu(m.mot).first != c.lettre) m]..shuffle(r);
    final opts = [bon, ...autres.take(2)]..shuffle(r);
    return QuestionRevision(
      titre: titre,
      prompt: 'Quel mot commence par cette lettre ? Regarde à droite.',
      voixPrompt: 'questions/atelier-debut.mp3',
      affiche: c.lettre,
      lettre: c.id,
      cle: 'debut:${bon.mot}',
      choix: [
        for (final m in opts)
          _choix(m.mot, m == bon, voix: m.voix, retour: 'C\'était ${bon.mot} : « ${bon.dit} », ${bon.sens}.', sons: [bon.voix]),
      ],
    );
  }

  QuestionRevision? _sonDebut(String titre) {
    final mots = [for (final m in arabe.motsDebutConnu(connues)) if (_libre(m)) m];
    final c = _cible((x) => mots.any((m) => arabe.lettresDu(m.mot).first == x.lettre));
    final bons = [for (final m in mots) if (arabe.lettresDu(m.mot).first == c.lettre) m];
    final m = bons[r.nextInt(bons.length)];
    final opts = [c, ..._autres(c, connues.length >= 4 ? 3 : 2, ecoute: true)]..shuffle(r);
    if (opts.length < 2) return null;
    return QuestionRevision(
      titre: titre,
      prompt: 'Écoute ce mot : « ${m.dit} », ${m.sens}. Par quelle lettre commence-t-il ?',
      voixPrompt: 'questions/atelier-son-debut.mp3',
      sonApres: m.voix,
      lettre: c.id,
      cle: 'son-debut:${m.mot}',
      choix: [for (final x in opts) _choix(x.lettre, x.id == c.id, retour: '${m.mot} commence par ${c.lettre}.', sons: [m.voix])],
    );
  }

  /// Le sens d'un mot (on l'entend et on le voit), ou sa lecture (il faut savoir toutes ses lettres).
  /// Jamais sur un mot qui a sa question écrite dans l'atelier ; jamais en « sens » sur un mot
  /// dont la révision des leçons demande déjà le sens (Arabe.sensRevises).
  QuestionRevision? _sens(String titre, {required bool lire}) {
    final parmi = lire ? arabe.motsLisibles(connues) : arabe.motsDebutConnu(connues);
    final cibles = [
      for (final m in parmi)
        if (_libre(m) && (lire || !arabe.sensRevises.contains(m.mot))) m,
    ];
    if (parmi.length < 3 || cibles.isEmpty) return null;
    final m = cibles[r.nextInt(cibles.length)];
    if (lire) {
      final pieges = _pieges(m);
      if (pieges.isNotEmpty) return _lireAvecPieges(titre, m, pieges, parmi);
    }
    final opts = _sensDifferents(m, lire ? parmi : arabe.mots, 2)..shuffle(r);
    if (opts.length < 3) return null;
    return QuestionRevision(
      titre: titre,
      prompt: lire ? 'Comment se lit ce mot ?' : 'Écoute ce mot. Que veut-il dire ?',
      voixPrompt: lire ? 'questions/atelier-lire-mot.mp3' : 'questions/atelier-sens.mp3',
      sonApres: lire ? null : m.voix,
      affiche: m.mot,
      lettre: arabe.deCaractere(arabe.lettresDu(m.mot).first)?.id,
      cle: '${lire ? 'lire-mot' : 'sens'}:${m.mot}',
      choix: [
        for (final x in opts)
          _choix(lire ? x.dit : x.sens, x == m,
              voix: lire ? x.voix : x.voixSens, retour: '${m.mot} se dit « ${m.dit} » : ${m.sens}.', sons: [m.voix]),
      ],
    );
  }

  /// Les pièges de règle d'un mot (a16 à a18) : lu sans ال (« qamar »), le ل dit à tort
  /// devant une lettre solaire (« al-chams »), le tanwin sans son « n » (« kitabou ») ou avec
  /// une autre voyelle (« kitabin »). Vide pour les autres mots.
  List<String> _pieges(Mot m) {
    final d = m.dit;
    final out = switch (m.theme) {
      'al' => [if (d.startsWith('al-')) d.substring(3)],
      'chams' => [
          if (d.contains('-')) 'al-${d.substring(d.indexOf('-') + 1)}',
          if (d.contains('-')) d.substring(d.indexOf('-') + 1),
        ],
      'tanwin' => [
          if (d.endsWith('n')) d.substring(0, d.length - 1),
          if (d.endsWith('oun')) '${d.substring(0, d.length - 3)}in',
          if (d.endsWith('in') || d.endsWith('an')) '${d.substring(0, d.length - 2)}oun',
        ],
      _ => const <String>[],
    };
    return [for (final p in out.toSet()) if (p.isNotEmpty && p != d) p];
  }

  /// « Comment se lit ce mot ? » avec ses pièges de règle. Les pièges n'ont pas de voix : aucun
  /// choix n'est lu, pour que la voix ne donne pas la réponse (on lit les transcriptions).
  QuestionRevision _lireAvecPieges(String titre, Mot m, List<String> pieges, List<Mot> parmi) {
    final textes = [m.dit, ...pieges.take(2)];
    for (final x in _sensDifferents(m, parmi, 2).skip(1)) {
      if (textes.length >= 3) break;
      if (!textes.contains(x.dit)) textes.add(x.dit);
    }
    textes.shuffle(r);
    return QuestionRevision(
      titre: titre,
      prompt: 'Comment se lit ce mot ?',
      voixPrompt: 'questions/atelier-lire-mot.mp3',
      affiche: m.mot,
      lettre: arabe.deCaractere(arabe.lettresDu(m.mot).first)?.id,
      cle: 'lire-mot:${m.mot}',
      choix: [
        for (final t in textes) _choix(t, t == m.dit, retour: '${m.mot} se dit « ${m.dit} » : ${m.sens}.', sons: [m.voix]),
      ],
    );
  }

  QuestionRevision? _place(String titre) {
    // Pas de filtre _libre ici : « place » demande où est une lettre, pas le mot lui-même.
    final mots = arabe.motsLisibles(connues)..shuffle(r);
    for (final m in mots) {
      final ls = arabe.lettresDu(m.mot);
      final uniques = [for (var i = 0; i < ls.length; i++) if (ls.where((x) => x == ls[i]).length == 1) i]..shuffle(r);
      if (uniques.isEmpty || ls.length < 3) continue;
      final i = uniques.first;
      final c = connues.firstWhere((x) => x.lettre == ls[i]);
      final bonne = i == 0 ? 0 : (i == ls.length - 1 ? 2 : 1);
      const places = ['Au début', 'Au milieu', 'À la fin'];
      const voix = ['questions/atelier-au-debut.mp3', 'questions/atelier-au-milieu.mp3', 'questions/atelier-a-la-fin.mp3'];
      return QuestionRevision(
        titre: titre,
        prompt: 'Où est la lettre ${c.lettre} dans ce mot ?',
        voixPrompt: 'questions/atelier-place.mp3',
        sonApres: c.voixNom,
        affiche: m.mot,
        lettre: c.id,
        cle: 'place:${m.mot}:${c.id}',
        choix: [
          for (var k = 0; k < 3; k++) _choix(places[k], k == bonne, voix: voix[k], retour: '${places[bonne]} : ${m.mot} (${m.dit}).'),
        ],
      );
    }
    return null;
  }

  /// Une question écrite à la main : de cet atelier, ou (en rappel) d'un atelier d'avant.
  QuestionRevision? _ecrite(String titre) {
    final def = atelier;
    if (def == null) return null;
    final avant = arabe.jusqua(def).map((a) => a.id).toSet()..remove(def.id);
    // Au niveau 3 et après, le rappel ne reprend plus les questions écrites du niveau 1.
    final ici = arabe.niveaux[def.id];
    if (ici != null && ici >= 3) avant.removeWhere((a) => arabe.niveaux[a] == 1);
    final banque = [
      for (final q in arabe.questions)
        if (rappel ? avant.contains(q.atelier) : q.atelier == def.id) q,
    ];
    if (banque.isEmpty) return null;
    final fraiches = [for (final q in banque) if (!vues.contains('ecrite:${q.id}')) q];
    final q = (fraiches.isNotEmpty ? fraiches : banque)[r.nextInt((fraiches.isNotEmpty ? fraiches : banque).length)];
    final expl = q.explication;
    final ordre = [for (var i = 0; i < q.choix.length; i++) i]..shuffle(r);
    return QuestionRevision(
      titre: titre,
      prompt: q.prompt,
      voixPrompt: q.voix,
      affiche: q.affiche,
      lettre: q.lettre,
      cle: 'ecrite:${q.id}',
      choix: [
        for (final i in ordre)
          ChoixRevision(
            texte: q.choix[i],
            juste: i == q.bon,
            retour: i == q.bon ? 'Bravo ! ${expl[0].toUpperCase()}${expl.substring(1)}' : 'Regarde bien : $expl',
            voix: _arabe.hasMatch(q.choix[i]) ? null : q.voixChoix(i),
            voixRetour: i == q.bon ? q.voixBravo : q.voixRegarde,
          ),
      ],
    );
  }
}
