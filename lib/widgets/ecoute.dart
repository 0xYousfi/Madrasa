import 'package:flutter/foundation.dart';

/// Une seule voix à la fois dans toute l'appli : vidéo, voix des questions, récitation,
/// histoire, petit bilan… Celui qui commence à jouer arrête le précédent : c'est toujours le
/// dernier son touché qui s'entend.
class Ecoute {
  Ecoute._();

  static Object? _proprietaire;
  static VoidCallback? _arret;

  /// [proprietaire] commence à jouer ; [arret] le fera taire si un autre son démarre ensuite.
  static void prendre(Object proprietaire, VoidCallback arret) {
    final precedent = _arret;
    final autre = !identical(proprietaire, _proprietaire);
    _proprietaire = proprietaire;
    _arret = arret;
    if (autre && precedent != null) {
      try {
        precedent();
      } catch (_) {
        // Le précédent n'est plus là (écran fermé) : rien à arrêter.
      }
    }
  }

  /// [proprietaire] a fini, ou son écran se ferme.
  static void lacher(Object proprietaire) {
    if (identical(proprietaire, _proprietaire)) {
      _proprietaire = null;
      _arret = null;
    }
  }

  /// Faire taire le son en cours (par exemple en quittant un écran).
  static void toutArreter() {
    final arret = _arret;
    _proprietaire = null;
    _arret = null;
    arret?.call();
  }
}
