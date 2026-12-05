import 'package:flutter_test/flutter_test.dart';
import 'package:explorateurs/models/curriculum.dart';
import 'package:explorateurs/models/journey.dart';
import 'package:explorateurs/models/progress.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Faire grandir le chemin sans casser la progression des enfants
/// (docs/conception/technique.md, « Faire grandir le chemin »).
Level niveau(String id, List<String> lecons) => Level.fromJson({
      'id': id,
      'title': id,
      'subtitle': '',
      'challenge': 'Défi $id',
      'steps': [
        for (final l in lecons) {'title': l, 'universe': 'sira', 'lesson': l},
      ],
    });

/// Un niveau terminé : ses leçons, son défi et le feu vert du parent.
Set<String> fini(String id, List<String> lecons) => {...lecons, 'defi:$id', 'feu:$id'};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Le chemin d'aujourd'hui : deux niveaux. L'enfant a fini n1 et commencé n2.
  final n1 = niveau('n1', ['a', 'b']);
  final n2 = niveau('n2', ['c', 'd']);
  final avance = {...fini('n1', ['a', 'b']), 'c'};

  Future<ProgressStore> enfant(Set<String> done) async {
    SharedPreferences.setMockInitialValues({});
    final p = ProgressStore();
    await p.load(profileId: 'x');
    for (final k in done) {
      p.markDone(k);
    }
    return p;
  }

  test('ajouter un niveau au début : l\'enfant garde sa place, le nouveau niveau est « à découvrir »',
      () async {
    final p = await enfant(avance);
    journeyOf([n1, n2], p); // l'appli d'aujourd'hui retient les niveaux ouverts
    final n0 = niveau('n0', ['z']);
    final v = journeyOf([n0, n1, n2], p);
    expect(v[0].status, LevelStatus.active);
    expect(v[0].behind, isTrue);
    expect(v[1].status, LevelStatus.complete);
    expect(v[2].status, LevelStatus.active, reason: 'n2 ne se referme pas');
    expect(v[2].states, [StopState.done, StopState.current, StopState.locked]);
    expect(currentLevelIndex(v), 2, reason: 'le niveau de l\'enfant reste n2');
  });

  test('un nouvel enfant commence par le niveau ajouté au début', () async {
    final p = await enfant({});
    final v = journeyOf([niveau('n0', ['z']), n1, n2], p);
    expect(v[0].status, LevelStatus.active);
    expect(v[0].behind, isFalse);
    expect(v[1].status, LevelStatus.locked);
    expect(currentLevelIndex(v), 0);
  });

  test('ajouter un niveau au milieu : derrière l\'enfant, il ne bloque rien', () async {
    final p = await enfant(avance);
    journeyOf([n1, n2], p);
    final v = journeyOf([n1, niveau('nX', ['x']), n2], p);
    expect(v[1].behind, isTrue);
    expect(v[2].status, LevelStatus.active);
    expect(currentLevelIndex(v), 2);
  });

  test('ajouter un niveau à la fin : il s\'ouvre après le dernier, comme d\'habitude', () async {
    final p = await enfant(avance);
    final v = journeyOf([n1, n2, niveau('n3', ['e'])], p);
    expect(v[2].status, LevelStatus.locked);
    expect(v[2].behind, isFalse);
  });

  test('ajouter une étape au début d\'un niveau déjà commencé : elle reste ouverte, sans bloquer',
      () async {
    final p = await enfant(avance);
    final v = journeyOf([n1, niveau('n2', ['nouvelle', 'c', 'd'])], p);
    expect(v[1].states, [StopState.open, StopState.done, StopState.current, StopState.locked]);
  });

  test('un niveau débloqué par le parent pour essayer ne reste pas ouvert après', () async {
    final p = await enfant({});
    p.setUnlockAll(true);
    journeyOf([n1, n2], p);
    p.setUnlockAll(false);
    expect(journeyOf([n1, n2], p)[1].status, LevelStatus.locked);
  });

  test('les niveaux ouverts sont enregistrés, profil par profil', () async {
    final p = await enfant(avance);
    journeyOf([n1, n2], p);
    await p.load(profileId: 'x');
    expect(p.openedLevels, {'n1', 'n2'});
    await p.load(profileId: 'autre');
    expect(p.openedLevels, isEmpty);
  });
}
