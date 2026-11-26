import 'package:flutter_test/flutter_test.dart';

import 'package:explorateurs/app_state.dart';

void main() {
  test('Valider la mission fait pousser une feuille', () {
    final state = AppState();
    final before = state.leaves;
    state.claimMission();
    expect(state.missionClaimed, isTrue);
    state.toggleValidation();
    expect(state.missionValidated, isTrue);
    expect(state.leaves, before + 1);
    state.toggleValidation();
    expect(state.leaves, before);
  });
}
