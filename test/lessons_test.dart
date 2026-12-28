import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:explorateurs/models/lesson.dart';

/// Vérifie chaque leçon de `assets/lessons/` (voir docs/format-lecon.md).
void main() {
  const universes = {'bon_caractere', 'sira', 'coran', 'pratique', 'croire', 'creation', 'arabe'};
  const ageGroups = {'3-5', '6-7', '8-10'};
  const statuses = {'brouillon', 'validee'};
  const sourceTypes = {'coran', 'hadith', 'sira', 'autre'};

  final index = jsonDecode(File('assets/lessons/index.json').readAsStringSync()) as List;

  // La difficulté suit le niveau du chemin (assets/niveaux.json) : longueur des phrases et
  // de l'histoire. Une leçon hors du chemin garde la règle du niveau 1.
  final regles = {
    for (final n in (jsonDecode(File('assets/niveaux.json').readAsStringSync())['niveaux'] as List))
      if ((n as Map)['id'] != null) n['id'] as String: n,
  };
  final niveauDe = <String, Map>{};
  for (final l in (jsonDecode(File('assets/path.json').readAsStringSync())['levels'] as List)) {
    for (final s in (l as Map)['steps'] as List) {
      final id = (s as Map)['lesson'];
      if (id is String) niveauDe[id] = regles[l['id']] ?? regles['graine']!;
    }
  }

  test('L\'index liste au moins une leçon, sans doublon', () {
    expect(index, isNotEmpty);
    expect(index.toSet().length, index.length);
  });

  test('Chaque fichier de leçon est dans l\'index', () {
    final files = Directory('assets/lessons')
        .listSync()
        .whereType<File>()
        .map((f) => f.uri.pathSegments.last)
        .where((n) => n.endsWith('.json') && n != 'index.json')
        .toSet();
    expect(files, index.toSet());
  });

  for (final name in index) {
    group(name as String, () {
      final raw = jsonDecode(File('assets/lessons/$name').readAsStringSync())
          as Map<String, dynamic>;
      final lesson = Lesson.fromJson(raw);

      test('identifiant = nom du fichier', () {
        expect('${lesson.id}.json', name);
      });

      test('valeurs autorisées', () {
        expect(universes, contains(lesson.universe));
        expect(ageGroups, contains(lesson.ageGroup));
        expect(statuses, contains(lesson.status));
        expect(lesson.order, greaterThan(0));
      });

      test('textes remplis', () {
        for (final t in [
          lesson.title,
          lesson.situation,
          lesson.illustration,
          lesson.illustrationAlt,
          lesson.story,
          lesson.question,
          lesson.mission,
          lesson.parentTip,
        ]) {
          expect(t.trim(), isNotEmpty);
        }
      });

      test('au moins une source valide', () {
        expect(lesson.sources, isNotEmpty);
        for (final s in lesson.sources) {
          expect(sourceTypes, contains(s.type));
          expect(s.reference.trim(), isNotEmpty);
        }
      });

      test('les questions de révision sont bien formées (« Je me souviens »)', () {
        for (final q in lesson.revision) {
          expect(['choix', 'vrai_faux', 'ordre'], contains(q.type));
          expect([1, 2, 3], contains(q.difficulte));
          expect(q.prompt.trim(), isNotEmpty);
          if (q.ordre) {
            // Des cartes à toucher : 3 ou 4 étapes courtes, toutes différentes.
            expect(q.etapes.length, inInclusiveRange(3, 4));
            expect(q.etapes.toSet().length, q.etapes.length);
            for (final e in q.etapes) {
              expect(e.trim(), isNotEmpty);
              expect(e.split(RegExp(r'\s+')).length, lessThanOrEqualTo(6), reason: e);
            }
            expect(q.feedback.trim(), isNotEmpty);
          } else if (q.vraiFaux) {
            expect(q.vrai, isNotNull);
            expect(q.feedback.trim(), isNotEmpty);
          } else {
            expect(q.choices.length, inInclusiveRange(2, 4));
            expect(q.choices.where((c) => c.correct).length, 1);
            for (final c in q.choices) {
              expect(c.text.trim(), isNotEmpty);
              expect(c.feedback.trim(), isNotEmpty);
            }
          }
        }
      });

      test('la révision est une réserve à part : aucune question n\'y reprend celle de la leçon', () {
        expect(lesson.revision, isNotEmpty);
        for (final q in lesson.revision) {
          expect(q.prompt.trim(), isNot(lesson.question.trim()));
        }
      });

      test('2 à 4 choix, exactement un correct', () {
        expect(lesson.choices.length, inInclusiveRange(2, 4));
        expect(lesson.choices.where((c) => c.correct).length, 1);
        for (final c in lesson.choices) {
          expect(c.text.trim(), isNotEmpty);
          expect(c.feedback.trim(), isNotEmpty);
        }
      });

      test('une leçon validée indique qui l\'a validée', () {
        if (lesson.isValidated) {
          expect(lesson.validatedBy?.trim(), isNotEmpty);
        }
      });

      test('la valeur est nommée et expliquée', () {
        expect(lesson.value.name.trim(), isNotEmpty);
        expect(lesson.value.meaning.trim(), isNotEmpty);
      });

      final regle = niveauDe[lesson.id] ?? regles['graine']!;
      final phraseMax = regle['phrase_max'] as int;
      final histoireMax = regle['histoire_max'] as int;

      test('phrases courtes, selon le niveau du chemin', () {
        if (lesson.ageGroup != '6-7') return;
        final hasLetter = RegExp(r'[\p{L}\p{N}]', unicode: true);
        for (final text in [lesson.situation, lesson.story]) {
          for (final sentence in text.split(RegExp(r'(?<=[.!?…])\s+'))) {
            final words = sentence
                .replaceAll('**', '')
                .split(RegExp(r'\s+'))
                .where((w) => hasLetter.hasMatch(w))
                .length;
            expect(words, lessThanOrEqualTo(phraseMax), reason: 'Phrase trop longue : $sentence');
          }
        }
      });

      test('histoire courte, selon le niveau du chemin', () {
        if (lesson.ageGroup != '6-7') return;
        final hasLetter = RegExp(r'[\p{L}\p{N}]', unicode: true);
        final words = lesson.story
            .replaceAll('**', '')
            .split(RegExp(r'\s+'))
            .where((w) => hasLetter.hasMatch(w))
            .length;
        expect(words, lessThanOrEqualTo(histoireMax), reason: 'Histoire trop longue : $words mots');
      });

      test('la vidéo, si elle existe, est bien publiée avec le site', () {
        final video = raw['video'];
        if (video == null) return;
        expect(File('web/videos/$video.mp4').existsSync(), isTrue, reason: '$video.mp4');
        expect(File('web/videos/$video.jpg').existsSync(), isTrue, reason: '$video.jpg');
      });

      test('la question du milieu de la vidéo est bien formée', () {
        final p = lesson.pauseQuestion;
        if (p == null) return;
        expect(raw['video'], isNotNull, reason: 'pause_question sans vidéo');
        expect(File('web/videos/${p.image}').existsSync(), isTrue, reason: p.image);
        expect(p.choices.length, inInclusiveRange(2, 3));
        expect(p.choices.where((c) => c.correct).length, 1, reason: 'une seule bonne réponse');
        for (final c in p.choices) {
          expect(c.feedback.trim(), isNotEmpty);
          // Une réponse en arabe est écrite en arabe, avec sa lecture dessous.
          if (c.arabe) expect(c.lecture, isNotNull, reason: '${c.text} : lecture manquante');
        }
        expect(p.prompt.split(RegExp(r'\s+')).length, lessThanOrEqualTo(10), reason: 'question trop longue pour l\'image');
      });

      test('le gras (**) est bien fermé', () {
        expect('**'.allMatches(lesson.story).length.isEven, isTrue);
      });
    });
  }
}
