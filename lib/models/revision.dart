import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'progress.dart';

/// « Je me souviens » : la révision espacée des leçons déjà faites.
///
/// Chaque leçon faite a une fiche : sa boîte (0 = à revoir bientôt) et le jour où elle revient.
/// Une bonne réponse l'espace (3, 7, 21 puis 60 jours) ; une erreur la fait revenir le
/// lendemain. Une séance = 3 questions, au plus une proposée par jour sur le chemin.
///
/// Le contrôle (décidé le 8 décembre 2026) : après [seuil] nouvelles leçons sans révision,
/// la leçon suivante attend une séance. Les jeux, la veillée et la bibliothèque ne sont
/// jamais bloqués ; une séance débloque, même avec des erreurs.
class RevisionStore extends ChangeNotifier {
  static const seuil = 3;
  static const parSeance = 3;
  static const intervalles = [1, 3, 7, 21, 60];   // jours, selon la boîte (la boîte 0 : le lendemain)

  String? _memoire;

  static String _jour(DateTime d) => d.toIso8601String().substring(0, 10);

  Map<String, dynamic> get _etat {
    final raw = progressStore.prefs?.getString(_cle) ?? _memoire;
    if (raw == null) return {};
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }

  String get _cle => ProgressStore.keyFor(progressStore.profileId, ProgressStore.revisionBase);

  void _enregistrer(Map<String, dynamic> e, {bool prevenir = true}) {
    _memoire = jsonEncode(e);
    progressStore.prefs?.setString(_cle, _memoire!);
    if (prevenir) notifyListeners();
  }

  /// Les leçons faites (clés sans « : »).
  static List<String> _lecons(Set<String> done) => [for (final k in done) if (!k.contains(':')) k];

  /// Les leçons faites depuis la dernière séance. La première fois, celles déjà faites
  /// comptent comme « connues » : un enfant qui a déjà avancé n'est pas bloqué d'un coup.
  List<String> nouvelles([Set<String>? done]) {
    final lecons = _lecons(done ?? progressStore.done);
    final e = _etat;
    final connues = e['connues'];
    if (connues == null) {
      // Appelé pendant l'affichage : on enregistre sans prévenir.
      _enregistrer({...e, 'connues': lecons}, prevenir: false);
      return const [];
    }
    final set = {for (final x in connues as List) x as String};
    return [for (final l in lecons) if (!set.contains(l)) l];
  }

  /// Le chemin attend une révision avant la prochaine leçon.
  bool get bloque => nouvelles().length >= seuil;

  /// Le jour où une leçon revient : sa fiche, sinon le lendemain du jour où elle a été faite.
  String _retour(String lecon, Map<String, dynamic> fiches, String aujourdhui) {
    final f = fiches[lecon] as Map<String, dynamic>?;
    if (f != null) return f['retour'] as String;
    final fait = progressStore.doneOn(lecon);
    if (fait == null) return aujourdhui;
    return _jour(DateTime.parse(fait).add(const Duration(days: 1)));
  }

  /// Les leçons à réviser aujourd'hui, les plus en retard d'abord.
  List<String> aReviser([DateTime? now]) {
    final aujourdhui = _jour(now ?? DateTime.now());
    final fiches = (_etat['fiches'] as Map<String, dynamic>?) ?? const <String, dynamic>{};
    final dues = [
      for (final l in _lecons(progressStore.done))
        if (_retour(l, fiches, aujourdhui).compareTo(aujourdhui) <= 0) l,
    ]..sort((a, b) => _retour(a, fiches, aujourdhui).compareTo(_retour(b, fiches, aujourdhui)));
    return dues;
  }

  /// Les 3 leçons de la séance : celles qui reviennent aujourd'hui, puis (si le chemin attend)
  /// les leçons les plus récentes.
  List<String> seance([DateTime? now]) {
    final choix = aReviser(now).take(parSeance).toList();
    if (choix.length < parSeance) {
      for (final l in nouvelles().reversed) {
        if (choix.length >= parSeance) break;
        if (!choix.contains(l)) choix.add(l);
      }
    }
    return choix;
  }

  /// La bulle « Je me souviens » sur le chemin : quand le chemin attend, ou quand des leçons
  /// reviennent et qu'aucune séance n'a été faite aujourd'hui.
  bool montrerBulle([DateTime? now]) {
    if (bloque) return true;
    final aujourdhui = _jour(now ?? DateTime.now());
    final journal = (_etat['journal'] as List?) ?? const [];
    if (journal.isNotEmpty && journal.last == aujourdhui) return false;
    return aReviser(now).isNotEmpty;
  }

  /// La boîte d'une leçon : 0 = à revoir bientôt ; plus elle est haute, mieux elle est sue
  /// (la séance pose alors une question plus difficile : models/revision_seance.dart).
  int boite(String lecon) =>
      (((_etat['fiches'] as Map<String, dynamic>?)?[lecon] as Map<String, dynamic>?)?['boite'] as int?) ?? 0;

  /// Les leçons bien ancrées (boîte 3 ou plus : elles ne reviennent qu'après 3 semaines).
  int get ancrees => [
        for (final f in ((_etat['fiches'] as Map<String, dynamic>?) ?? const <String, dynamic>{}).values)
          if (((f as Map<String, dynamic>)['boite'] as int? ?? 0) >= 3) f,
      ].length;

  /// Le nombre de séances déjà faites.
  int get seancesFaites => ((_etat['journal'] as List?) ?? const []).length;

  /// Une réponse donnée pendant la séance.
  void repondre(String lecon, {required bool juste, DateTime? now}) {
    final today = now ?? DateTime.now();
    final e = _etat;
    final fiches = Map<String, dynamic>.from((e['fiches'] as Map<String, dynamic>?) ?? const {});
    final avant = (fiches[lecon] as Map<String, dynamic>?)?['boite'] as int? ?? 0;
    final boite = juste ? (avant + 1).clamp(0, intervalles.length - 1) : 0;
    final jours = juste ? intervalles[boite] : 1;
    fiches[lecon] = {'boite': boite, 'retour': _jour(today.add(Duration(days: jours)))};
    _enregistrer({...e, 'fiches': fiches});
  }

  // ---------- Les lettres arabes (ateliers, « Écoute et touche la lettre ») ----------
  // Chaque lettre a sa fiche, comme une leçon : une erreur la fait revenir le lendemain.

  Map<String, dynamic> get _lettres => (_etat['lettres'] as Map<String, dynamic>?) ?? const <String, dynamic>{};

  int boiteLettre(String id) => ((_lettres[id] as Map<String, dynamic>?)?['boite'] as int?) ?? 0;

  void repondreLettre(String id, {required bool juste, DateTime? now}) {
    final today = now ?? DateTime.now();
    final e = _etat;
    final lettres = Map<String, dynamic>.from(_lettres);
    final avant = (lettres[id] as Map<String, dynamic>?)?['boite'] as int?;
    // Une lettre vue pour la première fois et réussie commence en boîte 1.
    final boite = juste ? ((avant ?? 0) + 1).clamp(0, intervalles.length - 1) : 0;
    lettres[id] = {'boite': boite, 'retour': _jour(today.add(Duration(days: juste ? intervalles[boite] : 1)))};
    _enregistrer({...e, 'lettres': lettres}, prevenir: false);
  }

  /// Les lettres qui reviennent aujourd'hui, les plus en retard d'abord.
  List<String> lettresDues([DateTime? now]) {
    final aujourdhui = _jour(now ?? DateTime.now());
    final l = _lettres;
    String retour(String id) => (l[id] as Map<String, dynamic>)['retour'] as String;
    return [for (final id in l.keys) if (retour(id).compareTo(aujourdhui) <= 0) id]
      ..sort((a, b) => retour(a).compareTo(retour(b)));
  }

  /// Les dernières questions vues dans un atelier (60 au plus) : on évite de les reposer trop vite.
  List<String> vuesAtelier(String atelier) =>
      [for (final x in ((_etat['vues'] as Map<String, dynamic>?)?[atelier] as List?) ?? const []) x as String];

  void noterVues(String atelier, List<String> cles) {
    final e = _etat;
    final vues = Map<String, dynamic>.from((e['vues'] as Map<String, dynamic>?) ?? const {});
    final liste = [...vuesAtelier(atelier), ...cles];
    vues[atelier] = liste.length > 60 ? liste.sublist(liste.length - 60) : liste;
    _enregistrer({...e, 'vues': vues}, prevenir: false);
  }

  /// La séance est finie : le chemin repart, et le parent la voit dans son espace.
  void terminer([DateTime? now]) {
    final e = _etat;
    final journal = [...((e['journal'] as List?) ?? const []), _jour(now ?? DateTime.now())];
    _enregistrer({
      ...e,
      'connues': _lecons(progressStore.done),
      'journal': journal.length > 120 ? journal.sublist(journal.length - 120) : journal,
    });
  }

  /// Les séances faites depuis [depuis] (pour l'espace parents).
  int seancesDepuis(DateTime depuis) {
    final d = _jour(depuis);
    return [for (final j in (_etat['journal'] as List?) ?? const []) if ((j as String).compareTo(d) >= 0) j].length;
  }

  /// Change de profil : la mémoire sans stockage repart à zéro.
  void oublier() {
    _memoire = null;
    notifyListeners();
  }
}

final revisions = RevisionStore();
