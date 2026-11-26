import 'package:flutter/foundation.dart';

/// État partagé de l'appli (en mémoire pour la maquette ;
/// plus tard il sera enregistré sur le serveur).
class AppState extends ChangeNotifier {
  String childName = 'Adam';
  int level = 2;
  int leaves = 14;
  int flowers = 3;
  static const leavesPerFlower = 20;

  /// L'enfant a dit « c'est fait » pour la mission du jour.
  bool missionClaimed = false;

  /// Le parent a validé la mission.
  bool missionValidated = false;

  void claimMission() {
    missionClaimed = true;
    notifyListeners();
  }

  void toggleValidation() {
    missionValidated = !missionValidated;
    leaves += missionValidated ? 1 : -1;
    notifyListeners();
  }
}

final appState = AppState();
