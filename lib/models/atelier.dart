// Les sortes d'exercices sont des extensions (atelier/*.dart) : on les appelle avec « this. ».
// ignore_for_file: unnecessary_this
import 'dart:math';

import 'arabe.dart';
import 'progress.dart';
import 'revision.dart';
import 'revision_seance.dart';

export 'arabe.dart';

part 'atelier/dire.dart';
part 'atelier/ecriture.dart';
part 'atelier/lettres.dart';
part 'atelier/mots.dart';
part 'atelier/notions.dart';

/// Les ateliers d'arabe : 7 exercices variés sur les lettres déjà vues (docs/arabe/programme.md).
///
/// - Une vingtaine de sortes d'exercices, fabriqués à partir des lettres et des mots
///   (atelier/lettres.dart, atelier/mots.dart), plus les questions écrites à la main.
/// - Jamais deux fois la même question dans un atelier, et l'appli se souvient des dernières
///   questions vues (RevisionStore.vuesAtelier) pour ne pas les reposer trop vite.
/// - Le rappel : 2 exercices sur 7 portent sur les lettres d'avant, celles qui reviennent
///   aujourd'hui d'abord (révision lettre par lettre). Au niveau 3 et après, le rappel ne
///   reprend plus les questions écrites du niveau 1.
/// - Un mot qui a déjà sa question écrite dans l'atelier n'est jamais la cible d'un exercice
///   fabriqué sur le mot (lire, sens, début, notions ; « place », qui demande où est une lettre,
///   reste permis) ; un mot dont la révision des leçons demande le sens n'est jamais tiré en « sens ».
/// - Les notions des niveaux 4 et 5 ont leurs exercices (atelier/notions.dart) : la forme de la
///   lettre selon sa place, le soukoun et la chadda, la voyelle longue.

/// Fabrique les exercices d'un atelier (ou de « Je me souviens »).
class Exercices {
  Exercices(Arabe arabe, this.connues,
      {this.focus = const [], this.voyelles = true, this.atelier, Set<String>? vues, Random? hasard})
      : arabe = arabe.motsPour(atelier),
        r = hasard ?? Random(),
        vues = vues ?? {};

  final Arabe arabe;
  final List<Lettre> connues;
  final List<Lettre> focus;
  final bool voyelles;
  final AtelierDef? atelier;
  final Random r;

  /// Les questions vues récemment : on les évite tant qu'on a mieux.
  final Set<String> vues;

  /// Pendant un exercice de rappel : les lettres d'avant (celles qui reviennent aujourd'hui d'abord).
  bool rappel = false;

  static const _v = ['a', 'i', 'u'];

  /// Les lettres dont le point est dans le ventre (ج, comme le dit sa leçon) : ni « dessus »
  /// ni « dessous », donc jamais dans les questions sur la place des points.
  static const pointDedans = {'jim'};

  static final _motArabe = RegExp('[\u0621-\u0652\u0670]+');

  /// Les mots que visent les questions écrites de cet atelier (ce qu'elles affichent, les mots
  /// arabes de leur question, leur bonne réponse) : on ne fabrique pas d'exercice sur eux.
  late final Set<String> _motsEcrits = _ciblesEcrites();

  Set<String> _ciblesEcrites() {
    final def = atelier;
    if (def == null) return const <String>{};
    return {
      for (final q in arabe.questions)
        if (q.atelier == def.id)
          for (final t in [q.affiche ?? '', q.prompt, if (q.bon >= 0 && q.bon < q.choix.length) q.choix[q.bon]])
            for (final m in _motArabe.allMatches(t)) m.group(0)!,
    };
  }

  /// Un mot qu'un exercice fabriqué peut viser (pas déjà le sujet d'une question écrite).
  bool _libre(Mot m) => !_motsEcrits.contains(m.mot);

  List<Lettre> get _anciennes => [for (final x in connues) if (!focus.contains(x)) x];

  /// La lettre travaillée : une nouvelle, une lettre qui revient aujourd'hui, ou une autre.
  Lettre _cible([bool Function(Lettre)? ok]) {
    bool f(Lettre x) => ok == null || ok(x);
    final dues = {for (final id in revisions.lettresDues()) id};
    final nouv = focus.where(f).toList();
    final rev = connues.where((x) => dues.contains(x.id) && f(x)).toList();
    final anciennes = _anciennes.where(f).toList();
    final tous = connues.where(f).toList();
    final List<Lettre> pioche;
    if (rappel && (rev.isNotEmpty || anciennes.isNotEmpty)) {
      pioche = rev.isNotEmpty && r.nextInt(3) > 0 ? rev : (anciennes.isNotEmpty ? anciennes : rev);
    } else {
      pioche = nouv.isNotEmpty && r.nextInt(3) > 0 ? nouv : (rev.isNotEmpty && r.nextBool() ? rev : tous);
    }
    return pioche[r.nextInt(pioche.length)];
  }

  /// D'autres lettres pour les choix : d'abord de la même famille ; à l'écoute, jamais deux
  /// lettres que la voix dit pareil.
  List<Lettre> _autres(Lettre c, int n, {bool ecoute = false, bool Function(Lettre)? ok}) {
    final pris = [c];
    final candidats = [...connues.where((x) => ok == null || ok(x))]..shuffle(r);
    candidats.sort((a, b) => (a.famille == c.famille ? 0 : 1).compareTo(b.famille == c.famille ? 0 : 1));
    for (final x in candidats) {
      if (pris.length > n) break;
      if (pris.any((p) => p.id == x.id || (ecoute && !arabe.distinctesAlOreille(p, x)))) continue;
      pris.add(x);
    }
    return pris.skip(1).toList();
  }

  ChoixRevision _choix(String texte, bool juste,
          {String? voix, required String retour, List<String> sons = const []}) =>
      ChoixRevision(
        texte: texte,
        juste: juste,
        retour: juste ? 'Bravo !' : retour,
        voix: voix,
        voixRetour: juste ? null : 'questions/atelier-regarde.mp3',
        retourSons: juste ? const [] : sons,
      );

  List<String> _melange(List<String> l) => [...l]..shuffle(r);

  /// Une question de la sorte demandée, ou null si les lettres et les mots ne le permettent pas.
  QuestionRevision? creer(String type, String titre) => switch (type) {
        'ecoute-lettre' => this._ecouteLettre(titre),
        'ecoute-syllabe' => voyelles ? this._ecouteSyllabe(titre) : null,
        'jumelles' => this._jumelles(titre),
        'lire' => voyelles ? this._lire(titre) : null,
        'points' => this._points(titre),
        'dessus' => this._dessus(titre),
        'nom' => this._nom(titre),
        'devinette' => this._devinette(titre),
        'vrai-faux' => this._vraiFaux(titre),
        'intrus' => this._intrus(titre),
        'signe' => voyelles ? this._signe(titre) : null,
        'ordre' => this._ordre(titre),
        'debut' => this._debut(titre),
        'son-debut' => this._sonDebut(titre),
        'sens' => this._sens(titre, lire: false),
        'lire-mot' => this._sens(titre, lire: true),
        'place' => this._place(titre),
        'ecrite' => this._ecrite(titre),
        'forme' => this._forme(titre),
        'forme-lettre' => this._formeLettre(titre),
        'soukoun-chadda' => this._soukounChadda(titre),
        'qui-signe' => this._quiSigne(titre),
        'longue' => voyelles ? this._longue(titre) : null,
        'qui-allonge' => this._quiAllonge(titre),
        _ => null,
      };

  /// Les exercices d'un atelier : des sortes variées, sans doublon, avec du rappel.
  List<QuestionRevision> serie(AtelierDef def, int n) {
    final types = [for (final t in def.types) if (t != 'trace') t];
    final out = <QuestionRevision>[];
    final dans = <String>{};
    final idees = <String>{};
    // Les places du rappel (2 sur 7), et des questions écrites à la main.
    final places = [for (var i = 0; i < n; i++) i]..shuffle(r);
    final rappels = places.take(n >= 5 ? 2 : 0).toSet();
    final ecrites = places.skip(2).take(questionsDe(def).isEmpty ? 0 : 2).toSet();
    final dejaTypes = <String>[];
    for (var i = 0; i < n; i++) {
      rappel = rappels.contains(i);
      QuestionRevision? choisie;
      for (var essai = 0; essai < 40 && choisie == null; essai++) {
        final type = ecrites.contains(i) && essai < 10
            ? 'ecrite'
            : (essai < 20
                ? (_melange(types.where((t) => !dejaTypes.contains(t)).toList()).firstOrNull ?? types[r.nextInt(types.length)])
                : types[r.nextInt(types.length)]);
        QuestionRevision? q;
        try {
          q = creer(type, 'Atelier ${def.titre}');
        } catch (_) {
          q = null; // pas assez de lettres ou de mots pour cette sorte : on en prend une autre
        }
        if (q == null) continue;
        final cle = q.cle ?? q.prompt + (q.affiche ?? '');
        if (dans.contains(cle)) continue;
        // Deux questions qui demandent la même chose (« bâton tout droit » écrite à la main,
        // puis la devinette ; ou deux fois les points de la même lettre) : pas dans la même série.
        final idee = _idee(q);
        if (idee != null && idees.contains(idee) && essai < 35) continue;
        if (idee != null) idees.add(idee);
        if (vues.contains(cle) && essai < 30) continue;
        dans.add(cle);
        dejaTypes.add(type);
        if (dejaTypes.length >= types.length) dejaTypes.clear();
        choisie = q;
      }
      if (choisie != null) out.add(choisie);
    }
    rappel = false;
    return out;
  }

  /// Ce que la question fait chercher, sur quelle lettre : sa forme, ou ses points.
  static String? _idee(QuestionRevision q) {
    final l = q.lettre;
    if (l == null) return null;
    final cle = q.cle ?? '';
    if (cle.startsWith('devinette:') || q.prompt.contains('Qui suis-je')) return 'forme:$l';
    if (cle.startsWith('points:') || cle.startsWith('dessus:') || q.prompt.contains('point')) return 'points:$l';
    return null;
  }

  /// Les questions écrites à la main pour cet atelier.
  List<QuestionEcrite> questionsDe(AtelierDef def) => [for (final q in arabe.questions) if (q.atelier == def.id) q];
}

/// Un atelier pour l'enfant qui joue : ses questions variées, puis « J'écris » (champ
/// « ecriture » de l'atelier, de plus en plus difficile selon le niveau). Chaque élément est
/// un [QuestionRevision] ou un [TraceExercice].
Future<(AtelierDef, List<Object>)?> preparerAtelier(String id, {Random? hasard}) async {
  final a = await Arabe.load();
  final def = a.atelier(id);
  if (def == null) return null;
  final focus = [for (final n in def.nouvelles) a.lettre(n)!];
  final ex = Exercices(a, a.connuesA(def),
      focus: focus, voyelles: def.voyelles, atelier: def, vues: revisions.vuesAtelier(id).toSet(), hasard: hasard);
  final questions = ex.serie(def, a.exercices - 2);
  final ecritures = <TraceExercice>[];
  for (final spec in def.ecriture) {
    try {
      final t = ex.ecrire(spec);
      if (t != null && !ecritures.any((e) => e.cle == t.cle)) ecritures.add(t);
    } catch (_) {
      // Pas de mot assez court avec ces lettres : on passe.
    }
  }
  // « Je dis » : un mot, une syllabe ou une phrase utile, à dire et à comparer au modèle.
  DisExercice? dis;
  if (def.dire.isNotEmpty) {
    try {
      dis = ex.dire(def.dire[ex.r.nextInt(def.dire.length)]);
    } catch (_) {
      dis = null;
    }
  }
  revisions.noterVues(id, [
    for (final q in questions) q.cle ?? q.prompt + (q.affiche ?? ''),
    for (final t in ecritures) t.cle,
    if (dis != null) dis.cle,
  ]);
  // Le « Je dis » se glisse au milieu des questions, pour varier.
  final items = <Object>[...questions];
  if (dis != null) items.insert(items.isEmpty ? 0 : 1 + ex.r.nextInt(items.length), dis);
  return (def, <Object>[...items, ...ecritures]);
}

/// « Je me souviens » : écrire une lettre qui revient aujourd'hui (ou un mot avec elle).
Future<TraceExercice?> ecritureDue(Random r) async {
  try {
    final a = await Arabe.load();
    final connues = a.connuesDe(progressStore.done);
    final dues = {for (final id in revisions.lettresDues()) id};
    final cibles = [for (final l in connues) if (dues.contains(l.id)) l];
    if (cibles.isEmpty) return null;
    final ex = Exercices(a, connues, focus: [cibles[r.nextInt(cibles.length)]], hasard: r);
    final spec = connues.length >= 28 ? 'mot:copie' : (connues.length >= 11 ? 'mot:dessus' : 'lettre:dessus');
    return ex.ecrire(spec);
  } catch (_) {
    return null;
  }
}

/// « Je me souviens » : dire une lettre qui revient aujourd'hui (ou un mot avec elle).
Future<DisExercice?> direDue(Random r) async {
  try {
    final a = await Arabe.load();
    final connues = a.connuesDe(progressStore.done);
    final dues = {for (final id in revisions.lettresDues()) id};
    final cibles = [for (final l in connues) if (dues.contains(l.id)) l];
    if (cibles.isEmpty) return null;
    final ex = Exercices(a, connues, focus: [cibles[r.nextInt(cibles.length)]], hasard: r);
    return ex.dire(connues.length >= 6 ? 'mot' : 'syllabe');
  } catch (_) {
    return null;
  }
}

/// Les sortes de questions de « Je me souviens » sur les lettres qui reviennent. Jamais les
/// modèles de l'atelier (jumelles, points, devinette) : la révision et l'atelier restent séparés.
const typesLettresDues = ['nom', 'ecoute-lettre'];

/// Les lettres qui reviennent aujourd'hui, pour « Je me souviens » : une ou deux questions.
Future<List<QuestionRevision>> questionsLettresDues(Random r, {int max = 2}) async {
  try {
    final a = await Arabe.load();
    return questionsDesLettres(a, a.connuesDe(progressStore.done), revisions.lettresDues(), r, max: max);
  } catch (_) {
    return const [];
  }
}

/// Une question par lettre qui revient ([dues]), parmi les lettres [connues].
List<QuestionRevision> questionsDesLettres(Arabe a, List<Lettre> connues, List<String> dues, Random r, {int max = 2}) {
  final ids = dues.toSet();
  final cibles = [for (final l in connues) if (ids.contains(l.id)) l];
  if (connues.length < 3 || cibles.isEmpty) return const [];
  final out = <QuestionRevision>[];
  for (final l in cibles.take(max)) {
    final ex = Exercices(a, connues, focus: [l], hasard: r);
    for (var essai = 0; essai < 8; essai++) {
      QuestionRevision? q;
      try {
        q = ex.creer(typesLettresDues[r.nextInt(typesLettresDues.length)], 'La lettre ${l.lettre} revient');
      } catch (_) {
        q = null;
      }
      if (q != null && q.lettre == l.id) {
        out.add(q);
        break;
      }
    }
  }
  return out;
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
