import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:explorateurs/models/atelier.dart';
import 'package:explorateurs/models/progress.dart';
import 'package:explorateurs/models/revision.dart';
import 'package:explorateurs/models/trace_score.dart';
import 'dart:ui' show Offset;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Les ateliers d'arabe (docs/arabe/programme.md) : le contenu, les voix, les exercices.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => SharedPreferences.setMockInitialValues({}));

  final arabe = Arabe.parse(
    File('assets/arabe/lettres.json').readAsStringSync(),
    File('assets/arabe/mots.json').readAsStringSync(),
    File('assets/arabe/questions.json').readAsStringSync(),
    File('assets/arabe/ateliers.json').readAsStringSync(),
  );

  test('les 28 lettres, chacune avec sa leçon et ses trois syllabes', () {
    expect(arabe.lettres.length, 28);
    for (final l in arabe.lettres) {
      expect(File('assets/lessons/${l.lecon}.json').existsSync(), isTrue, reason: l.id);
      expect(l.syllabes.keys.toSet(), {'a', 'i', 'u'}, reason: l.id);
    }
  });

  test('chaque atelier est sur le chemin, une fois, et chaque atelier du chemin existe', () {
    final path = jsonDecode(File('assets/path.json').readAsStringSync()) as Map<String, dynamic>;
    final surLeChemin = [
      for (final l in path['levels'] as List)
        for (final s in (l as Map)['steps'] as List)
          if ((s as Map)['atelier'] != null) s['atelier'] as String,
    ];
    expect(surLeChemin.toSet().length, surLeChemin.length);
    expect(surLeChemin.toSet(), {for (final a in arabe.ateliers) a.id});
    for (final a in arabe.ateliers) {
      for (final n in a.nouvelles) {
        expect(arabe.lettre(n), isNotNull, reason: '${a.id} : $n');
      }
    }
  });

  test('les ateliers suivent les leçons : une lettre n\'est travaillée qu\'après sa leçon', () {
    final path = jsonDecode(File('assets/path.json').readAsStringSync()) as Map<String, dynamic>;
    final vues = <String>{};
    for (final l in path['levels'] as List) {
      for (final s in (l as Map)['steps'] as List) {
        if ((s as Map)['lesson'] != null) vues.add(s['lesson'] as String);
        final id = s['atelier'] as String?;
        if (id == null) continue;
        for (final lettre in arabe.connuesA(arabe.atelier(id)!)) {
          expect(vues, contains(lettre.lecon), reason: '$id : ${lettre.lettre} avant sa leçon');
        }
      }
    }
  });

  test('chaque son a sa voix (provisoire) : lettres, syllabes, devinettes, mots, questions, consignes', () {
    bool existe(String chemin) => File('medias/audio/$chemin').existsSync();
    for (final l in arabe.lettres) {
      expect(existe(l.voixNom), isTrue, reason: l.voixNom);
      expect(existe(l.voixDevinette), isTrue, reason: l.voixDevinette);
      for (final v in ['a', 'i', 'u']) {
        expect(existe(l.son(v)), isTrue, reason: l.son(v));
      }
    }
    for (final m in arabe.mots) {
      expect(existe(m.voix), isTrue, reason: m.voix);
      expect(existe(m.voixSens), isTrue, reason: m.voixSens);
    }
    final arabeRe = RegExp('[\u0600-\u06FF]');
    for (final q in arabe.questions) {
      expect(existe(q.voix), isTrue, reason: q.voix);
      expect(existe(q.voixBravo), isTrue, reason: q.voixBravo);
      expect(existe(q.voixRegarde), isTrue, reason: q.voixRegarde);
      for (var i = 0; i < q.choix.length; i++) {
        if (!arabeRe.hasMatch(q.choix[i])) expect(existe(q.voixChoix(i)), isTrue, reason: q.voixChoix(i));
      }
    }
    final code = [
      'lib/models/atelier.dart',
      'lib/models/atelier/lettres.dart',
      'lib/models/atelier/mots.dart',
      'lib/models/atelier/notions.dart',
      'lib/models/atelier/ecriture.dart',
      'lib/models/atelier/dire.dart',
      'lib/widgets/je_dis.dart',
      'lib/screens/atelier_screen.dart',
      'lib/widgets/tracage.dart',
    ].map((f) => File(f).readAsStringSync()).join();
    for (final m in RegExp(r"questions/atelier-[a-z0-9-]+\.mp3").allMatches(code)) {
      expect(existe(m.group(0)!), isTrue, reason: m.group(0));
    }
    for (final v in [
      for (var n = 0; n <= 3; n++) 'questions/atelier-vf-points-$n.mp3',
      for (final o in ['dessus', 'dessous']) for (final k in ['1', 'n']) 'questions/atelier-vf-$o-$k.mp3',
    ]) {
      expect(existe(v), isTrue, reason: v);
    }
  });

  test('chaque atelier donne 7 exercices, sans doublon, une seule bonne réponse, sans piège à l\'oreille', () async {
    await progressStore.load(profileId: 'at1');
    for (final def in arabe.ateliers) {
      for (var graine = 0; graine < 8; graine++) {
        final ex = Exercices(arabe, arabe.connuesA(def),
            focus: [for (final n in def.nouvelles) arabe.lettre(n)!],
            voyelles: def.voyelles,
            atelier: def,
            hasard: Random(graine));
        final serie = ex.serie(def, arabe.exercices);
        expect(serie.length, arabe.exercices, reason: def.id);
        expect(serie.map((q) => q.cle).toSet().length, serie.length, reason: '${def.id} : une question en double');
        for (final q in serie) {
          expect(q.choix.where((c) => c.juste).length, 1, reason: '${def.id} : ${q.prompt}');
          expect(q.choix.map((c) => c.texte).toSet().length, q.choix.length, reason: '${def.id} : ${q.prompt}');
          if (q.prompt.startsWith('Écoute, et touche la bonne lettre')) {
            final lettres = [for (final c in q.choix) arabe.lettres.firstWhere((l) => l.lettre == c.texte)];
            expect(lettres.map((l) => l.oreille).toSet().length, lettres.length, reason: def.id);
          }
        }
      }
    }
  });

  test('un atelier varie beaucoup, et ne repose pas tout de suite ce qu\'on vient de voir', () async {
    await progressStore.load(profileId: 'at3');
    for (final def in arabe.ateliers) {
      final connues = arabe.connuesA(def);
      final focus = [for (final n in def.nouvelles) arabe.lettre(n)!];
      final toutes = <String>{};
      for (var graine = 0; graine < 10; graine++) {
        final ex = Exercices(arabe, connues, focus: focus, voyelles: def.voyelles, atelier: def, hasard: Random(100 + graine));
        toutes.addAll(ex.serie(def, 7).map((q) => q.cle!));
      }
      // Les copies écrites des exercices fabriqués ont été retirées (constat du 10 décembre
      // 2026) : a01, avec deux lettres, varie un peu moins (33). Un atelier à thème (a16 à a18 :
      // peu de mots, la plupart déjà pris par ses questions écrites) aussi.
      final minimum = def.mots.isEmpty ? 30 : 28;
      expect(toutes.length, greaterThanOrEqualTo(minimum), reason: '${def.id} : seulement ${toutes.length} questions différentes');
      final premiere = Exercices(arabe, connues, focus: focus, voyelles: def.voyelles, atelier: def, hasard: Random(7))
          .serie(def, 7)
          .map((q) => q.cle!)
          .toSet();
      final seconde = Exercices(arabe, connues,
              focus: focus, voyelles: def.voyelles, atelier: def, vues: premiere, hasard: Random(8))
          .serie(def, 7)
          .map((q) => q.cle!)
          .toSet();
      expect(premiere.intersection(seconde).length, lessThanOrEqualTo(1), reason: '${def.id} : questions reposées');
    }
  });

  test('une lettre ratée revient le lendemain, une lettre sue s\'espace', () async {
    await progressStore.load(profileId: 'at2');
    final jour = DateTime(2026, 12, 9, 17);
    revisions.repondreLettre('ba', juste: false, now: jour);
    revisions.repondreLettre('ta', juste: true, now: jour);
    final demain = jour.add(const Duration(days: 1));
    expect(revisions.lettresDues(demain), ['ba']);
    expect(revisions.boiteLettre('ta'), 1);
    expect(revisions.lettresDues(jour.add(const Duration(days: 3))), containsAll(['ba', 'ta']));
  });

  group('« Je trace » : le tracé suit-il la lettre ?', () {
    // Une lettre « alif » : un trait vertical au milieu d'une grille de 20 × 20 cases de 10 px.
    const n = 20;
    final encre = [for (var y = 0; y < n; y++) for (var x = 0; x < n; x++) x == 10 && y >= 3 && y <= 16];
    ScoreTrace score(List<List<Offset>> traits) =>
        scoreTrace(encre: encre, colonnes: n, lignes: n, cote: 10, traits: traits, rayon: 9);

    test('un trait qui suit la lettre est réussi', () {
      expect(score([[const Offset(105, 30), const Offset(105, 165)]]).reussi, isTrue);
    });

    test('un trait un peu à côté reste juste (un gros doigt d\'enfant)', () {
      expect(score([[const Offset(113, 35), const Offset(112, 160)]]).reussi, isTrue);
    });

    test('la moitié de la lettre ne suffit pas', () {
      expect(score([[const Offset(105, 30), const Offset(105, 90)]]).reussi, isFalse);
    });

    test('gribouiller partout ne marche pas', () {
      final zigzag = [for (var y = 0; y < 20; y++) Offset(y.isEven ? 5 : 195, y * 10.0)];
      expect(score([zigzag]).reussi, isFalse);
    });
  });

  test('les mots : voyellés, uniques, avec un sens et un thème', () {
    expect(arabe.mots.length, greaterThanOrEqualTo(200));
    expect(arabe.mots.map((m) => m.mot).toSet().length, arabe.mots.length);
    expect(arabe.mots.map((m) => m.cle).toSet().length, arabe.mots.length, reason: 'deux mots auraient la même voix');
    for (final m in arabe.mots) {
      expect(RegExp('[\u064B-\u0652]').hasMatch(m.mot), isTrue, reason: '${m.mot} : pas voyellé');
      expect(m.sens.trim(), isNotEmpty);
      expect(m.theme.trim(), isNotEmpty);
    }
  });

  test('les questions écrites à la main : un atelier connu, une bonne réponse, des choix différents', () {
    final ids = {for (final a in arabe.ateliers) a.id};
    // Chaque atelier qui a des questions écrites en garde au moins 3 (les doublons du moteur
    // ont été retirés : le moteur les fabrique déjà).
    final parAtelier = <String, int>{};
    for (final q in arabe.questions) {
      parAtelier[q.atelier] = (parAtelier[q.atelier] ?? 0) + 1;
    }
    for (final e in parAtelier.entries) {
      expect(e.value, greaterThanOrEqualTo(3), reason: '${e.key} : seulement ${e.value} questions écrites');
    }
    expect(arabe.questions.map((q) => q.id).toSet().length, arabe.questions.length);
    for (final q in arabe.questions) {
      expect(ids, contains(q.atelier), reason: q.id);
      expect(q.bon, inInclusiveRange(0, q.choix.length - 1), reason: q.id);
      expect(q.choix.toSet().length, q.choix.length, reason: q.id);
      if (q.lettre != null) expect(arabe.lettre(q.lettre!), isNotNull, reason: q.id);
      expect(q.prompt.split(RegExp(r'\s+')).length, lessThanOrEqualTo(18), reason: '${q.id} : question trop longue');
    }
  });

  test('chaque lettre a ses points bien décrits', () {
    for (final l in arabe.lettres) {
      expect(l.points, inInclusiveRange(0, 3), reason: l.id);
      expect(l.points == 0 ? l.ou == null : (l.ou == 'dessus' || l.ou == 'dessous'), isTrue, reason: l.id);
    }
  });

  test('« J\'écris » : chaque atelier a de quoi écrire, de plus en plus difficile', () async {
    await progressStore.load(profileId: 'at4');
    for (final def in arabe.ateliers) {
      expect(def.ecriture, isNotEmpty, reason: def.id);
      final ex = Exercices(arabe, arabe.connuesA(def),
          focus: [for (final n in def.nouvelles) arabe.lettre(n)!], voyelles: def.voyelles, atelier: def, hasard: Random(3));
      for (final spec in def.ecriture) {
        final t = ex.ecrire(spec);
        expect(t, isNotNull, reason: '${def.id} : $spec');
        expect(t!.mode, spec.split(':').last, reason: def.id);
        // Ce qu'on écrit n'utilise que des lettres déjà apprises.
        final connues = {for (final l in arabe.connuesA(def)) l.lettre};
        expect(arabe.lettresDu(t.texte).every(connues.contains), isTrue, reason: '${def.id} : ${t.texte}');
      }
    }
  });

  test('« Je dis » : chaque atelier a quelque chose à dire, avec son modèle', () async {
    await progressStore.load(profileId: 'at5');
    final voix = {for (final m in arabe.mots) m.voix} ;
    expect(arabe.mots.where((m) => m.theme == 'phrases').length, greaterThanOrEqualTo(10));
    for (final def in arabe.ateliers) {
      expect(def.dire, isNotEmpty, reason: def.id);
      final ex = Exercices(arabe, arabe.connuesA(def),
          focus: [for (final n in def.nouvelles) arabe.lettre(n)!], voyelles: def.voyelles, atelier: def, hasard: Random(5));
      for (final quoi in def.dire) {
        final d = ex.dire(quoi);
        expect(d, isNotNull, reason: '${def.id} : $quoi');
        expect(File('medias/audio/${d!.voix}').existsSync() || voix.contains(d.voix), isTrue, reason: d.voix);
      }
    }
  });
}
