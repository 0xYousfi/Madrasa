import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Le temps d'écran par jour, réglé par le parent pour chaque enfant.
/// - Le temps ne compte que quand un enfant joue (après « Qui joue ? »), que l'appli est
///   visible, et hors de l'espace parents.
/// - Quand la limite est atteinte, une pause douce s'affiche ; seul un parent peut ajouter du temps.
/// - Pas de série, pas de reproche : chaque jour repart de zéro.
class ScreenTimeStore extends ChangeNotifier with WidgetsBindingObserver {
  /// Limites proposées au parent, en minutes (0 = sans limite).
  static const choices = [0, 10, 15, 20, 30, 45];

  static const tick = Duration(seconds: 15);

  /// Horloge (remplaçable dans les tests).
  DateTime Function() now = DateTime.now;

  SharedPreferences? _prefs;
  Timer? _timer;
  String? _profileId;
  bool _paused = false;
  bool _visible = true;
  String _day = '';
  int _usedSeconds = 0;
  int _bonusMinutes = 0;

  static String _limitKey(String id) => 'p.$id.ecran.limite';
  static String _dayKey(String id) => 'p.$id.ecran.jour';

  String _today() => now().toIso8601String().substring(0, 10);

  Future<void> load() async {
    try {
      _prefs ??= await SharedPreferences.getInstance();
    } catch (_) {
      // Sans stockage, le temps est compté en mémoire.
    }
  }

  /// À appeler une fois au lancement de l'appli : compte le temps toutes les 15 secondes.
  void start() {
    WidgetsBinding.instance.addObserver(this);
    _timer ??= Timer.periodic(tick, (_) => addSeconds(tick.inSeconds));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _visible = state == AppLifecycleState.resumed;
  }

  /// L'enfant qui joue (null : personne, par exemple sur « Qui joue ? »).
  void useProfile(String? id) {
    _profileId = id;
    _loadDay();
    notifyListeners();
  }

  void _loadDay() {
    _day = _today();
    _usedSeconds = 0;
    _bonusMinutes = 0;
    final id = _profileId;
    final raw = id == null ? null : _prefs?.getString(_dayKey(id));
    if (raw == null) return;
    final parts = raw.split('|');
    if (parts.length == 3 && parts[0] == _day) {
      _usedSeconds = int.tryParse(parts[1]) ?? 0;
      _bonusMinutes = int.tryParse(parts[2]) ?? 0;
    }
  }

  void _saveDay() {
    final id = _profileId;
    if (id == null) return;
    _prefs?.setString(_dayKey(id), '$_day|$_usedSeconds|$_bonusMinutes');
  }

  int limitOf(String profileId) => _prefs?.getInt(_limitKey(profileId)) ?? 0;

  void setLimit(String profileId, int minutes) {
    _prefs?.setInt(_limitKey(profileId), minutes);
    notifyListeners();
  }

  /// Minutes jouées aujourd'hui par un enfant (sans le charger).
  int usedMinutesOf(String profileId) {
    if (profileId == _profileId) return usedMinutes;
    final raw = _prefs?.getString(_dayKey(profileId));
    final parts = raw?.split('|');
    if (parts == null || parts.length != 3 || parts[0] != _today()) return 0;
    return (int.tryParse(parts[1]) ?? 0) ~/ 60;
  }

  int get usedMinutes => _usedSeconds ~/ 60;

  bool get paused => _paused;

  /// La limite du jour est atteinte pour l'enfant qui joue.
  bool get limitReached {
    final id = _profileId;
    if (id == null || _paused) return false;
    final limit = limitOf(id);
    return limit > 0 && _usedSeconds >= (limit + _bonusMinutes) * 60;
  }

  /// L'espace parents (et la porte parentale) ne comptent pas.
  void pause() {
    _paused = true;
    notifyListeners();
  }

  void resume() {
    _paused = false;
    notifyListeners();
  }

  /// Le parent accorde un peu de temps en plus, pour aujourd'hui seulement.
  void grantExtra(int minutes) {
    if (_profileId == null) return;
    _bonusMinutes += minutes;
    _saveDay();
    notifyListeners();
  }

  void addSeconds(int seconds) {
    if (_profileId == null || _paused || !_visible) return;
    if (_today() != _day) _loadDay(); // un nouveau jour : on repart de zéro
    final before = limitReached;
    _usedSeconds += seconds;
    _saveDay();
    if (limitReached != before) notifyListeners();
  }

  /// Efface les réglages d'un profil supprimé.
  void forget(String profileId) {
    _prefs?.remove(_limitKey(profileId));
    _prefs?.remove(_dayKey(profileId));
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}

final screenTime = ScreenTimeStore();
