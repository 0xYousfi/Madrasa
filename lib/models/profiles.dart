import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'progress.dart';

/// Tranche d'âge d'un enfant (enregistrée pour adapter le parcours plus tard).
enum AgeBand { petits, moyens, grands }

extension AgeBandLabel on AgeBand {
  String get label => switch (this) {
        AgeBand.petits => '3-5 ans',
        AgeBand.moyens => '6-7 ans',
        AgeBand.grands => '8-10 ans',
      };
}

/// Les dessins proposés comme avatars (jamais de photo).
const avatarIds = ['chouette', 'abeille', 'chameau', 'tortue', 'poisson', 'palmier'];

/// Le profil d'un enfant : un prénom ou surnom, une tranche d'âge, un dessin. Rien d'autre.
class ChildProfile {
  const ChildProfile({required this.id, required this.name, required this.age, required this.avatar});

  final String id;
  final String name;
  final AgeBand age;
  final String avatar;

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'age': age.name, 'avatar': avatar};

  factory ChildProfile.fromJson(Map<String, dynamic> j) => ChildProfile(
        id: j['id'] as String,
        name: j['name'] as String,
        age: AgeBand.values.firstWhere((a) => a.name == j['age'], orElse: () => AgeBand.moyens),
        avatar: (j['avatar'] as String?) ?? avatarIds.first,
      );
}

/// Les profils de la famille et le code parent, enregistrés sur l'appareil seulement.
class ProfileStore extends ChangeNotifier {
  static const _profilesKey = 'profils.liste';
  static const _activeKey = 'profils.actif';
  static const _codeKey = 'parent.code';

  /// Nom donné au profil créé avec la progression d'avant les profils.
  static const legacyName = 'Explorateur';

  final List<ChildProfile> _profiles = [];
  String? _activeId;
  String? _code;
  SharedPreferences? _prefs;

  List<ChildProfile> get profiles => List.unmodifiable(_profiles);

  ChildProfile? get active {
    for (final p in _profiles) {
      if (p.id == _activeId) return p;
    }
    return null;
  }

  bool get hasParentCode => _code != null;

  bool checkCode(String code) => _code != null && _code == code;

  Future<void> load() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      final raw = _prefs!.getString(_profilesKey);
      _profiles
        ..clear()
        ..addAll(raw == null
            ? const <ChildProfile>[]
            : (jsonDecode(raw) as List).map((e) => ChildProfile.fromJson(e as Map<String, dynamic>)));
      _activeId = _prefs!.getString(_activeKey);
      _code = _prefs!.getString(_codeKey);
      _migrateLegacyProgress();
    } catch (_) {
      // Sans stockage (navigateur privé…), les profils restent en mémoire.
    }
    notifyListeners();
  }

  /// Avant les profils, la progression était enregistrée sans nom d'enfant.
  /// Elle devient le premier profil : rien n'est perdu.
  void _migrateLegacyProgress() {
    final prefs = _prefs;
    if (prefs == null || _profiles.isNotEmpty || !ProgressStore.hasLegacy(prefs)) return;
    final p = ChildProfile(id: _newId(), name: legacyName, age: AgeBand.moyens, avatar: avatarIds.first);
    ProgressStore.moveLegacyTo(prefs, p.id);
    _profiles.add(p);
    _activeId = p.id;
    _save();
  }

  String _newId() {
    final r = Random();
    String id;
    do {
      id = 'p${r.nextInt(1 << 30).toRadixString(36)}';
    } while (_profiles.any((p) => p.id == id));
    return id;
  }

  ChildProfile add({required String name, required AgeBand age, required String avatar}) {
    final p = ChildProfile(id: _newId(), name: name.trim(), age: age, avatar: avatar);
    _profiles.add(p);
    _save();
    notifyListeners();
    return p;
  }

  void rename(String id, String name) {
    final i = _profiles.indexWhere((p) => p.id == id);
    final n = name.trim();
    if (i < 0 || n.isEmpty) return;
    final p = _profiles[i];
    _profiles[i] = ChildProfile(id: p.id, name: n, age: p.age, avatar: p.avatar);
    _save();
    notifyListeners();
  }

  ChildProfile? byId(String id) {
    for (final p in _profiles) {
      if (p.id == id) return p;
    }
    return null;
  }

  void select(String id) {
    if (_profiles.every((p) => p.id != id)) return;
    _activeId = id;
    _save();
    notifyListeners();
  }

  /// Supprime le profil et toute sa progression.
  void remove(String id) {
    _profiles.removeWhere((p) => p.id == id);
    if (_activeId == id) _activeId = null;
    final prefs = _prefs;
    if (prefs != null) ProgressStore.deleteProfileData(prefs, id);
    _save();
    notifyListeners();
  }

  void setParentCode(String code) {
    _code = code;
    _prefs?.setString(_codeKey, code);
    notifyListeners();
  }

  void _save() {
    _prefs?.setString(_profilesKey, jsonEncode([for (final p in _profiles) p.toJson()]));
    final a = _activeId;
    if (a == null) {
      _prefs?.remove(_activeKey);
    } else {
      _prefs?.setString(_activeKey, a);
    }
  }
}

final profileStore = ProfileStore();
