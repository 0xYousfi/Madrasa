import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:explorateurs/models/curriculum.dart';
import 'package:explorateurs/models/journey.dart';

void main() {
  const universes = {'bon_caractere', 'sira', 'coran', 'pratique', 'croire', 'creation', 'arabe'};

  group('Le chemin (assets/path.json)', () {
    late List<Level> levels;
    final index = (jsonDecode(File('assets/lessons/index.json').readAsStringSync()) as List)
        .map((f) => (f as String).replaceAll('.json', ''))
        .toSet();

    setUpAll(() async {
      levels = await parsePath(File('assets/path.json').readAsStringSync());
    });

    test('au moins un niveau, chacun terminé par un défi', () {
      expect(levels, isNotEmpty);
      for (final l in levels) {
        expect(l.steps.last.title, isNotEmpty);
        expect(l.steps.where((s) => s.challengeLevel != null).length,
            l.lessonIds.isEmpty ? 0 : 1);
      }
    });

    test('la carte : 6 niveaux, de la graine au grand arbre (10 prévus)', () {
      expect(levels.map((l) => l.id).toList(),
          ['graine', 'pousse', 'jeune-arbre', 'arbre-fleurs', 'arbre-fruits', 'grand-arbre']);
      final total = levels.fold<int>(0, (n, l) => n + l.steps.where((s) => !s.isPause).length);
      final ateliers = levels.fold<int>(0, (n, l) => n + l.steps.where((s) => s.isAtelier).length);
      expect(ateliers, 18, reason: 'les ateliers d\'arabe (docs/arabe/programme.md)');
      expect(total - ateliers, 145, reason: '106 étapes + 4 leçons d\'arabe + 16 leçons et 13 étapes à venir du niveau 6 + 6 défis (sans pauses ni ateliers)');
    });

    test('identifiants de niveaux uniques', () {
      final ids = levels.map((l) => l.id).toList();
      expect(ids.toSet().length, ids.length);
    });

    test('chaque étape (hors défi) a un univers connu', () {
      for (final l in levels) {
        for (final s in l.steps.take(l.steps.length - 1).where((s) => !s.isPause)) {
          expect(universes, contains(s.universe), reason: s.title);
        }
      }
    });

    test('chaque leçon écrite est sur le chemin, une seule fois', () {
      final placed = [for (final l in levels) ...l.lessonIds];
      expect(placed.toSet().length, placed.length);
      expect(placed.toSet(), index);
    });

    test('l\'univers de chaque étape est celui de sa leçon', () {
      for (final l in levels) {
        for (final s in l.steps.where((s) => s.lessonId != null)) {
          final raw = jsonDecode(File('assets/lessons/${s.lessonId}.json').readAsStringSync())
              as Map<String, dynamic>;
          expect(raw['universe'], s.universe, reason: s.lessonId);
        }
      }
    });
  });

  group('Déblocage dans l\'ordre', () {
    const steps = [
      PathStep(title: 'A', lessonId: 'a'),
      PathStep(title: 'B (bientôt)'),
      PathStep(title: 'C', lessonId: 'c'),
      PathStep(title: 'D', game: 'd'),
    ];

    test('au départ : la première étape est en cours, les autres verrouillées', () {
      expect(computeStepStates(steps, {}),
          [StopState.current, StopState.soon, StopState.locked, StopState.locked]);
    });

    test('une étape « bientôt » ne bloque pas la suite', () {
      expect(computeStepStates(steps, {'a'}),
          [StopState.done, StopState.soon, StopState.current, StopState.locked]);
    });
  });

  group('Niveaux, défi et feu vert du parent', () {
    final levels = [
      Level.fromJson({
        'id': 'n1',
        'title': 'Niveau 1',
        'subtitle': '',
        'challenge': 'Défi 1',
        'steps': [
          {'title': 'A', 'universe': 'sira', 'lesson': 'a'},
          {'title': 'B', 'universe': 'arabe'},
        ],
      }),
      Level.fromJson({
        'id': 'n2',
        'title': 'Niveau 2',
        'subtitle': '',
        'challenge': 'Défi 2',
        'steps': [
          {'title': 'C', 'universe': 'sira', 'lesson': 'c'},
        ],
      }),
    ];

    test('au départ, seul le premier niveau est ouvert', () {
      final v = computeJourney(levels, {});
      expect(v[0].status, LevelStatus.active);
      expect(v[0].states, [StopState.current, StopState.soon, StopState.locked]);
      expect(v[1].status, LevelStatus.locked);
      expect(v[1].states, [StopState.locked, StopState.locked]);
    });

    test('le défi s\'ouvre quand les étapes du niveau sont terminées', () {
      final v = computeJourney(levels, {'a'});
      expect(v[0].states.last, StopState.current);
    });

    test('défi réussi : on attend le feu vert, le niveau 2 reste fermé', () {
      final v = computeJourney(levels, {'a', 'defi:n1'});
      expect(v[0].status, LevelStatus.waitingParent);
      expect(v[1].status, LevelStatus.locked);
    });

    test('missions validées (75 %) : le niveau 2 s\'ouvre sans feu vert', () {
      final v = computeJourney(levels, {'a', 'defi:n1', 'mission-faite:a', 'mission:a'});
      expect(v[0].status, LevelStatus.complete);
      expect(v[1].status, LevelStatus.active);
    });

    test('le quota : 75 % des missions du niveau, arrondi au-dessus', () {
      expect(levels[0].missionsNeeded, 1);
      final big = Level.fromJson({
        'id': 'g',
        'title': 'G',
        'subtitle': '',
        'challenge': 'D',
        'steps': [
          for (var i = 0; i < 10; i++) {'title': '$i', 'universe': 'sira', 'lesson': 'l$i'},
        ],
      });
      expect(big.missionsNeeded, 8);
      expect(big.missionsValidated({'mission:l1', 'mission:l2', 'mission-faite:l3'}), 2);
    });

    test('feu vert donné : le niveau 2 s\'ouvre', () {
      final v = computeJourney(levels, {'a', 'defi:n1', 'feu:n1'});
      expect(v[0].status, LevelStatus.complete);
      expect(v[1].status, LevelStatus.active);
      expect(v[1].states.first, StopState.current);
    });

    test('la bibliothèque montre les étapes ouvertes, pas celles des niveaux fermés', () {
      final v = computeJourney(levels, {'a'});
      final sira = libraryStops(v, 'sira');
      expect(sira.map((s) => s.$2).toList(), [StopState.done]);
    });

    test('l\'en-tête montre le niveau de l\'enfant, même quand tout est débloqué', () {
      expect(currentLevelIndex(computeJourney(levels, {})), 0);
      expect(currentLevelIndex(computeJourney(levels, {}, unlockAll: true)), 0);
      expect(currentLevelIndex(computeJourney(levels, {'a', 'defi:n1'})), 0);
      expect(currentLevelIndex(computeJourney(levels, {'a', 'defi:n1', 'feu:n1'})), 1);
      expect(currentLevelIndex(computeJourney(levels, {'a', 'defi:n1', 'feu:n1', 'c', 'defi:n2', 'feu:n2'})), 1);
    });

    test('la carte cache les niveaux fermés', () {
      expect(visibleLevelCount(computeJourney(levels, {})), 1);
      expect(visibleLevelCount(computeJourney(levels, {'a', 'defi:n1'})), 1);
      expect(visibleLevelCount(computeJourney(levels, {'a', 'defi:n1', 'feu:n1'})), 2);
      expect(visibleLevelCount(computeJourney(levels, {}, unlockAll: true)), 2);
    });
  });

  group('Questions du défi', () {
    final items = [for (var i = 0; i < 18; i++) 'l$i'];
    String universeOf(String id) => ['sira', 'coran', 'arabe', 'croire'][int.parse(id.substring(1)) % 4];

    test('8 questions au plus, sans doublon, dans l\'ordre du chemin', () {
      for (var seed = 0; seed < 20; seed++) {
        final picked = pickForChallenge(items, universeOf, random: Random(seed));
        expect(picked.length, 8);
        expect(picked.toSet().length, 8);
        final positions = picked.map(items.indexOf).toList();
        expect(positions, [...positions]..sort());
      }
    });

    test('au moins une question par univers', () {
      for (var seed = 0; seed < 20; seed++) {
        final picked = pickForChallenge(items, universeOf, random: Random(seed));
        expect(picked.map(universeOf).toSet(), {'sira', 'coran', 'arabe', 'croire'});
      }
    });

    test('un petit niveau garde toutes ses questions', () {
      expect(pickForChallenge(['a', 'b', 'c'], (_) => 'sira'), ['a', 'b', 'c']);
    });
  });

  group('les pauses-jeu', () {
    const a = PathStep(title: 'A', universe: 'sira', lessonId: 'a');
    const p = PathStep(title: 'Pause', game: 'paires', pause: 'n1');
    const b = PathStep(title: 'B', universe: 'coran', lessonId: 'b');
    const c = PathStep(title: 'C', universe: 'arabe', lessonId: 'c');

    test('une pause-jeu sur le chemin se fait à son tour', () {
      expect(computeStepStates([a, p, b], {'a'}), [StopState.done, StopState.current, StopState.locked]);
      expect(computeStepStates([a, p, b], {'a', 'pause:n1'}), [StopState.done, StopState.done, StopState.current]);
    });

    test('une pause ajoutée sur un bout de chemin déjà parcouru ne bloque pas', () {
      expect(computeStepStates([a, p, b, c], {'a', 'b'}),
          [StopState.done, StopState.open, StopState.done, StopState.current]);
    });

    test('identifiants des pauses uniques, et jeux connus', () async {
      final levels = await parsePath(File('assets/path.json').readAsStringSync());
      final pauses = [for (final l in levels) ...l.steps.where((s) => s.isPause)];
      expect(pauses, isNotEmpty);
      expect(pauses.map((s) => s.pause).toSet().length, pauses.length);
      for (final s in pauses) {
        expect(['paires', 'dattes', 'cubes', 'cube', 'labyrinthe'], contains(s.game), reason: s.title);
      }
    });
  });
}
