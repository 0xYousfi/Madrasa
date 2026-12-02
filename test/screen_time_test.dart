import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:explorateurs/models/screen_time.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<ScreenTimeStore> store(DateTime day) async {
    SharedPreferences.setMockInitialValues({});
    final s = ScreenTimeStore()..now = () => day;
    await s.load();
    return s;
  }

  test('le temps ne compte que quand un enfant joue', () async {
    final s = await store(DateTime(2026, 12, 3, 10));
    s.addSeconds(60);
    expect(s.usedMinutes, 0, reason: 'personne ne joue');
    s.useProfile('adam');
    s.addSeconds(120);
    expect(s.usedMinutes, 2);
    s.pause();
    s.addSeconds(600);
    expect(s.usedMinutes, 2, reason: 'l\'espace parents ne compte pas');
  });

  test('la pause arrive à la limite, le parent peut ajouter du temps', () async {
    final s = await store(DateTime(2026, 12, 3, 10));
    s.setLimit('adam', 10);
    s.useProfile('adam');
    s.addSeconds(9 * 60);
    expect(s.limitReached, isFalse);
    s.addSeconds(60);
    expect(s.limitReached, isTrue);
    s.grantExtra(15);
    expect(s.limitReached, isFalse);
    expect(s.usedMinutesOf('adam'), 10);
  });

  test('sans limite, jamais de pause ; un nouveau jour repart de zéro', () async {
    var day = DateTime(2026, 12, 3, 10);
    SharedPreferences.setMockInitialValues({});
    final s = ScreenTimeStore()..now = () => day;
    await s.load();
    s.useProfile('nour');
    s.addSeconds(3 * 3600);
    expect(s.limitReached, isFalse);
    s.setLimit('nour', 15);
    expect(s.limitReached, isTrue);
    day = DateTime(2026, 12, 4, 9);
    s.addSeconds(15);
    expect(s.usedMinutes, 0);
    expect(s.limitReached, isFalse);
  });

  test('chaque enfant a son propre compteur', () async {
    final s = await store(DateTime(2026, 12, 3, 10));
    s.useProfile('adam');
    s.addSeconds(300);
    s.useProfile('nour');
    expect(s.usedMinutes, 0);
    expect(s.usedMinutesOf('adam'), 5);
  });
}
