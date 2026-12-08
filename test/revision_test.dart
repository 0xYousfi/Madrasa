import 'package:explorateurs/models/progress.dart';
import 'package:explorateurs/models/revision.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// « Je me souviens » : la révision espacée et le contrôle du chemin (models/revision.dart).
void main() {
  setUpAll(() => SharedPreferences.setMockInitialValues({}));

  test('un enfant qui a déjà avancé n\'est pas bloqué d\'un coup', () async {
    await progressStore.load(profileId: 'rev1');
    for (final l in ['a', 'b', 'c', 'd', 'e']) {
      progressStore.markDone(l);
    }
    expect(revisions.nouvelles(), isEmpty);
    expect(revisions.bloque, isFalse);
  });

  test('3 nouvelles leçons sans révision : le chemin attend ; une séance le débloque', () async {
    await progressStore.load(profileId: 'rev2');
    expect(revisions.nouvelles(), isEmpty); // premier passage : rien de connu à bloquer
    progressStore.markDone('l1');
    progressStore.markDone('pause:graine-1');
    progressStore.markDone('l2');
    expect(revisions.bloque, isFalse, reason: 'une pause-jeu ne compte pas');
    progressStore.markDone('l3');
    expect(revisions.bloque, isTrue);
    expect(revisions.montrerBulle(), isTrue);
    final seance = revisions.seance();
    expect(seance.length, RevisionStore.parSeance);
    for (final l in seance) {
      revisions.repondre(l, juste: l != 'l2');
    }
    revisions.terminer();
    expect(revisions.bloque, isFalse);
    expect(revisions.seancesDepuis(DateTime.now().subtract(const Duration(days: 1))), 1);
  });

  test('une bonne réponse espace la leçon, une erreur la fait revenir le lendemain', () async {
    await progressStore.load(profileId: 'rev3');
    final jour = DateTime(2026, 12, 8, 18);
    revisions.repondre('x', juste: true, now: jour);
    revisions.repondre('y', juste: false, now: jour);
    revisions.repondre('z', juste: true, now: jour);
    revisions.repondre('z', juste: true, now: jour);
    progressStore.markDone('x');
    progressStore.markDone('y');
    progressStore.markDone('z');
    final demain = jour.add(const Duration(days: 1));
    // x : 3 jours ; y : le lendemain ; z : deux bonnes réponses, 7 jours.
    expect(revisions.aReviser(demain), ['y']);
    expect(revisions.aReviser(jour.add(const Duration(days: 3))).toSet(), {'x', 'y'});
    expect(revisions.aReviser(jour.add(const Duration(days: 7))).toSet(), {'x', 'y', 'z'});
  });

  test('chaque enfant a ses propres révisions', () async {
    await progressStore.load(profileId: 'rev4');
    expect(revisions.nouvelles(), isEmpty);
    for (final l in ['p', 'q', 'r']) {
      progressStore.markDone(l);
    }
    expect(revisions.bloque, isTrue);
    await progressStore.load(profileId: 'autre4');
    expect(revisions.bloque, isFalse);
  });
}
