import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Étapes terminées, enregistrées sur l'appareil (elles restent après avoir fermé l'appli).
class ProgressStore extends ChangeNotifier {
  static const _doneKey = 'progress.done';
  static const _unlockKey = 'progress.unlockAll';

  final Set<String> _done = {};
  bool _unlockAll = false;
  SharedPreferences? _prefs;

  Set<String> get done => Set.unmodifiable(_done);
  bool get unlockAll => _unlockAll;

  Future<void> load() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      _done
        ..clear()
        ..addAll(_prefs!.getStringList(_doneKey) ?? const []);
      _unlockAll = _prefs!.getBool(_unlockKey) ?? false;
    } catch (_) {
      // Sans stockage (navigateur privé…), la progression reste en mémoire.
    }
    notifyListeners();
  }

  void markDone(String key) {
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
    _prefs?.remove(_doneKey);
    notifyListeners();
  }
}

final progressStore = ProgressStore();
