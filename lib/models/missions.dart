import 'package:shared_preferences/shared_preferences.dart';

import 'progress.dart';

// Les missions du point de vue de la famille (décisions du 10 décembre 2026, recette étape 2).
//
// - Pour l'enfant, le compteur de la carte montre ses bonnes actions **validées** :
//   un nombre qui monte, jamais une dette.
// - Pour le parent, un repère discret apparaît quand des missions s'accumulent
//   (voir [RelanceParent]) : c'est le parent qu'on relance, jamais l'enfant.

/// Les bonnes actions de l'enfant : les missions validées par le parent.
int bonnesActions(ProgressStore store) => store.validatedMissions.length;

/// Des missions attendent la validation du parent : faut-il le lui rappeler ?
class RelanceParent {
  const RelanceParent({required this.enAttente, this.plusAncienne});

  /// À partir de combien de missions en attente on relance le parent.
  static const seuil = 5;

  /// Au-delà de combien de jours d'attente de la plus ancienne on relance le parent.
  static const joursMax = 3;

  static const rien = RelanceParent(enAttente: 0);

  /// Le nombre de missions que l'enfant dit avoir faites et que le parent n'a pas validées.
  final int enAttente;

  /// Le jour où l'enfant a dit avoir fait la plus ancienne (null : inconnu ou aucune).
  final DateTime? plusAncienne;

  /// Depuis combien de jours entiers la plus ancienne attend (0 si inconnu).
  int joursAttente(DateTime now) {
    final d = plusAncienne;
    if (d == null) return 0;
    // En UTC : un changement d'heure ne fait pas perdre un jour.
    return DateTime.utc(now.year, now.month, now.day).difference(DateTime.utc(d.year, d.month, d.day)).inDays;
  }

  /// Le repère du parent s'allume : au moins [seuil] missions, ou la plus ancienne
  /// attend depuis plus de [joursMax] jours.
  bool aRelancer(DateTime now) => enAttente > 0 && (enAttente >= seuil || joursAttente(now) > joursMax);

  /// À partir de la progression enregistrée (étapes faites et leurs dates).
  factory RelanceParent.de(Set<String> done, Map<String, String> dates) {
    final attente = ProgressStore.pendingIn(done);
    DateTime? ancienne;
    for (final id in attente) {
      final d = DateTime.tryParse(dates[ProgressStore.claimKey(id)] ?? '');
      if (d != null && (ancienne == null || d.isBefore(ancienne))) ancienne = d;
    }
    return RelanceParent(enAttente: attente.length, plusAncienne: ancienne);
  }

  /// L'enfant chargé (la carte, l'espace parents).
  factory RelanceParent.duStore(ProgressStore store) => RelanceParent.de(store.done, store.dates);

  /// Un profil, sans le charger (« Qui joue ? »).
  factory RelanceParent.duProfil(SharedPreferences prefs, String profileId) =>
      RelanceParent.de(ProgressStore.doneOf(prefs, profileId), ProgressStore.datesOf(prefs, profileId));

  /// Toute la famille : le total des missions, et la plus ancienne de toutes.
  factory RelanceParent.famille(Iterable<RelanceParent> enfants) {
    var n = 0;
    DateTime? ancienne;
    for (final e in enfants) {
      n += e.enAttente;
      final d = e.plusAncienne;
      if (d != null && (ancienne == null || d.isBefore(ancienne))) ancienne = d;
    }
    return RelanceParent(enAttente: n, plusAncienne: ancienne);
  }

  /// « 1 mission attend votre validation », « 6 missions attendent votre validation ».
  String get phrase => enAttente > 1
      ? '$enAttente missions attendent votre validation'
      : '$enAttente mission attend votre validation';
}
