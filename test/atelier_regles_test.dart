import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:explorateurs/models/atelier.dart';
import 'package:explorateurs/models/progress.dart';
import 'package:explorateurs/models/revision_seance.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Les règles du moteur des ateliers d'arabe demandées par l'Enseignant d'arabe
/// (10 décembre 2026) : révision et atelier séparés, pas de doublon avec les questions
/// écrites, des exercices sur les notions (a11, a13 à a15), des pièges de règle (a16 à a18).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => SharedPreferences.setMockInitialValues({}));

  final arabe = Arabe.parse(
    File('assets/arabe/lettres.json').readAsStringSync(),
    File('assets/arabe/mots.json').readAsStringSync(),
    File('assets/arabe/questions.json').readAsStringSync(),
    File('assets/arabe/ateliers.json').readAsStringSync(),
    File('assets/path.json').readAsStringSync(),
  );
  final motArabe = RegExp('[ء-ْٰ]+');

  Exercices exercices(AtelierDef def, int graine) => Exercices(arabe, arabe.connuesA(def),
      focus: [for (final n in def.nouvelles) arabe.lettre(n)!], voyelles: def.voyelles, atelier: def, hasard: Random(graine));

  List<QuestionRevision> series(AtelierDef def, {int graines = 12}) => [
        for (var g = 0; g < graines; g++) ...exercices(def, g).serie(def, arabe.exercices),
      ];

  void bienFormee(QuestionRevision q, String raison) {
    expect(q.choix.where((c) => c.juste).length, 1, reason: '$raison : ${q.prompt}');
    expect(q.choix.map((c) => c.texte).toSet().length, q.choix.length, reason: '$raison : ${q.prompt}');
    expect(q.choix.length, greaterThanOrEqualTo(2), reason: raison);
  }

  test('le niveau de chaque atelier vient du chemin', () {
    expect(arabe.niveaux['a01-alif-ba'], 1);
    expect(arabe.niveaux['a07-lourdes'], 3);
    expect(arabe.niveaux['a16-qamar'], 6);
    for (final a in arabe.ateliers) {
      expect(arabe.niveaux[a.id], isNotNull, reason: a.id);
    }
  });

  test('« Je me souviens » ne pose plus les modèles de l\'atelier (jumelles, points, devinette)', () async {
    await progressStore.load(profileId: 'regles1');
    expect(typesLettresDues, isNot(contains('jumelles')));
    expect(typesLettresDues, isNot(contains('points')));
    expect(typesLettresDues, isNot(contains('devinette')));
    final connues = arabe.connuesA(arabe.atelier('a06-vague-dents')!);
    var vues = 0;
    for (var g = 0; g < 40; g++) {
      final qs = questionsDesLettres(arabe, connues, ['ba', 'jim', 'sin'], Random(g));
      for (final q in qs) {
        vues++;
        expect(q.cle!.startsWith('nom:') || q.cle!.startsWith('ecoute-lettre:'), isTrue, reason: q.cle);
        bienFormee(q, 'je me souviens');
      }
    }
    expect(vues, greaterThan(40));
  });

  test('pas d\'exercice fabriqué sur un mot qui a déjà sa question écrite dans l\'atelier', () async {
    await progressStore.load(profileId: 'regles2');
    for (final def in arabe.ateliers) {
      final ecrites = [for (final q in arabe.questions) if (q.atelier == def.id) q];
      if (ecrites.isEmpty) continue;
      final cibles = {
        for (final q in ecrites)
          for (final t in [q.affiche ?? '', q.prompt, q.choix[q.bon]])
            for (final m in motArabe.allMatches(t)) m.group(0)!,
      };
      for (final q in series(def)) {
        final cle = q.cle!;
        final i = cle.indexOf(':');
        final type = cle.substring(0, i);
        if (!{'lire-mot', 'sens', 'debut', 'son-debut'}.contains(type)) continue;
        expect(cibles, isNot(contains(cle.substring(i + 1))), reason: '${def.id} : $cle');
      }
    }
  });

  test('l\'atelier ne demande pas en « sens » les mots que la révision des leçons demande déjà', () async {
    await progressStore.load(profileId: 'regles3');
    expect(arabe.sensRevises, containsAll(['جَمَل', 'سَمَك', 'طَبْل', 'قَمَر', 'كِتَاب', 'وَرْدَة']));
    // La liste suit les leçons : tout mot de mots.json dont une révision demande le sens y est.
    final mots = {for (final m in arabe.mots) m.mot};
    for (final f in Directory('assets/lessons').listSync().whereType<File>()) {
      if (!f.path.contains('arabe') || !f.path.endsWith('.json')) continue;
      final d = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
      for (final r in (d['revision'] as List?) ?? const []) {
        final prompt = (r as Map<String, dynamic>)['prompt'] as String? ?? '';
        if (!prompt.startsWith('Que veut dire')) continue;
        for (final m in motArabe.allMatches(prompt)) {
          if (mots.contains(m.group(0))) {
            expect(arabe.sensRevises, contains(m.group(0)), reason: '${f.path} : $prompt');
          }
        }
      }
    }
    for (final def in arabe.ateliers) {
      for (final q in series(def, graines: 8)) {
        if (!q.cle!.startsWith('sens:')) continue;
        expect(arabe.sensRevises, isNot(contains(q.affiche)), reason: '${def.id} : ${q.cle}');
      }
    }
  });

  test('au niveau 3 et après, le rappel ne reprend plus les questions écrites du niveau 1', () async {
    await progressStore.load(profileId: 'regles4');
    final atelierDe = {for (final q in arabe.questions) q.id: q.atelier};
    var ecritesVues = 0;
    for (final def in arabe.ateliers) {
      if ((arabe.niveaux[def.id] ?? 0) < 3) continue;
      for (final q in series(def, graines: 10)) {
        if (!q.cle!.startsWith('ecrite:')) continue;
        ecritesVues++;
        final de = atelierDe[q.cle!.substring('ecrite:'.length)]!;
        expect(arabe.niveaux[de], isNot(1), reason: '${def.id} : ${q.cle}');
      }
    }
    expect(ecritesVues, greaterThan(0));
  });

  test('ج (son point est dans son ventre) n\'est jamais dans une question « dessus ou dessous »', () async {
    await progressStore.load(profileId: 'regles5');
    for (final def in arabe.ateliers) {
      for (final q in series(def, graines: 8)) {
        final cle = q.cle!;
        expect(cle == 'dessus:jim' || cle == 'devinette:jim', isFalse, reason: '${def.id} : $cle');
        expect(cle.startsWith('vf:ج a son point'), isFalse, reason: '${def.id} : $cle');
      }
    }
  });

  test('la dictée ne donne que des mots dont chaque lettre s\'entend avec la voix provisoire', () async {
    await progressStore.load(profileId: 'regles10');
    final ateliersDictee = [for (final a in arabe.ateliers) if (a.ecriture.contains('mot:dictee')) a];
    expect(ateliersDictee, isNotEmpty);
    expect(arabe.voixArabe, isFalse);
    // Avec la voix arabe (enregistrements humains), ces lettres reviennent dans la dictée.
    final avecVoix = Arabe.parse(
      File('assets/arabe/lettres.json').readAsStringSync().replaceFirst('"voix_arabe": false', '"voix_arabe": true'),
      File('assets/arabe/mots.json').readAsStringSync(),
      File('assets/arabe/questions.json').readAsStringSync(),
      File('assets/arabe/ateliers.json').readAsStringSync(),
      File('assets/path.json').readAsStringSync(),
    );
    expect(avecVoix.voixArabe, isTrue);
    var revenues = 0;
    for (final def in ateliersDictee) {
      final dictes = <String>{};
      for (var g = 0; g < 60; g++) {
        final t = exercices(def, g).ecrire('mot:dictee')!;
        expect(t.mode, 'dictee', reason: def.id);
        dictes.add(t.texte);
        final mal = arabe.lettresDu(t.texte).where(EcritureAtelier.malEntendues.contains);
        expect(mal, isEmpty, reason: '${def.id} : ${t.texte}');
        // L'atelier tel que le voit cette seconde instance (connuesA cherche sa place dans la liste).
        final dv = avecVoix.ateliers.firstWhere((a) => a.id == def.id);
        final v = Exercices(avecVoix, avecVoix.connuesA(dv),
                focus: [for (final n in dv.nouvelles) avecVoix.lettre(n)!],
                voyelles: dv.voyelles,
                atelier: dv,
                hasard: Random(g))
            .ecrire('mot:dictee')!;
        if (avecVoix.lettresDu(v.texte).any(EcritureAtelier.malEntendues.contains)) revenues++;
      }
      expect(dictes.length, greaterThan(2), reason: '${def.id} : la dictée doit varier');
    }
    expect(revenues, greaterThan(0));
  });

  group('les exercices sur la notion (a11, a13 à a15)', () {
    const tatweel = 'ـ';
    List<QuestionRevision> tirer(String atelier, String type, {int n = 60}) {
      final def = arabe.atelier(atelier)!;
      expect(def.types, contains(type), reason: '$atelier : $type');
      final out = <QuestionRevision>[];
      for (var g = 0; g < n; g++) {
        final q = exercices(def, g).creer(type, 'Atelier');
        if (q != null) out.add(q);
      }
      expect(out, isNotEmpty, reason: '$atelier : $type');
      return out;
    }

    test('a11 : la forme de la lettre au début, au milieu, à la fin', () async {
      await progressStore.load(profileId: 'regles6');
      final sortes = <String>{};
      for (final q in [...tirer('a11-formes', 'forme'), ...tirer('a11-formes', 'forme-lettre')]) {
        bienFormee(q, 'a11');
        sortes.add(q.cle!.split(':').first);
        final formes = [q.affiche ?? '', for (final c in q.choix) c.texte];
        expect(formes.any((f) => f.contains(tatweel)), isTrue, reason: q.cle);
        // Une lettre qui ne donne pas la main (ا د ذ ر ز و) n'a jamais de trait après elle.
        for (final l in arabe.lettres.where((l) => !l.lie)) {
          for (final f in formes) {
            expect(f.contains('${l.lettre}$tatweel'), isFalse, reason: '${q.cle} : $f');
          }
        }
      }
      expect(sortes, containsAll(['forme', 'forme-ecrit', 'forme-lettre']));
    });

    test('a13 et a15 : repérer le soukoun ou la chadda', () async {
      await progressStore.load(profileId: 'regles7');
      for (final at in ['a13-soukoun-chadda', 'a15-mots-coran']) {
        for (final q in tirer(at, 'qui-signe')) {
          bienFormee(q, at);
          final signe = q.cle!.startsWith('qui-chadda:') ? 'ّ' : 'ْ';
          final bonne = q.choix.firstWhere((c) => c.juste).texte;
          final lettre = bonne == 'ا' ? '[اأإآ]' : bonne;
          expect(RegExp('$lettre[ً-ْ]*$signe').hasMatch(q.affiche!), isTrue, reason: '${q.cle} : $bonne');
        }
        for (final q in tirer(at, 'soukoun-chadda')) {
          bienFormee(q, at);
          final chadda = q.affiche!.contains('ّ');
          expect(chadda != q.affiche!.contains('ْ'), isTrue, reason: q.cle);
          expect(q.choix.firstWhere((c) => c.juste).texte, chadda ? 'Une chadda' : 'Un soukoun');
        }
      }
    });

    test('a14 et a15 : la voyelle longue ou courte', () async {
      await progressStore.load(profileId: 'regles8');
      for (final q in tirer('a14-voyelles-longues', 'longue')) {
        bienFormee(q, 'a14');
        final bonne = q.choix.firstWhere((c) => c.juste).texte;
        final longue = RegExp('[اوي]\$').hasMatch(bonne);
        expect(longue, q.prompt.contains('longue'), reason: '${q.cle} : $bonne');
        for (final c in q.choix.where((c) => !c.juste)) {
          expect(RegExp('[اوي]\$').hasMatch(c.texte), !longue, reason: '${q.cle} : ${c.texte}');
        }
      }
      for (final at in ['a14-voyelles-longues', 'a15-mots-coran']) {
        for (final q in tirer(at, 'qui-allonge')) {
          bienFormee(q, at);
          final bonne = q.choix.firstWhere((c) => c.juste).texte;
          expect('اوي'.contains(bonne), isTrue, reason: '${q.cle} : $bonne');
          final avant = {'ا': 'َ', 'و': 'ُ', 'ي': 'ِ'}[bonne]!;
          expect(RegExp('$avant[ً-ْ]*$bonne(?![ً-ْ])').hasMatch(q.affiche!), isTrue,
              reason: '${q.cle} : $bonne');
        }
      }
    });
  });

  test('a16 à a18 : « Comment se lit ce mot ? » a des pièges de règle, et aucun choix n\'est lu', () async {
    await progressStore.load(profileId: 'regles9');
    final parMot = {for (final m in arabe.mots) m.mot: m};
    final themes = <String>{};
    for (final at in ['a16-qamar', 'a17-chams', 'a18-tanwin']) {
      final def = arabe.atelier(at)!;
      for (var g = 0; g < 80; g++) {
        final q = exercices(def, g).creer('lire-mot', 'Atelier');
        if (q == null) continue;
        bienFormee(q, at);
        final m = parMot[q.affiche]!;
        final textes = [for (final c in q.choix) c.texte];
        final d = m.dit;
        switch (m.theme) {
          case 'al':
            expect(textes, contains(d.substring(3)), reason: '$at : ${m.mot} sans ال');
          case 'chams':
            expect(textes, contains('al-${d.substring(d.indexOf('-') + 1)}'), reason: '$at : ${m.mot}, ل dit à tort');
          case 'tanwin':
            expect(textes, contains(d.substring(0, d.length - 1)), reason: '$at : ${m.mot} sans le n');
          default:
            fail('$at : ${m.mot} (${m.theme}) n\'est pas un mot de l\'atelier');
        }
        themes.add(m.theme);
        expect(q.choix.every((c) => c.voix == null), isTrue, reason: '$at : la voix donnerait la réponse');
      }
    }
    expect(themes, containsAll(['al', 'chams', 'tanwin']));
  });
}
