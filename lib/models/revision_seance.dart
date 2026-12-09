import 'dart:math';

import 'atelier.dart';

import 'frise.dart';
import 'lesson.dart';
import 'progress.dart';
import 'quran.dart';
import 'revision.dart';

/// Une séance « Je me souviens » : 3 questions de leçons, puis une question « bonus »
/// (« Écoute et retrouve » une sourate, ou « Remets dans l'ordre » des moments de la frise).
///
/// La difficulté suit la leçon : une leçon à revoir (boîte 0) reprend sa question ; une leçon
/// déjà revue passe à une question de révision plus difficile (difficulté 2, puis 3), écrite
/// dans le fichier de la leçon. Les réponses sont toujours mélangées.

/// Un choix de réponse, avec ses voix (questions/… : en ligne ; assets/… : dans l'appli).
class ChoixRevision {
  const ChoixRevision(
      {required this.texte, required this.juste, required this.retour, this.voix, this.voixRetour, this.retourSons = const []});

  final String texte;
  final bool juste;
  final String retour;
  final String? voix;
  final String? voixRetour;

  /// Des sons dits après le retour (la bonne syllabe, dans un atelier d'arabe).
  final List<String> retourSons;
}

/// Une question à choix : une question de leçon, de révision, ou « Écoute et retrouve ».
class QuestionRevision {
  const QuestionRevision({
    required this.titre,
    required this.prompt,
    required this.voixPrompt,
    required this.choix,
    this.lecon,
    this.sonAvant,
    this.sonApres,
    this.affiche,
    this.lettre,
    this.cle,
  });

  /// « De la leçon … », « Écoute et retrouve »…
  final String titre;
  final String prompt;
  final String voixPrompt;
  final List<ChoixRevision> choix;

  /// La leçon révisée (sa fiche avance ou recule selon la réponse), ou null pour un bonus.
  final String? lecon;

  /// Un son à écouter avant la question (le verset d'« Écoute et retrouve »).
  final String? sonAvant;

  /// Un son à écouter juste après la question (la syllabe d'un atelier d'arabe).
  final String? sonApres;

  /// Ce qu'on montre en grand (une lettre, une syllabe, un mot arabe).
  final String? affiche;

  /// La lettre révisée (sa fiche avance ou recule selon la réponse), ou null.
  final String? lettre;

  /// Ce qui rend la question unique (« points:ba »), pour ne pas la reposer trop vite.
  final String? cle;
}

/// « Remets dans l'ordre » : des moments de la frise, à toucher du premier au dernier.
class OrdreRevision {
  const OrdreRevision({required this.recit, required this.moments});

  final String recit;

  /// Dans le bon ordre : (titre, voix).
  final List<(String, String)> moments;

  static const voixPrompt = 'questions/ordre-q.mp3';
  static const voixPasEncore = 'questions/ordre-pas-encore.mp3';
}

class SeanceRevision {
  SeanceRevision(this.questions, this.bonus, [this.pratique]);

  final List<QuestionRevision> questions;

  /// « J'écris » ([TraceExercice]) ou « Je dis » ([DisExercice]), à tour de rôle : une lettre
  /// qui revient aujourd'hui (ou un mot avec elle), ou null.
  final Object? pratique;

  /// Un [QuestionRevision] (Écoute et retrouve) ou un [OrdreRevision], ou null.
  final Object? bonus;

  int get taille => questions.length + (pratique == null ? 0 : 1) + (bonus == null ? 0 : 1);

  static final _latin = RegExp(r'[A-Za-zÀ-ÿ]');

  /// Prépare la séance pour l'enfant qui joue.
  static Future<SeanceRevision> preparer({Random? hasard}) async {
    final r = hasard ?? Random();
    final questions = <QuestionRevision>[];
    for (final id in revisions.seance()) {
      final l = await LessonRepository.byId(id);
      if (l != null) questions.add(_question(l, revisions.boite(id), r));
    }
    // Les lettres arabes qui reviennent aujourd'hui : une ou deux questions (models/atelier.dart).
    if (questions.isNotEmpty) questions.addAll(await questionsLettresDues(r));
    // Une séance sur deux on écrit, l'autre on dit (et si l'un manque, l'autre).
    Object? pratique;
    if (questions.isNotEmpty) {
      final ecrire = revisions.seancesFaites.isEven;
      pratique = ecrire ? (await ecritureDue(r) ?? await direDue(r)) : (await direDue(r) ?? await ecritureDue(r));
    }
    Object? bonus;
    try {
      // À tour de rôle : « Écoute et retrouve », « Remets dans l'ordre », « Écoute et touche la lettre ».
      final bonus3 = <Future<Object?> Function()>[() => _ecoute(r), () => _ordre(r), () => ecouteLettre(r)];
      final debut = revisions.seancesFaites % 3;
      for (var k = 0; k < 3 && bonus == null; k++) {
        bonus = await bonus3[(debut + k) % 3]();
      }
    } catch (_) {
      bonus = null;
    }
    return SeanceRevision(questions, bonus, pratique);
  }

  /// La question d'une leçon, selon ce que l'enfant en sait déjà.
  static QuestionRevision _question(Lesson l, int boite, Random r) {
    final voulue = boite <= 0 ? 0 : (boite == 1 ? 2 : 3);
    final candidates = voulue == 0 ? const <RevisionQuestion>[] : l.revision.where((q) => q.difficulte == voulue).toList();
    final secours = voulue == 0 ? const <RevisionQuestion>[] : l.revision;
    final q = candidates.isNotEmpty
        ? candidates[r.nextInt(candidates.length)]
        : (secours.isNotEmpty && boite > 0 ? secours[r.nextInt(secours.length)] : null);
    final titre = 'De la leçon « ${l.title} »';
    if (q == null) {
      // La question de la leçon.
      return QuestionRevision(
        titre: titre,
        lecon: l.id,
        prompt: l.question,
        voixPrompt: 'questions/${l.id}-q.mp3',
        choix: [
          for (var i = 0; i < l.choices.length; i++)
            ChoixRevision(
              texte: l.choices[i].text,
              juste: l.choices[i].correct,
              retour: l.choices[i].feedback,
              voix: _latin.hasMatch(l.choices[i].text) ? 'questions/${l.id}-c${i + 1}.mp3' : null,
              voixRetour: 'questions/${l.id}-r${i + 1}.mp3',
            ),
        ]..shuffle(r),
      );
    }
    final base = 'questions/${l.id}-v${q.rang}';
    if (q.vraiFaux) {
      return QuestionRevision(
        titre: titre,
        lecon: l.id,
        prompt: 'Vrai ou faux ? ${q.prompt}',
        voixPrompt: '$base-q.mp3',
        choix: [
          ChoixRevision(texte: 'Vrai', juste: q.vrai == true, retour: q.feedback, voix: 'questions/vrai.mp3', voixRetour: '$base-r.mp3'),
          ChoixRevision(texte: 'Faux', juste: q.vrai == false, retour: q.feedback, voix: 'questions/faux.mp3', voixRetour: '$base-r.mp3'),
        ],
      );
    }
    return QuestionRevision(
      titre: titre,
      lecon: l.id,
      prompt: q.prompt,
      voixPrompt: '$base-q.mp3',
      choix: [
        for (var i = 0; i < q.choices.length; i++)
          ChoixRevision(
            texte: q.choices[i].text,
            juste: q.choices[i].correct,
            retour: q.choices[i].feedback,
            voix: _latin.hasMatch(q.choices[i].text) ? '$base-c${i + 1}.mp3' : null,
            voixRetour: '$base-r${i + 1}.mp3',
          ),
      ]..shuffle(r),
    );
  }

  /// « Écoute et retrouve » : un verset d'une sourate apprise ; de quelle sourate vient-il ?
  /// Il faut au moins 3 sourates apprises. Plus l'enfant en connaît, plus le verset peut
  /// venir du milieu de la sourate (plus difficile que le début).
  static Future<QuestionRevision?> _ecoute(Random r) async {
    final done = progressStore.done;
    final apprises = <int>{
      for (final l in await LessonRepository.all())
        if (l.surah != null && done.contains(l.id)) l.surah!,
    }.toList();
    if (apprises.length < 3) return null;
    apprises.shuffle(r);
    final bonne = apprises.first;
    final options = apprises.take(3).toList()..shuffle(r);
    final s = await Surah.load(bonne);
    final verset = apprises.length >= 6 && s.verses.length > 1 ? 1 + r.nextInt(s.verses.length) : 1;
    final noms = {for (final n in options) n: (await Surah.load(n)).name};
    return QuestionRevision(
      titre: 'Écoute et retrouve',
      prompt: 'Écoute bien : de quelle sourate vient ce verset ?',
      voixPrompt: 'questions/ecoute-q.mp3',
      sonAvant: 'assets/${QuranAudio.asset(bonne, verset)}',
      choix: [
        for (final n in options)
          ChoixRevision(
            texte: 'Sourate ${noms[n]}',
            juste: n == bonne,
            retour: n == bonne ? 'Oui ! C\'est la sourate ${noms[n]}.' : 'C\'était la sourate ${noms[bonne]}.',
            voix: 'questions/sourate-$n.mp3',
            voixRetour: n == bonne ? null : 'questions/sourate-$bonne-c-etait.mp3',
          ),
      ],
    );
  }

  /// « Remets dans l'ordre » : 3 moments vécus d'un même récit de la frise (4 quand l'enfant
  /// en a vécu au moins 6).
  static Future<OrdreRevision?> _ordre(Random r) async {
    final done = progressStore.done;
    final frise = await Frise.load();
    final recits = [
      for (final s in frise.strands)
        if (s.episodes.where((e) => e.isLived(done)).length >= 3) s,
    ];
    if (recits.isEmpty) return null;
    final s = recits[r.nextInt(recits.length)];
    final vecus = s.episodes.where((e) => e.isLived(done)).toList();
    final n = vecus.length >= 6 ? 4 : 3;
    final choisis = (List.of(vecus)..shuffle(r)).take(n).toList()
      ..sort((a, b) => s.episodes.indexOf(a).compareTo(s.episodes.indexOf(b)));
    return OrdreRevision(
      recit: s.title,
      moments: [for (final e in choisis) (e.title, 'questions/frise-${e.id}.mp3')],
    );
  }
}
