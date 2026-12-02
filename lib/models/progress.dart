import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Étapes terminées par l'enfant qui joue, enregistrées sur l'appareil
/// (elles restent après avoir fermé l'appli). Chaque profil a sa propre progression.
class ProgressStore extends ChangeNotifier {
  static const _doneBase = 'progress.done';
  static const _unlockBase = 'progress.unlockAll';
  static const _lastBase = 'progress.last';
  static const _bases = [_doneBase, _unlockBase, _lastBase];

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

  final Set<String> _done = {};
  bool _unlockAll = false;
  String? _last;
  String? _profileId;
  SharedPreferences? _prefs;

  Set<String> get done => Set.unmodifiable(_done);
  bool get unlockAll => _unlockAll;
  String? get profileId => _profileId;
  SharedPreferences? get prefs => _prefs;

  /// Dernière étape terminée (clé de leçon ou « jeu:… »), pour l'espace parents.
  String? get last => _last;

  String _k(String base) => keyFor(_profileId, base);

  /// Charge la progression du profil donné.
  Future<void> load({String? profileId}) async {
    _profileId = profileId;
    _done.clear();
    _unlockAll = false;
    _last = null;
    try {
      _prefs ??= await SharedPreferences.getInstance();
      _done.addAll(_prefs!.getStringList(_k(_doneBase)) ?? const []);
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
    _prefs?.setStringList(_k(_doneBase), _done.toList());
    _prefs?.setString(_k(_lastBase), key);
    notifyListeners();
  }

  /// Feu vert du parent pour un niveau (sans changer la « dernière étape »).
  void approve(String key) {
    if (_done.add(key)) {
      _prefs?.setStringList(_k(_doneBase), _done.toList());
      notifyListeners();
    }
  }

  void setUnlockAll(bool value) {
    _unlockAll = value;
    _prefs?.setBool(_k(_unlockBase), value);
    notifyListeners();
  }

  void reset() {
    _done.clear();
    _last = null;
    _prefs?.remove(_k(_doneBase));
    _prefs?.remove(_k(_lastBase));
    notifyListeners();
  }
}

final progressStore = ProgressStore();
