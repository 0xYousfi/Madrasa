import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../content/contenu.dart';
import 'frise.dart';
import 'game_stats.dart';
import 'journey.dart';
import 'lesson.dart';
import 'progress.dart';
import 'revision.dart';

/// Un trésor (assets/tresors.json) : son nom arabe et français, comment l'obtenir, sa règle.
class Tresor {
  const Tresor({
    required this.id,
    required this.famille,
    required this.ar,
    required this.fr,
    required this.comment,
    required this.regle,
    required this.icone,
    this.lien,
  });

  final String id;
  final String famille;
  final String ar;
  final String fr;

  /// Comment l'obtenir, dit à l'enfant (« Finis ta première leçon. »).
  final String comment;
  final Map<String, dynamic> regle;
  final String icone;

  /// Pour un trésor de découverte : l'écran où aller (« J'y vais »).
  final String? lien;

  factory Tresor.fromJson(Map<String, dynamic> j) => Tresor(
        id: j['id'] as String,
        famille: j['famille'] as String,
        ar: j['ar'] as String,
        fr: j['fr'] as String,
        comment: j['comment'] as String,
        regle: j['regle'] as Map<String, dynamic>,
        icone: j['icone'] as String,
        lien: j['lien'] as String?,
      );

  /// Les voix (tools/voix/questions.py) : l'annonce, et comment l'obtenir.
  String get voixAnnonce => 'questions/tresor-$id.mp3';
  String get voixComment => 'questions/tresor-$id-comment.mp3';
}

class Famille {
  const Famille(this.id, this.titre);
  final String id;
  final String titre;
}

/// Ce que l'appli sait de l'enfant, pour calculer les trésors.
class EtatEnfant {
  const EtatEnfant({
    required this.done,
    required this.evenements,
    required this.jours,
    required this.revisions,
    required this.ancrees,
    required this.sourates,
    required this.niveauJeu,
    required this.universLecon,
    required this.recits,
    required this.pausesParChapitre,
  });

  final Set<String> done;
  final Map<String, int> evenements;
  final int jours;
  final int revisions;
  final int ancrees;
  final int sourates;
  final int niveauJeu;

  /// Leçon → préfixe de son univers (« bon-caractere », « pratique »…).
  final Map<String, String> universLecon;

  /// Récit de la frise → ses épisodes vécus / tous ses épisodes.
  final Map<String, (int, int)> recits;

  /// Chapitre → ses pauses-jeux.
  final Map<String, List<String>> pausesParChapitre;
}

/// La règle d'un trésor : est-il gagné ? (Rien ne se perd : tout se compte au total.)
bool regleOk(Map<String, dynamic> r, EtatEnfant e) {
  final min = (r['min'] as int?) ?? 1;
  switch (r['type']) {
    case 'lecons':
      return e.done.where((k) => !k.contains(':')).length >= min;
    case 'evenement':
      return (e.evenements[r['nom']] ?? 0) >= min;
    case 'revisions':
      return e.revisions >= min;
    case 'missions':
      final univers = r['univers'] as String?;
      return e.done
              .where((k) => k.startsWith('mission:'))
              .map((k) => k.substring(8))
              .where((l) => univers == null || (e.universLecon[l] ?? '') == univers)
              .length >=
          min;
    case 'chapitre':
      return e.done.contains('defi:${r['niveau']}');
    case 'toutes':
      return (r['lecons'] as List).every((l) => e.done.contains(l));
    case 'sourates':
      return e.sourates >= min;
    case 'recit':
      final (vecus, tous) = e.recits[r['recit']] ?? (0, 1);
      return tous > 0 && vecus >= tous;
    case 'ancrees':
      return e.ancrees >= min;
    case 'jours':
      return e.jours >= min;
    case 'pauses':
      return e.done.where((k) => k.startsWith('pause-ok:')).length >= min;
    case 'pauses-chapitre':
      return e.pausesParChapitre.values.any((p) => p.isNotEmpty && p.every((x) => e.done.contains('pause-ok:$x')));
    case 'niveau-jeu':
      return e.niveauJeu >= min;
  }
  return false;
}

/// Les trésors de l'enfant qui joue : gagnés (avec leur date), à annoncer, son préféré,
/// et les petits événements qui comptent (veillée ouverte, frise ouverte…).
/// Enregistré par profil (clé « tresors », ProgressStore.tresorsBase).
class TresorsStore extends ChangeNotifier {
  static Future<(List<Famille>, List<Tresor>)>? _catalogue;

  static Future<(List<Famille>, List<Tresor>)> catalogue() => _catalogue ??= Contenu.texte('assets/tresors.json').then((t) {
        final j = jsonDecode(t) as Map<String, dynamic>;
        return (
          [for (final f in j['familles'] as List) Famille((f as Map)['id'] as String, f['titre'] as String)],
          [for (final x in j['tresors'] as List) Tresor.fromJson(x as Map<String, dynamic>)],
        );
      });

  /// Sans stockage (tests) : la mémoire de chaque profil.
  final Map<String, String> _memoire = {};
  final List<String> _aAnnoncer = [];

  static String _jour(DateTime d) => d.toIso8601String().substring(0, 10);

  String get _cle => ProgressStore.keyFor(progressStore.profileId, ProgressStore.tresorsBase);

  Map<String, dynamic> get _etat {
    final raw = progressStore.prefs?.getString(_cle) ?? _memoire[_cle];
    if (raw == null) return {};
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }

  void _enregistrer(Map<String, dynamic> e, {bool prevenir = true}) {
    final texte = jsonEncode(e);
    _memoire[_cle] = texte;
    progressStore.prefs?.setString(_cle, texte);
    if (prevenir) notifyListeners();
  }

  /// Les trésors d'un profil, sans le charger (espace parents).
  static Map<String, String> gagnesDe(ProgressStore store) {
    final raw = store.prefs?.getString(ProgressStore.keyFor(store.profileId, ProgressStore.tresorsBase));
    if (raw == null) return {};
    try {
      final g = (jsonDecode(raw) as Map<String, dynamic>)['gagnes'] as Map<String, dynamic>? ?? const {};
      return {for (final e in g.entries) e.key: e.value as String};
    } catch (_) {
      return {};
    }
  }

  /// Trésor → jour où il a été gagné.
  Map<String, String> get gagnes => {
        for (final e in ((_etat['gagnes'] as Map<String, dynamic>?) ?? const <String, dynamic>{}).entries)
          e.key: e.value as String,
      };

  String? get prefere => _etat['prefere'] as String?;

  void choisirPrefere(String? id) => _enregistrer({..._etat, 'prefere': id});

  /// Le prochain trésor à annoncer (un seul à la fois), ou null.
  String? get prochaineAnnonce => _aAnnoncer.isEmpty ? null : _aAnnoncer.first;

  void annonce(String id) {
    _aAnnoncer.remove(id);
    notifyListeners();
  }

  Map<String, int> get _evenements => {
        for (final e in ((_etat['evenements'] as Map<String, dynamic>?) ?? const <String, dynamic>{}).entries)
          e.key: e.value as int,
      };

  /// Un petit événement qui compte pour un trésor (« veillee », « frise », « papi-fin »…).
  /// [parJour] : compté une seule fois par jour (une veillée, un coucher, un bilan).
  Future<void> noter(String evenement, {bool parJour = false, DateTime? now}) async {
    if (progressStore.profileId == null) return;
    final e = _etat;
    if (parJour) {
      final jour = _jour(now ?? DateTime.now());
      final derniers = Map<String, dynamic>.from((e['derniers'] as Map?) ?? const {});
      if (derniers[evenement] == jour) return;
      derniers[evenement] = jour;
      e['derniers'] = derniers;
    }
    final ev = _evenements;
    ev[evenement] = (ev[evenement] ?? 0) + 1;
    _enregistrer({...e, 'evenements': ev}, prevenir: false);
    await verifier();
  }

  int evenement(String nom) => _evenements[nom] ?? 0;

  /// Revenu sur l'accueil : on regarde s'il reste un trésor à annoncer.
  void rappeler() {
    if (_aAnnoncer.isNotEmpty) Future.delayed(const Duration(milliseconds: 400), notifyListeners);
  }

  String? _profil;

  /// Branché au démarrage (main.dart) : la progression, les révisions et les jeux font gagner des trésors.
  void brancher() {
    progressStore.addListener(_progression);
    revisions.addListener(verifier);
    gameStats.addListener(verifier);
    _progression();
  }

  void _progression() {
    final id = progressStore.profileId;
    if (id != _profil) {
      _profil = id;
      changerDeProfil();
    }
    if (id == null) return;
    jourVenu();
    // Le petit bilan terminé, l'intention choisie : une fois par jour chacun.
    if (progressStore.bilanFinished()) noter('bilan', parJour: true);
    if (progressStore.intentionChosenOn(DateTime.now()) != null) noter('intention', parJour: true);
    verifier();
  }

  /// Aujourd'hui, l'enfant est venu (compté une fois par jour, au total).
  void jourVenu([DateTime? now]) {
    final e = _etat;
    final jour = _jour(now ?? DateTime.now());
    final jours = [for (final j in (e['jours'] as List?) ?? const []) j as String];
    if (jours.contains(jour)) return;
    _enregistrer({...e, 'jours': [...jours, jour]}, prevenir: false);
  }

  int get joursVenus => ((_etat['jours'] as List?) ?? const []).length;

  bool _enCours = false;
  bool _encore = false;

  /// Calcule les trésors gagnés ; les nouveaux sont gardés, et annoncés un par un.
  Future<void> verifier() async {
    if (progressStore.profileId == null) return;
    if (_enCours) {
      _encore = true;
      return;
    }
    _enCours = true;
    try {
      final (_, tous) = await catalogue();
      final etat = await _etatEnfant();
      final deja = gagnes;
      final nouveaux = [for (final t in tous) if (!deja.containsKey(t.id) && regleOk(t.regle, etat)) t.id];
      if (nouveaux.isEmpty) return;
      final jour = _jour(DateTime.now());
      _enregistrer({
        ..._etat,
        'gagnes': {...deja, for (final id in nouveaux) id: jour},
      }, prevenir: false);
      _aAnnoncer.addAll(nouveaux.where((id) => !_aAnnoncer.contains(id)));
      notifyListeners();
    } catch (_) {
      // Contenu illisible (tests sans contenu) : on réessaiera plus tard.
    } finally {
      _enCours = false;
      if (_encore) {
        _encore = false;
        verifier();
      }
    }
  }

  Future<EtatEnfant> _etatEnfant() async {
    final done = progressStore.done;
    final lecons = await LessonRepository.all();
    final frise = await Frise.load();
    final levels = await JourneyRepository.levels();
    return EtatEnfant(
      done: done,
      evenements: _evenements,
      jours: joursVenus,
      revisions: revisions.seancesFaites,
      ancrees: revisions.ancrees,
      sourates: {for (final l in lecons) if (l.surah != null && done.contains(l.id)) l.surah}.length,
      niveauJeu: [for (final g in GameStats.maxLevels.keys) gameStats.niveauAtteint(g)].fold(0, (a, b) => a > b ? a : b),
      universLecon: {for (final l in lecons) l.id: l.universe.replaceAll('_', '-')},
      recits: {
        for (final s in frise.strands) s.id: (s.episodes.where((e) => e.isLived(done)).length, s.episodes.length),
      },
      pausesParChapitre: {
        for (final l in levels) l.id: [for (final s in l.steps) if (s.pause != null) s.pause!],
      },
    );
  }

  /// Change de profil : on oublie ce qui restait à annoncer.
  void changerDeProfil() {
    _aAnnoncer.clear();
  }
}

final tresors = TresorsStore();
