import 'dart:convert';
import 'dart:math';

import '../content/contenu.dart';
import 'progress.dart';
import 'revision.dart';
import 'revision_seance.dart';

/// Les ateliers d'arabe (docs/arabe/programme.md, agents/enseignant-arabe.md) : des exercices
/// courts, avec la voix, sur les lettres déjà vues. Le contenu est dans assets/arabe/ :
/// lettres.json (les 28 lettres, leurs syllabes, des mots) et ateliers.json (l'ordre du chemin).
///
/// Les sons arabes sont dans medias/audio/arabe/ (servis par R2) : la voix française provisoire,
/// à remplacer par les enregistrements. Tant que [Arabe.voixArabe] est faux, deux lettres que la
/// voix française dit pareil (ح et ه, ق et ك…) ne sont jamais ensemble dans un exercice d'écoute.

class Lettre {
  const Lettre(this.id, this.lettre, this.nom, this.oreille, this.famille, this.lecon, this.syllabes, this.dit);

  final String id;
  final String lettre;
  final String nom;
  final String oreille;
  final String famille;
  final String lecon;

  /// Voyelle (a, i, u) → la syllabe écrite (بَ) et ce qu'on entend (« ba »).
  final Map<String, String> syllabes;
  final Map<String, String> dit;

  String son(String v) => 'arabe/syl-$id-$v.mp3';
  String get voixNom => 'arabe/lettre-$id.mp3';
}

class Mot {
  const Mot(this.mot, this.dit, this.sens);

  final String mot;
  final String dit;
  final String sens;

  String get cle => slug(dit);
  String get voix => 'arabe/mot-$cle.mp3';
  String get voixSens => 'arabe/sens-$cle.mp3';

  static String slug(String s) => s.toLowerCase().replaceAll(RegExp(r'[^a-z]'), '');
}

class AtelierDef {
  const AtelierDef(this.id, this.titre, this.nouvelles, this.voyelles, this.types);

  final String id;
  final String titre;
  final List<String> nouvelles;
  final bool voyelles;
  final List<String> types;

  String get cle => 'atelier:$id';
}

class Arabe {
  Arabe(this.lettres, this.mots, this.ateliers, this.voixArabe, this.reussi, this.exercices);

  final List<Lettre> lettres;
  final List<Mot> mots;
  final List<AtelierDef> ateliers;
  final bool voixArabe;
  final int reussi;
  final int exercices;

  static Future<Arabe>? _cache;
  static Future<Arabe> load() => _cache ??= Future.wait([
        Contenu.texte('assets/arabe/lettres.json'),
        Contenu.texte('assets/arabe/ateliers.json'),
      ]).then((t) => parse(t[0], t[1]));

  static Arabe parse(String lettresJson, String ateliersJson) {
    final l = jsonDecode(lettresJson) as Map<String, dynamic>;
    final a = jsonDecode(ateliersJson) as Map<String, dynamic>;
    Map<String, String> m(Object? x) => {for (final e in (x as Map).entries) e.key as String: e.value as String};
    return Arabe(
      [
        for (final x in l['lettres'] as List)
          Lettre(x['id'], x['lettre'], x['nom'], x['oreille'], x['famille'], x['lecon'], m(x['syllabes']), m(x['dit'])),
      ],
      [for (final x in l['mots'] as List) Mot(x['mot'], x['dit'], x['sens'])],
      [
        for (final x in a['ateliers'] as List)
          AtelierDef(x['id'], x['titre'], [for (final n in x['nouvelles'] as List) n as String], x['voyelles'] as bool,
              [for (final t in x['types'] as List) t as String]),
      ],
      l['voix_arabe'] as bool? ?? false,
      a['reussi'] as int,
      a['exercices'] as int,
    );
  }

  Lettre? lettre(String id) => lettres.where((x) => x.id == id).firstOrNull;
  AtelierDef? atelier(String id) => ateliers.where((x) => x.id == id).firstOrNull;

  /// Les lettres connues à cet atelier : les siennes et celles des ateliers d'avant.
  List<Lettre> connuesA(AtelierDef def) {
    final ids = <String>{};
    for (final a in ateliers) {
      ids.addAll(a.nouvelles);
      if (a.id == def.id) break;
    }
    return [for (final x in lettres) if (ids.contains(x.id)) x];
  }

  /// Les lettres dont la leçon est faite (pour « Je me souviens »).
  List<Lettre> connuesDe(Set<String> done) => [for (final x in lettres) if (done.contains(x.lecon)) x];

  static final _signes = RegExp('[ً-ْٰ]');

  /// Les lettres d'un mot, sans les voyelles ni les signes (أ إ آ comptent comme ا).
  List<String> lettresDu(String mot) => [
        for (final c in mot.replaceAll(_signes, '').replaceAll(RegExp('[أإآ]'), 'ا').split('')) c,
      ];

  /// Les mots que l'enfant peut lire : toutes leurs lettres sont connues.
  List<Mot> motsLisibles(List<Lettre> connues) {
    final ok = {for (final x in connues) x.lettre};
    return [for (final m in mots) if (lettresDu(m.mot).every(ok.contains)) m];
  }

  /// Deux lettres qu'on peut mettre ensemble dans un exercice d'écoute.
  bool distinctesAlOreille(Lettre a, Lettre b) => voixArabe ? a.id != b.id : a.oreille != b.oreille;
}

/// Fabrique les exercices d'un atelier (ou le bonus de « Je me souviens »).
class Exercices {
  Exercices(this.arabe, this.connues, {this.focus = const [], this.voyelles = true, Random? hasard})
      : r = hasard ?? Random();

  final Arabe arabe;
  final List<Lettre> connues;
  final List<Lettre> focus;
  final bool voyelles;
  final Random r;

  static const _v = ['a', 'i', 'u'];

  /// La lettre travaillée : souvent une nouvelle, sinon une lettre qui revient aujourd'hui.
  Lettre _cible([bool Function(Lettre)? ok]) {
    bool f(Lettre x) => ok == null || ok(x);
    final dues = {for (final id in revisions.lettresDues()) id};
    final nouv = focus.where(f).toList();
    final rev = connues.where((x) => dues.contains(x.id) && f(x)).toList();
    final tous = connues.where(f).toList();
    final pioche = nouv.isNotEmpty && r.nextBool() ? nouv : (rev.isNotEmpty && r.nextBool() ? rev : tous);
    return pioche[r.nextInt(pioche.length)];
  }

  /// D'autres lettres pour les choix : d'abord de la même famille ; à l'écoute, jamais deux
  /// lettres que la voix dit pareil.
  List<Lettre> _autres(Lettre c, int n, {bool ecoute = false}) {
    final pris = [c];
    final candidats = [...connues]..shuffle(r);
    candidats.sort((a, b) => (a.famille == c.famille ? 0 : 1).compareTo(b.famille == c.famille ? 0 : 1));
    for (final x in candidats) {
      if (pris.length > n) break;
      if (pris.any((p) => p.id == x.id || (ecoute && !arabe.distinctesAlOreille(p, x)))) continue;
      pris.add(x);
    }
    return pris.skip(1).toList();
  }

  ChoixRevision _choix(String texte, bool juste, Lettre? bonne, {String? voix, String? retour, List<String> sons = const []}) =>
      ChoixRevision(
        texte: texte,
        juste: juste,
        retour: juste ? 'Bravo !' : (retour ?? 'Regarde bien : c\'était ${bonne?.lettre ?? ''}.'),
        voix: voix,
        voixRetour: juste ? null : 'questions/atelier-regarde.mp3',
        retourSons: juste ? const [] : sons,
      );

  QuestionRevision? creer(String type, String titre) {
    switch (type) {
      case 'ecoute-lettre': {
        final c = _cible();
        final opts = [c, ..._autres(c, connues.length >= 4 ? 3 : 2, ecoute: true)]..shuffle(r);
        if (opts.length < 2) return null;
        return QuestionRevision(
          titre: titre,
          prompt: 'Écoute, et touche la bonne lettre.',
          voixPrompt: 'questions/atelier-ecoute-lettre.mp3',
          sonApres: c.son('a'),
          lettre: c.id,
          choix: [for (final x in opts) _choix(x.lettre, x.id == c.id, c, sons: [c.son('a')])],
        );
      }
      case 'ecoute-syllabe': {
        if (!voyelles) return null;
        final c = _cible();
        final v = _v[r.nextInt(3)];
        final memeLettre = r.nextBool() || connues.length < 3;
        final opts = memeLettre
            ? [for (final w in _v) (c, w)]
            : [(c, v), for (final x in _autres(c, 2, ecoute: true)) (x, v)];
        opts.shuffle(r);
        return QuestionRevision(
          titre: titre,
          prompt: 'Écoute, et touche ce que tu entends.',
          voixPrompt: 'questions/atelier-ecoute-syllabe.mp3',
          sonApres: c.son(v),
          lettre: c.id,
          choix: [
            for (final (x, w) in opts)
              _choix(x.syllabes[w]!, x.id == c.id && w == v, c,
                  retour: 'Écoute encore : c\'était ${c.syllabes[v]}.', sons: [c.son(v)]),
          ],
        );
      }
      case 'jumelles': {
        final familles = <String, List<Lettre>>{};
        for (final x in connues) {
          familles.putIfAbsent(x.famille, () => []).add(x);
        }
        final c = _cible((x) => familles[x.famille]!.length >= 2);
        final opts = [...familles[c.famille]!.take(4)]..shuffle(r);
        if (!opts.contains(c)) opts[0] = c;
        return QuestionRevision(
          titre: titre,
          prompt: 'Touche la lettre « ${c.nom} ».',
          voixPrompt: 'questions/atelier-jumelles.mp3',
          sonApres: c.voixNom,
          lettre: c.id,
          choix: [for (final x in opts) _choix(x.lettre, x.id == c.id, c, retour: 'Regarde les points : c\'était ${c.lettre}.')],
        );
      }
      case 'lire': {
        if (!voyelles) return null;
        final c = _cible();
        final v = _v[r.nextInt(3)];
        return QuestionRevision(
          titre: titre,
          prompt: 'Comment se lit cette syllabe ?',
          voixPrompt: 'questions/atelier-lire.mp3',
          affiche: c.syllabes[v],
          lettre: c.id,
          choix: [
            for (final w in [..._v]..shuffle(r))
              _choix(c.dit[w]!, w == v, c, voix: c.son(w), retour: '${c.syllabes[v]} se lit « ${c.dit[v]} ».', sons: [c.son(v)]),
          ],
        );
      }
      case 'debut': {
        final premiere = {for (final m in arabe.mots) m: arabe.lettresDu(m.mot).first};
        final c = _cible((x) => premiere.values.contains(x.lettre));
        final bons = [for (final e in premiere.entries) if (e.value == c.lettre) e.key]..shuffle(r);
        final autres = [for (final e in premiere.entries) if (e.value != c.lettre) e.key]..shuffle(r);
        final opts = [bons.first, ...autres.take(2)]..shuffle(r);
        return QuestionRevision(
          titre: titre,
          prompt: 'Quel mot commence par cette lettre ? Regarde à droite.',
          voixPrompt: 'questions/atelier-debut.mp3',
          affiche: c.lettre,
          lettre: c.id,
          choix: [for (final m in opts) _choix(m.mot, m == bons.first, c, voix: m.voix, retour: 'C\'était ${bons.first.mot} (${bons.first.dit}).')],
        );
      }
      case 'place': {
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
            choix: [
              for (var k = 0; k < 3; k++)
                _choix(places[k], k == bonne, c, voix: voix[k], retour: '${places[bonne]} : ${m.mot} (${m.dit}).'),
            ],
          );
        }
        return null;
      }
      case 'ordre': {
        final ids = [for (final x in arabe.lettres) x.id];
        final c = _cible((x) {
          final i = ids.indexOf(x.id);
          return i + 1 < ids.length && connues.any((y) => y.id == ids[i + 1]);
        });
        final suivante = arabe.lettre(ids[ids.indexOf(c.id) + 1])!;
        final opts = [suivante, ..._autres(suivante, 2).where((x) => x.id != c.id)]..shuffle(r);
        return QuestionRevision(
          titre: titre,
          prompt: 'Dans l\'alphabet, quelle lettre vient juste après ?',
          voixPrompt: 'questions/atelier-ordre.mp3',
          affiche: c.lettre,
          lettre: suivante.id,
          choix: [for (final x in opts) _choix(x.lettre, x.id == suivante.id, suivante, retour: 'Après ${c.lettre}, il y a ${suivante.lettre}.')],
        );
      }
      case 'sens':
      case 'lire-mot': {
        final mots = arabe.motsLisibles(connues)..shuffle(r);
        if (mots.length < 3) return null;
        final m = mots.first;
        final opts = mots.take(3).toList()..shuffle(r);
        final sens = type == 'sens';
        return QuestionRevision(
          titre: titre,
          prompt: sens ? 'Que veut dire ce mot ?' : 'Comment se lit ce mot ?',
          voixPrompt: sens ? 'questions/atelier-sens.mp3' : 'questions/atelier-lire-mot.mp3',
          sonApres: sens ? m.voix : null,
          affiche: m.mot,
          choix: [
            for (final x in opts)
              _choix(sens ? x.sens : x.dit, x == m, null,
                  voix: sens ? x.voixSens : x.voix, retour: '${m.mot} se lit « ${m.dit} » : ${m.sens}.', sons: [m.voix]),
          ],
        );
      }
    }
    return null;
  }

  /// Les exercices d'un atelier : ses types à tour de rôle, dans le désordre.
  List<QuestionRevision> serie(AtelierDef def, int n) {
    final types = [for (final t in def.types) if (t != 'trace') t];
    final out = <QuestionRevision>[];
    var essais = 0;
    while (out.length < n && essais++ < n * 6) {
      if (essais % types.length == 1) types.shuffle(r);
      try {
        final q = creer(types[essais % types.length], 'Atelier ${def.titre}');
        if (q != null) out.add(q);
      } catch (_) {
        // Pas assez de lettres ou de mots pour ce type : on en prend un autre.
      }
    }
    return out;
  }
}

/// « Je trace » : une lettre à tracer au doigt (lib/widgets/tracage.dart).
class TraceExercice {
  const TraceExercice(this.lettre);

  final Lettre lettre;
}

/// Un atelier pour l'enfant qui joue : ses exercices à choix, puis (si l'atelier a le type
/// « trace ») ses lettres nouvelles à tracer, deux au plus. Chaque élément est un
/// [QuestionRevision] ou un [TraceExercice].
Future<(AtelierDef, List<Object>)?> preparerAtelier(String id, {Random? hasard}) async {
  final a = await Arabe.load();
  final def = a.atelier(id);
  if (def == null) return null;
  final focus = [for (final n in def.nouvelles) a.lettre(n)!];
  final ex = Exercices(a, a.connuesA(def), focus: focus, voyelles: def.voyelles, hasard: hasard);
  final traces = def.types.contains('trace') ? [for (final l in focus.take(2)) TraceExercice(l)] : const <TraceExercice>[];
  return (def, <Object>[...ex.serie(def, a.exercices - traces.length), ...traces]);
}

/// Le bonus « Écoute et touche la lettre » de « Je me souviens » (4 lettres apprises au moins).
Future<QuestionRevision?> ecouteLettre(Random r) async {
  final a = await Arabe.load();
  final connues = a.connuesDe(progressStore.done);
  if (connues.length < 4) return null;
  try {
    return Exercices(a, connues, hasard: r).creer('ecoute-lettre', 'Écoute et touche la lettre');
  } catch (_) {
    return null;
  }
}
