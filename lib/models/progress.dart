import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Étapes terminées, enregistrées sur l'appareil (elles restent après avoir fermé l'appli).
class ProgressStore extends ChangeNotifier {
  static const _doneKey = 'progress.done';
  static const _unlockKey = 'progress.unlockAll';
  static const _lastKey = 'progress.last';

  final Set<String> _done = {};
  bool _unlockAll = false;
  String? _last;
  SharedPreferences? _prefs;

  Set<String> get done => Set.unmodifiable(_done);
  bool get unlockAll => _unlockAll;

  /// Dernière étape terminée (clé de leçon ou « jeu:… »), pour l'espace parents.
  String? get last => _last;

  Future<void> load() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      _done
        ..clear()
        ..addAll(_prefs!.getStringList(_doneKey) ?? const []);
      _unlockAll = _prefs!.getBool(_unlockKey) ?? false;
      _last = _prefs!.getString(_lastKey);
    } catch (_) {
      // Sans stockage (navigateur privé…), la progression reste en mémoire.
    }
    notifyListeners();
  }

  void markDone(String key) {
    _done.add(key);
    _last = key;
    _prefs?.setStringList(_doneKey, _done.toList());
    _prefs?.setString(_lastKey, key);
    notifyListeners();
  }

  /// Feu vert du parent pour un niveau (sans changer la « dernière étape »).
  void approve(String key) {
    if (_done.add(key)) {
      _prefs?.setStringList(_doneKey, _done.toList());
      notifyListeners();
    }
  }

  void setUnlockAll(bool value) {
    _unlockAll = value;
    _prefs?.setBool(_unlockKey, value);
    notifyListeners();
  }

  void reset() {
    _done.clear();
    _last = null;
    _prefs?.remove(_doneKey);
    _prefs?.remove(_lastKey);
    notifyListeners();
  }
}

final progressStore = ProgressStore();
