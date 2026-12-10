import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Étapes terminées par l'enfant qui joue, enregistrées sur l'appareil
/// (elles restent après avoir fermé l'appli). Chaque profil a sa propre progression.
class ProgressStore extends ChangeNotifier {
  static const _doneBase = 'progress.done';
  static const _unlockBase = 'progress.unlockAll';
  static const _lastBase = 'progress.last';
  static const _datesBase = 'progress.dates';
  static const _treeSeenBase = 'arbre.vu';
  static const _gamesBase = 'jeux';   // les jeux de l'esprit (models/game_stats.dart)
  static const _intentionBase = 'intention';   // la bonne intention choisie au petit bilan du soir
  static const _veilleeBase = 'veillee';   // où en est l'enfant dans le Coran, les histoires et le bilan du soir
  static const _openedBase = 'progress.opened';   // les niveaux déjà ouverts : ils ne se referment jamais
  static const revisionBase = 'revision';   // « Je me souviens » (models/revision.dart)
  static const tresorsBase = 'tresors';   // les trésors (models/tresors.dart)
  static const _bases = [
    _doneBase, _unlockBase, _lastBase, _datesBase, _treeSeenBase, _gamesBase, _intentionBase, _veilleeBase,
    _openedBase, revisionBase, tresorsBase,
  ];

  /// L'enfant dit avoir fait la mission d'une leçon.
  static String claimKey(String lessonId) => 'mission-faite:$lessonId';

  /// Le parent a validé la mission d'une leçon (une fleur sur l'arbre).
  static String missionKey(String lessonId) => 'mission:$lessonId';

  /// Clé d'enregistrement d'un profil : « p.<profil>.progress.done »…
  /// Sans profil (avant les profils), la clé d'origine.
  static String keyFor(String? profileId, String base) =>
      profileId == null ? base : 'p.$profileId.$base';

  /// Une progression d'avant les profils existe-t-elle ?
  static bool hasLegacy(SharedPreferences prefs) => _bases.any(prefs.containsKey);

  /// Range la progression d'avant les profils sous le profil donné.
  static void moveLegacyTo(SharedPreferences prefs, String profileId) {
    final done = prefs.getStringList(_doneBase);
    final unlock = prefs.getBool(_unlockBase);
    final last = prefs.getString(_lastBase);
    final dates = prefs.getString(_datesBase);
    if (dates != null) prefs.setString(keyFor(profileId, _datesBase), dates);
    if (done != null) prefs.setStringList(keyFor(profileId, _doneBase), done);
    if (unlock != null) prefs.setBool(keyFor(profileId, _unlockBase), unlock);
    if (last != null) prefs.setString(keyFor(profileId, _lastBase), last);
    for (final b in _bases) {
      prefs.remove(b);
    }
  }

  /// Efface toute la progression d'un profil.
  static void deleteProfileData(SharedPreferences prefs, String profileId) {
    for (final b in _bases) {
      prefs.remove(keyFor(profileId, b));
    }
  }

  /// Étapes terminées d'un profil, sans le charger (pour l'écran « Qui joue ? »).
  static Set<String> doneOf(SharedPreferences prefs, String profileId) =>
      (prefs.getStringList(keyFor(profileId, _doneBase)) ?? const <String>[]).toSet();

  /// Les dates (AAAA-MM-JJ) d'un profil, sans le charger (models/missions.dart).
  static Map<String, String> datesOf(SharedPreferences prefs, String profileId) {
    try {
      return Map<String, String>.from(jsonDecode(prefs.getString(keyFor(profileId, _datesBase)) ?? '{}') as Map);
    } catch (_) {
      return const {};
    }
  }

  final Set<String> _done = {};
  final Set<String> _opened = {};

  /// Date (AAAA-MM-JJ) à laquelle chaque étape a été terminée, pour « cette semaine ».
  final Map<String, String> _dates = {};
  bool _unlockAll = false;
  String? _last;
  String? _profileId;
  SharedPreferences? _prefs;

  Set<String> get done => Set.unmodifiable(_done);

  /// Les niveaux que l'enfant a déjà ouverts (voir `journeyOf` dans journey.dart).
  Set<String> get openedLevels => Set.unmodifiable(_opened);

  /// Retient des niveaux ouverts. Rien ne se redessine : c'est une mémoire, pas un changement.
  void rememberOpened(Iterable<String> levelIds) {
    final before = _opened.length;
    _opened.addAll(levelIds);
    if (_opened.length != before) _prefs?.setStringList(_k(_openedBase), _opened.toList());
  }
  bool get unlockAll => _unlockAll;
  String? get profileId => _profileId;
  SharedPreferences? get prefs => _prefs;

  /// Dernière étape terminée (clé de leçon ou « jeu:… »), pour l'espace parents.
  String? get last => _last;

  String _k(String base) => keyFor(_profileId, base);

  /// Le jour (AAAA-MM-JJ) où une étape a été terminée.
  String? doneOn(String key) => _dates[key];
  Map<String, String> get dates => Map.unmodifiable(_dates);

  /// Charge la progression du profil donné.
  Future<void> load({String? profileId}) async {
    _profileId = profileId;
    _done.clear();
    _opened.clear();
    _dates.clear();
    _unlockAll = false;
    _last = null;
    _memIntention = null;
    _memVeillee = null;
    try {
      _prefs ??= await SharedPreferences.getInstance();
      _done.addAll(_prefs!.getStringList(_k(_doneBase)) ?? const []);
      _opened.addAll(_prefs!.getStringList(_k(_openedBase)) ?? const []);
      final dates = _prefs!.getString(_k(_datesBase));
      if (dates != null) {
        _dates.addAll((jsonDecode(dates) as Map<String, dynamic>).map((k, v) => MapEntry(k, v as String)));
      }
      _unlockAll = _prefs!.getBool(_k(_unlockBase)) ?? false;
      _last = _prefs!.getString(_k(_lastBase));
    } catch (_) {
      // Sans stockage (navigateur privé…), la progression reste en mémoire.
    }
    notifyListeners();
  }

  /// Passe à la progression d'un autre enfant.
  Future<void> useProfile(String? profileId) => load(profileId: profileId);

  void markDone(String key) {
    _done.add(key);
    _last = key;
    _stamp(key);
    _prefs?.setStringList(_k(_doneBase), _done.toList());
    _prefs?.setString(_k(_lastBase), key);
    notifyListeners();
  }

  static String _day(DateTime d) => d.toIso8601String().substring(0, 10);

  void _stamp(String key) {
    _dates.putIfAbsent(key, () => _day(DateTime.now()));
    _prefs?.setString(_k(_datesBase), jsonEncode(_dates));
  }

  /// Étapes terminées depuis une date (pour « +3 feuilles cette semaine »).
  Set<String> doneSince(DateTime since) {
    final from = _day(since);
    return {
      for (final k in _done)
        if (_dates[k] != null && _dates[k]!.compareTo(from) >= 0) k,
    };
  }

  // ---------- Pauses-jeu ----------

  /// Une pause-jeu ne compte comme faite que gagnée : elle ouvre alors la suite du chemin
  /// et donne une étoile. Ratée, l'enfant rejoue (le niveau s'adoucit après 2 échecs).
  void markPause(String pause, {required bool ok}) {
    if (!ok) return;
    _done.add('pause-ok:$pause');
    markDone('pause:$pause');
  }

  bool pauseWon(String pause) => _done.contains('pause-ok:$pause');

  // ---------- Missions ----------

  bool isClaimed(String lessonId) =>
      _done.contains(claimKey(lessonId)) || _done.contains(missionKey(lessonId));
  bool isValidated(String lessonId) => _done.contains(missionKey(lessonId));

  /// Missions que l'enfant dit avoir faites, en attente du parent.
  List<String> get pendingMissions => pendingIn(_done);

  static List<String> pendingIn(Set<String> done) => [
        for (final k in done)
          if (k.startsWith('mission-faite:') && !done.contains('mission:${k.substring(14)}')) k.substring(14),
      ];

  /// Missions validées par le parent.
  List<String> get validatedMissions => [
        for (final k in _done)
          if (k.startsWith('mission:')) k.substring(8),
      ];

  void claimMission(String lessonId) => _addFlag(claimKey(lessonId));

  void validateMission(String lessonId) => validateMissions([lessonId]);

  /// Le parent valide plusieurs missions d'un coup (« Tout valider », « Valider la sélection »).
  void validateMissions(Iterable<String> lessonIds) {
    final avant = _done.length;
    for (final id in lessonIds) {
      _done.add(claimKey(id));
      if (_done.add(missionKey(id))) _dates.putIfAbsent(missionKey(id), () => _day(DateTime.now()));
    }
    if (_done.length == avant) return;
    _prefs?.setString(_k(_datesBase), jsonEncode(_dates));
    _prefs?.setStringList(_k(_doneBase), _done.toList());
    notifyListeners();
  }

  void cancelValidation(String lessonId) {
    if (_done.remove(missionKey(lessonId))) {
      _prefs?.setStringList(_k(_doneBase), _done.toList());
      notifyListeners();
    }
  }

  void _addFlag(String key) {
    if (_done.add(key)) {
      _stamp(key);
      _prefs?.setStringList(_k(_doneBase), _done.toList());
      notifyListeners();
    }
  }

  /// Feu vert du parent pour un niveau (sans changer la « dernière étape »).
  void approve(String key) => _addFlag(key);

  void setUnlockAll(bool value) {
    _unlockAll = value;
    _prefs?.setBool(_k(_unlockBase), value);
    notifyListeners();
  }

  /// Nombre de feuilles que l'enfant a déjà vues sur « Mon arbre »
  /// (les nouvelles poussent sous ses yeux). Null : jamais ouvert.
  int? get treeSeen => _prefs?.getInt(_k(_treeSeenBase));

  void setTreeSeen(int leaves) => _prefs?.setInt(_k(_treeSeenBase), leaves);

  // ---------- La bonne intention du soir ----------

  /// {"jour": AAAA-MM-JJ du soir où elle a été choisie, "id": …, "fait": bool}
  Map<String, dynamic>? get _intention {
    final raw = _prefs?.getString(_k(_intentionBase)) ?? _memIntention;
    if (raw == null) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  String? _memIntention;

  void _saveIntention(Map<String, dynamic> v) {
    _memIntention = jsonEncode(v);
    _prefs?.setString(_k(_intentionBase), _memIntention!);
    notifyListeners();
  }

  /// L'enfant choisit ce soir sa bonne intention pour demain.
  void chooseIntention(String id, {DateTime? now}) =>
      _saveIntention({'jour': _day(now ?? DateTime.now()), 'id': id, 'fait': false});

  /// L'intention choisie ce soir (pour la montrer encore au bilan).
  String? intentionChosenOn(DateTime day) {
    final i = _intention;
    return i != null && i['jour'] == _day(day) ? i['id'] as String? : null;
  }

  /// L'intention du jour : celle choisie hier soir.
  String? intentionFor(DateTime today) => intentionChosenOn(today.subtract(const Duration(days: 1)));

  bool get intentionDone => _intention?['fait'] == true;

  void markIntentionDone() {
    final i = _intention;
    if (i != null) _saveIntention({...i, 'fait': true});
  }

  // ---------- La veillée : ce qui passe ce soir ----------

  /// Les étapes du petit bilan à faire pour qu'il passe à la suite le lendemain.
  static const bilanSteps = ['coeur', 'parler', 'intention'];

  String? _memVeillee;

  Map<String, dynamic> get _veillee {
    final raw = _prefs?.getString(_k(_veilleeBase)) ?? _memVeillee;
    if (raw == null) return {};
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }

  void _saveVeillee(Map<String, dynamic> v, {bool notify = false}) {
    _memVeillee = jsonEncode(v);
    _prefs?.setString(_k(_veilleeBase), _memVeillee!);
    if (notify) notifyListeners();
  }

  /// Le numéro de ce qui passe ce soir pour [kind] (« coran », « histoire », « bilan ») :
  /// on avance d'un cran à chaque nouveau soir où l'enfant ouvre cette veillée. Le bilan,
  /// lui, n'avance que s'il a été terminé (voir [bilanSteps]) : sinon, la même question revient.
  /// Ne prévient pas les écouteurs (appelé pendant l'affichage).
  int nightlyItem(String kind, [DateTime? now]) {
    final today = _day(now ?? DateTime.now());
    final all = _veillee;
    final cur = (all[kind] as Map<String, dynamic>?) ?? const <String, dynamic>{};
    final i = (cur['i'] as int?) ?? 0;
    if (cur['jour'] == today) return i;
    final advance = cur['jour'] != null && (kind != 'bilan' || cur['fait'] == true);
    final next = advance ? i + 1 : i;
    _saveVeillee({...all, kind: {'i': next, 'jour': today, 'fait': false, 'etapes': <String>[]}});
    return next;
  }

  /// L'histoire que Papi raconte ce soir : la première de [queue] (les épisodes déjà vécus,
  /// dans l'ordre du chemin) qu'il n'a pas encore racontée. Elle reste la même toute la soirée ;
  /// null quand il a déjà tout raconté (on lit alors une histoire bonus).
  String? papiStory(List<String> queue, [DateTime? now]) {
    final today = _day(now ?? DateTime.now());
    final all = _veillee;
    final cur = (all['papi'] as Map<String, dynamic>?) ?? const <String, dynamic>{};
    final told = {for (final e in (cur['racontees'] as List? ?? const [])) e as String};
    // Une soirée « sans histoire » ne bloque pas : une leçon faite ensuite en débloque une.
    if (cur['jour'] == today && cur['id'] != null) return cur['id'] as String?;
    String? next;
    for (final id in queue) {
      if (!told.contains(id)) {
        next = id;
        break;
      }
    }
    _saveVeillee({
      ...all,
      'papi': {'jour': today, 'id': next, 'racontees': [...told, if (next != null) next]},
    });
    return next;
  }

  /// Ce que Papi racontera ce soir, sans rien enregistrer (pour l'annoncer sur le chemin).
  String? papiNext(List<String> queue, [DateTime? now]) {
    final cur = (_veillee['papi'] as Map<String, dynamic>?) ?? const <String, dynamic>{};
    if (cur['jour'] == _day(now ?? DateTime.now()) && cur['id'] != null) return cur['id'] as String?;
    final told = {for (final e in (cur['racontees'] as List? ?? const [])) e as String};
    for (final id in queue) {
      if (!told.contains(id)) return id;
    }
    return null;
  }

  /// Les étapes du bilan déjà faites ce soir.
  Set<String> bilanDone([DateTime? now]) {
    final b = _veillee['bilan'] as Map<String, dynamic>?;
    if (b == null || b['jour'] != _day(now ?? DateTime.now())) return {};
    return {for (final e in (b['etapes'] as List? ?? const [])) e as String};
  }

  bool bilanFinished([DateTime? now]) {
    final b = _veillee['bilan'] as Map<String, dynamic>?;
    return b != null && b['jour'] == _day(now ?? DateTime.now()) && b['fait'] == true;
  }

  /// Une étape du bilan est faite ; quand toutes le sont, le bilan est terminé.
  void bilanStep(String step, [DateTime? now]) {
    nightlyItem('bilan', now);
    final all = _veillee;
    final b = Map<String, dynamic>.from(all['bilan'] as Map);
    final steps = {for (final e in (b['etapes'] as List? ?? const [])) e as String, step};
    b['etapes'] = steps.toList();
    b['fait'] = bilanSteps.every(steps.contains);
    _saveVeillee({...all, 'bilan': b}, notify: true);
  }

  void reset() {
    _prefs?.remove(_k(_veilleeBase));
    _memVeillee = null;
    _prefs?.remove(_k(_intentionBase));
    _memIntention = null;
    _prefs?.remove(_k(_treeSeenBase));
    _done.clear();
    _dates.clear();
    _last = null;
    _prefs?.remove(_k(_doneBase));
    _prefs?.remove(_k(_lastBase));
    _prefs?.remove(_k(_datesBase));
    notifyListeners();
  }
}

final progressStore = ProgressStore();
