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
      'journee', 'journee-aucune', 'journee-bravo', 'journee-plus-tard', 'coeur', 'intention', 'intention-merci',
      'coucher-fr', 'intention-hadith-fr',
      for (final v in ['histoire', 'coran', 'bilan', 'invocations']) 'veillee-$v',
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
    final tonight = b.intentionsFor(0);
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

  test('le Coran du soir avance à chaque nouveau soir où on l\'ouvre, sans rien sauter', () async {
    SharedPreferences.setMockInitialValues({});
    final p = ProgressStore();
    await p.load(profileId: 'a');
    final lundi = DateTime(2026, 12, 7, 20);
    expect(p.nightlyItem('coran', lundi), 0);
    expect(p.nightlyItem('coran', lundi.add(const Duration(hours: 1))), 0);
    expect(p.nightlyItem('coran', lundi.add(const Duration(days: 1))), 1);
    // Pas ouvert pendant trois soirs : on reprend au suivant, rien n'est sauté.
    expect(p.nightlyItem('coran', lundi.add(const Duration(days: 5))), 2);
  });

  test("le bilan ne change pas tant qu'il n'est pas terminé", () async {
    SharedPreferences.setMockInitialValues({});
    final p = ProgressStore();
    await p.load(profileId: 'a');
    final soir = DateTime(2026, 12, 7, 20);
    final demain = soir.add(const Duration(days: 1));
    expect(p.nightlyItem('bilan', soir), 0);
    p.bilanStep('coeur', soir);
    p.bilanStep('parler', soir);
    expect(p.bilanFinished(soir), isFalse);
    expect(p.nightlyItem('bilan', demain), 0, reason: 'pas terminé : la même question revient');
    for (final step in ProgressStore.bilanSteps) {
      p.bilanStep(step, demain);
    }
    expect(p.bilanFinished(demain), isTrue);
    expect(p.bilanDone(demain), containsAll(ProgressStore.bilanSteps));
    expect(p.nightlyItem('bilan', demain.add(const Duration(days: 1))), 1);
    expect(p.bilanDone(demain.add(const Duration(days: 1))), isEmpty);
  });

  test("le passage à l'heure d'été ne fait sauter aucun soir", () {
    expect(nightOfYear(DateTime(2026, 3, 29, 0, 30)), nightOfYear(DateTime(2026, 3, 28, 23, 30)) + 1);
    expect(nightOfYear(DateTime(2026, 1, 1)), 0);
  });
}
