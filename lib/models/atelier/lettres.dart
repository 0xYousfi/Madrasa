part of '../atelier.dart';

/// Les exercices sur les lettres : écouter, reconnaître, compter les points, deviner…
extension _ExercicesLettres on Exercices {
  static const _nombres = ['Aucun', 'Un', 'Deux', 'Trois'];
  static const _nombresVoix = [
    'questions/atelier-n-0.mp3',
    'questions/atelier-n-1.mp3',
    'questions/atelier-n-2.mp3',
    'questions/atelier-n-3.mp3',
  ];

  String _voixVF(bool vrai) => vrai ? 'questions/atelier-vrai.mp3' : 'questions/atelier-faux.mp3';

  QuestionRevision? _ecouteLettre(String titre) {
    final c = _cible();
    final opts = [c, ..._autres(c, connues.length >= 4 ? 3 : 2, ecoute: true)]..shuffle(r);
    if (opts.length < 2) return null;
    return QuestionRevision(
      titre: titre,
      prompt: 'Écoute, et touche la bonne lettre.',
      voixPrompt: 'questions/atelier-ecoute-lettre.mp3',
      sonApres: c.son('a'),
      lettre: c.id,
      cle: 'ecoute-lettre:${c.id}:${opts.map((x) => x.id).toSet().length}',
      choix: [
        for (final x in opts)
          _choix(x.lettre, x.id == c.id, retour: 'Regarde bien : c\'était ${c.lettre}.', sons: [c.son('a')]),
      ],
    );
  }

  QuestionRevision? _ecouteSyllabe(String titre) {
    final c = _cible();
    final v = Exercices._v[r.nextInt(3)];
    final memeLettre = r.nextBool() || connues.length < 3;
    final opts = memeLettre
        ? [for (final w in Exercices._v) (c, w)]
        : [(c, v), for (final x in _autres(c, 2, ecoute: true)) (x, v)];
    opts.shuffle(r);
    return QuestionRevision(
      titre: titre,
      prompt: 'Écoute, et touche ce que tu entends.',
      voixPrompt: 'questions/atelier-ecoute-syllabe.mp3',
      sonApres: c.son(v),
      lettre: c.id,
      cle: 'ecoute-syllabe:${c.id}$v:$memeLettre',
      choix: [
        for (final (x, w) in opts)
          _choix(x.syllabes[w]!, x.id == c.id && w == v, retour: 'Écoute encore : c\'était ${c.syllabes[v]}.', sons: [c.son(v)]),
      ],
    );
  }

  QuestionRevision? _jumelles(String titre) {
    final familles = <String, List<Lettre>>{};
    for (final x in connues) {
      familles.putIfAbsent(x.famille, () => []).add(x);
    }
    final c = _cible((x) => familles[x.famille]!.length >= 2);
    final opts = [...familles[c.famille]!]..shuffle(r);
    final choix = opts.take(4).toList();
    if (!choix.contains(c)) choix[0] = c;
    choix.shuffle(r);
    return QuestionRevision(
      titre: titre,
      prompt: 'Touche la lettre « ${c.nom} ».',
      voixPrompt: 'questions/atelier-jumelles.mp3',
      sonApres: c.voixNom,
      lettre: c.id,
      cle: 'jumelles:${c.id}',
      choix: [for (final x in choix) _choix(x.lettre, x.id == c.id, retour: 'Regarde les points : c\'était ${c.lettre}.')],
    );
  }

  QuestionRevision? _lire(String titre) {
    final c = _cible();
    final v = Exercices._v[r.nextInt(3)];
    return QuestionRevision(
      titre: titre,
      prompt: 'Comment se lit cette syllabe ?',
      voixPrompt: 'questions/atelier-lire.mp3',
      affiche: c.syllabes[v],
      lettre: c.id,
      cle: 'lire:${c.id}$v',
      choix: [
        for (final w in [...Exercices._v]..shuffle(r))
          _choix(c.dit[w]!, w == v, voix: c.son(w), retour: '${c.syllabes[v]} se lit « ${c.dit[v]} ».', sons: [c.son(v)]),
      ],
    );
  }

  QuestionRevision? _points(String titre) {
    final c = _cible();
    final faux = [for (var n = 0; n <= 3; n++) if (n != c.points) n]..shuffle(r);
    final opts = [c.points, ...faux.take(2)]..sort();
    return QuestionRevision(
      titre: titre,
      prompt: 'Combien de points a cette lettre ?',
      voixPrompt: 'questions/atelier-points.mp3',
      affiche: c.lettre,
      lettre: c.id,
      cle: 'points:${c.id}',
      choix: [
        for (final n in opts)
          _choix(_nombres[n], n == c.points,
              voix: _nombresVoix[n],
              retour: c.points == 0
                  ? '${c.lettre} n\'a aucun point.'
                  : '${c.lettre} a ${_nombres[c.points].toLowerCase()} point${c.points > 1 ? 's' : ''}.'),
      ],
    );
  }

  QuestionRevision? _dessus(String titre) {
    final c = _cible((x) => x.ou != null && !Exercices.pointDedans.contains(x.id));
    final dessus = c.ou == 'dessus';
    return QuestionRevision(
      titre: titre,
      prompt: 'Où ${c.points > 1 ? 'sont les points' : 'est le point'} de cette lettre ?',
      voixPrompt: 'questions/atelier-ou-points.mp3',
      affiche: c.lettre,
      lettre: c.id,
      cle: 'dessus:${c.id}',
      choix: [
        _choix('Dessus', dessus, voix: 'questions/atelier-dessus.mp3', retour: 'Regarde : ${dessus ? 'dessus' : 'dessous'} !'),
        _choix('Dessous', !dessus, voix: 'questions/atelier-dessous.mp3', retour: 'Regarde : ${dessus ? 'dessus' : 'dessous'} !'),
      ],
    );
  }

  QuestionRevision? _nom(String titre) {
    final c = _cible();
    final opts = [c, ..._autres(c, 2, ok: (x) => x.nom != c.nom)];
    final noms = {for (final x in opts) x.nom};
    if (noms.length < opts.length || opts.length < 2) return null;
    opts.shuffle(r);
    return QuestionRevision(
      titre: titre,
      prompt: 'Comment s\'appelle cette lettre ?',
      voixPrompt: 'questions/atelier-nom.mp3',
      affiche: c.lettre,
      lettre: c.id,
      cle: 'nom:${c.id}',
      choix: [for (final x in opts) _choix(x.nom, x.id == c.id, voix: x.voixNom, retour: 'Cette lettre s\'appelle « ${c.nom} ».')],
    );
  }

  QuestionRevision? _devinette(String titre) {
    // ج : sa devinette dirait « point dessous », sa leçon dit « dans son ventre ».
    final c = _cible((x) => !Exercices.pointDedans.contains(x.id));
    final opts = [c, ..._autres(c, 2)]..shuffle(r);
    if (opts.length < 2) return null;
    final pts = c.points == 0 ? 'sans point' : 'avec ${_nombres[c.points].toLowerCase()} point${c.points > 1 ? 's' : ''} ${c.ou}';
    return QuestionRevision(
      titre: titre,
      prompt: 'Devinette : je suis ${c.forme}, $pts. Qui suis-je ?',
      voixPrompt: 'questions/atelier-devinette.mp3',
      sonApres: c.voixDevinette,
      lettre: c.id,
      cle: 'devinette:${c.id}',
      choix: [for (final x in opts) _choix(x.lettre, x.id == c.id, retour: 'C\'était ${c.lettre}, ${c.nom}.')],
    );
  }

  QuestionRevision? _vraiFaux(String titre) {
    final c = _cible();
    final surOu = c.ou != null && !Exercices.pointDedans.contains(c.id) && r.nextBool();
    late final String texte;
    late final String voix;
    late final bool vrai;
    if (surOu) {
      final dit = r.nextBool() ? c.ou! : (c.ou == 'dessus' ? 'dessous' : 'dessus');
      vrai = dit == c.ou;
      texte = '${c.lettre} a ${c.points > 1 ? 'ses points' : 'son point'} $dit.';
      voix = 'questions/atelier-vf-$dit-${c.points > 1 ? 'n' : '1'}.mp3';
    } else {
      final n = r.nextBool() ? c.points : ([0, 1, 2, 3]..remove(c.points))[r.nextInt(3)];
      vrai = n == c.points;
      texte = n == 0 ? '${c.lettre} n\'a aucun point.' : '${c.lettre} a ${_nombres[n].toLowerCase()} point${n > 1 ? 's' : ''}.';
      voix = 'questions/atelier-vf-points-$n.mp3';
    }
    final verite = surOu
        ? '${c.lettre} a ${c.points > 1 ? 'ses points' : 'son point'} ${c.ou}.'
        : (c.points == 0 ? '${c.lettre} n\'a aucun point.' : '${c.lettre} a ${_nombres[c.points].toLowerCase()} point${c.points > 1 ? 's' : ''}.');
    return QuestionRevision(
      titre: titre,
      prompt: 'Vrai ou faux ? $texte',
      voixPrompt: voix,
      sonAvant: c.voixNom,
      lettre: c.id,
      cle: 'vf:$texte',
      choix: [
        _choix('Vrai', vrai, voix: _voixVF(true), retour: 'Regarde bien : $verite'),
        _choix('Faux', !vrai, voix: _voixVF(false), retour: 'Regarde bien : $verite'),
      ],
    );
  }

  QuestionRevision? _intrus(String titre) {
    final familles = <String, List<Lettre>>{};
    for (final x in connues) {
      familles.putIfAbsent(x.famille, () => []).add(x);
    }
    final grandes = [for (final f in familles.values) if (f.length >= 2) f];
    if (grandes.isEmpty || familles.length < 2) return null;
    final f = grandes[r.nextInt(grandes.length)];
    final dehors = [for (final x in connues) if (x.famille != f.first.famille) x];
    final intrus = dehors[r.nextInt(dehors.length)];
    final opts = [...(f.toList()..shuffle(r)).take(3), intrus]..shuffle(r);
    return QuestionRevision(
      titre: titre,
      prompt: 'Laquelle n\'est pas de la même famille ?',
      voixPrompt: 'questions/atelier-intrus.mp3',
      lettre: intrus.id,
      cle: 'intrus:${intrus.id}:${f.first.famille}',
      choix: [
        for (final x in opts)
          _choix(x.lettre, x.id == intrus.id, retour: '${intrus.lettre} est ${intrus.forme} ; les autres sont ${f.first.forme}.'),
      ],
    );
  }

  QuestionRevision? _signe(String titre) {
    final c = _cible();
    final v = Exercices._v[r.nextInt(3)];
    const noms = {'a': 'La fatha', 'i': 'La kasra', 'u': 'La damma'};
    const voix = {'a': 'questions/atelier-fatha.mp3', 'i': 'questions/atelier-kasra.mp3', 'u': 'questions/atelier-damma.mp3'};
    return QuestionRevision(
      titre: titre,
      prompt: 'Quel petit signe vois-tu sur cette lettre ?',
      voixPrompt: 'questions/atelier-signe.mp3',
      affiche: c.syllabes[v],
      lettre: c.id,
      cle: 'signe:${c.id}$v',
      choix: [
        for (final w in Exercices._v)
          _choix(noms[w]!, w == v, voix: voix[w], retour: '${noms[v]} : ${c.syllabes[v]} se lit « ${c.dit[v]} ».', sons: [c.son(v)]),
      ],
    );
  }

  QuestionRevision? _ordre(String titre) {
    final ids = [for (final x in arabe.lettres) x.id];
    final c = _cible((x) {
      final i = ids.indexOf(x.id);
      return i + 1 < ids.length && connues.any((y) => y.id == ids[i + 1]);
    });
    final suivante = arabe.lettre(ids[ids.indexOf(c.id) + 1])!;
    final opts = [suivante, ..._autres(suivante, 2, ok: (x) => x.id != c.id)]..shuffle(r);
    return QuestionRevision(
      titre: titre,
      prompt: 'Dans l\'alphabet, quelle lettre vient juste après ?',
      voixPrompt: 'questions/atelier-ordre.mp3',
      affiche: c.lettre,
      lettre: suivante.id,
      cle: 'ordre:${c.id}',
      choix: [for (final x in opts) _choix(x.lettre, x.id == suivante.id, retour: 'Après ${c.lettre}, il y a ${suivante.lettre}.')],
    );
  }
}
