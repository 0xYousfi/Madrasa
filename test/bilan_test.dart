import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:explorateurs/models/bilan.dart';
import 'package:explorateurs/models/progress.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Le petit bilan du soir : chaque texte a sa voix, chaque icône existe,
/// et la bonne intention choisie ce soir revient demain sur le chemin.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final b = BilanContent(
      (jsonDecode(File('assets/veillee.json').readAsStringSync()) as Map<String, dynamic>)['bilan']
          as Map<String, dynamic>);

  test('chaque texte du bilan a sa voix', () {
    final keys = [
      'journee', 'journee-aucune', 'coeur', 'intention', 'intention-merci',
      for (final c in b.feelings) 'coeur-${c['id']}',
      for (var i = 0; i < b.questions.length; i++) 'question-$i',
      for (final x in b.intentions) 'intention-${x['id']}',
    ];
    for (final k in keys) {
      expect(File('assets/${BilanContent.audio(k)}').existsSync(), isTrue, reason: k);
    }
  });

  test('quatre visages, des intentions avec une icône, trois proposées chaque soir', () {
    expect(b.feelings.length, 4);
    expect(b.intentions.length, greaterThanOrEqualTo(6));
    for (final x in [...b.feelings, ...b.intentions]) {
      expect(BilanContent.icon(x['icone'] as String?), isNot(BilanContent.icon(null)), reason: '${x['id']}');
    }
    final tonight = b.intentionsTonight;
    expect(tonight.length, 3);
    expect(tonight.map((x) => x['id']).toSet().length, 3);
  });

  test("l'intention de ce soir revient demain, puis s'en va sans reproche", () async {
    SharedPreferences.setMockInitialValues({});
    final p = ProgressStore();
    await p.load(profileId: 'a');
    final soir = DateTime(2026, 12, 3, 20);
    p.chooseIntention('table', now: soir);
    expect(p.intentionChosenOn(soir), 'table');
    expect(p.intentionFor(DateTime(2026, 12, 4, 9)), 'table');
    expect(p.intentionDone, isFalse);
    p.markIntentionDone();
    expect(p.intentionDone, isTrue);
    expect(p.intentionFor(DateTime(2026, 12, 5, 9)), isNull);
    await p.load(profileId: 'b');
    expect(p.intentionFor(DateTime(2026, 12, 4, 9)), isNull);
  });
}
