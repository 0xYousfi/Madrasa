part of '../lesson_screen.dart';

// Les moments de la leçon (maquettes 12 à 17), un par écran : peu de texte pour l'enfant,
// la voix qui guide ; le texte entier et l'espace parents restent derrière un toucher.

extension _Moments on _LessonViewState {
  /// L'histoire : la scène en grand, la situation lue par la voix, « Lire toute l'histoire ».
  Widget _histoire(Universe universe) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(color: universe.bg, borderRadius: BorderRadius.circular(10)),
            child: Text(universe.label, style: bodyStyle(12, weight: FontWeight.w800, color: universe.fg)),
          ),
        ),
        const SizedBox(height: 6),
        Text(lesson.title, style: titleStyle(25)),
        const SizedBox(height: 12),
        // La scène : la vidéo de l'histoire, ou son dessin (décors seulement, aucun visage).
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(26),
            boxShadow: [BoxShadow(color: universe.fg.withValues(alpha: 0.18), offset: const Offset(0, 8))],
          ),
          child: lesson.video != null
              ? LessonVideo(id: lesson.video!, pause: lesson.pauseQuestion, pauseJeu: lesson.pauseJeu, onPause: _enPause)
              : LessonIllustration(name: lesson.illustration, alt: lesson.illustrationAlt),
        ),
        const SizedBox(height: 18),
        IgnorePointer(
          ignoring: _pauseVideo,
          child: AnimatedOpacity(
            opacity: _pauseVideo ? 0.3 : 1,
            duration: const Duration(milliseconds: 400),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ListenButton(text: '${lesson.situation} ${lesson.story}', rond: universe.fg),
                    const SizedBox(width: 14),
                    Expanded(child: Text(lesson.situation, style: bodyStyle(18, weight: FontWeight.w800, height: 1.3))),
                  ],
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => _histoireEntiere(context, lesson),
                    icon: const Icon(Icons.notes_rounded, color: AppColors.muted),
                    label: Text('Lire toute l\'histoire (avec Papa ou Maman)',
                        style: bodyStyle(14, weight: FontWeight.w700, color: AppColors.muted)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _basHistoire() => SizedBox(
        width: double.infinity,
        child: PillButton(
          label: lesson.surah != null ? 'La sourate' : (lesson.jeu != null ? 'À toi de jouer' : 'À toi de répondre'),
          height: 62,
          onPressed: () => _aller(lesson.surah != null ? _Moment.sourate : _apresHistoire),
        ),
      );

  /// La sourate de la leçon, un verset à la fois.
  Widget _sourate(Universe universe) => SourateVerset(
        number: lesson.surah!,
        color: universe.fg,
        onFini: () => _aller(_apresHistoire),
      );

  /// Après l'histoire (et sa sourate) : le jeu de la leçon s'il y en a un, sinon la question.
  _Moment get _apresHistoire => lesson.jeu != null ? _Moment.jeu : _Moment.question;

  /// Le moment de jeu (récits choisis) : il aide à comprendre la vidéo, puis on passe à la question.
  Widget _jeu(Universe universe) => switch (lesson.jeu) {
        'arche' => JeuArche(color: universe.fg, onFini: () => _aller(_Moment.question)),
        _ => const SizedBox.shrink(),
      };

  /// La question : la voix, les grosses tuiles ; on peut réessayer.
  Widget _question(Universe universe) {
    final picked = _picked;
    final solved = picked != null && lesson.choices[picked].correct;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 6),
        Row(
          children: [
            VoiceButton(
              label: 'Écouter la question et les réponses',
              color: universe.fg,
              size: 64,
              chemins: _lectureQuestion,
              quand: _montrerLue,
            ),
            const SizedBox(width: 14),
            Expanded(child: Text(lesson.question, style: titleStyle(23))),
          ],
        ),
        const SizedBox(height: 22),
        for (var i = 0; i < lesson.choices.length; i++) ...[
          TuileReponse(
            key: ValueKey('r$i'),
            texte: lesson.choices[i].text,
            grande: false,
            fete: solved && picked == i,
            etat: solved
                ? (lesson.choices[i].correct ? EtatTuile.juste : EtatTuile.efface)
                : (picked == i
                    ? EtatTuile.faux
                    : (_essayees.contains(i) ? EtatTuile.efface : (_lue == i ? EtatTuile.lu : EtatTuile.libre))),
            onTap: () => _repondre(i),
          ),
          const SizedBox(height: 14),
        ],
      ],
    );
  }

  /// Le bandeau : vert et la flèche vers la mission, ou sable (« Essaie encore »).
  Widget? _basQuestion() {
    final picked = _picked;
    if (picked == null) return null;
    final c = lesson.choices[picked];
    return BandeauReponse(
      key: ValueKey('b$picked'),
      juste: c.correct,
      retour: c.feedback,
      dernier: false,
      reessayer: !c.correct,
      reecouter: [Voix.retour(lesson.id, c.rang)],
      onSuite: () => _aller(_Moment.mission),
    );
  }

  /// La mission : une carte en grand, à faire dans la vraie vie ; une feuille pousse sur l'arbre.
  Widget _mission() {
    final nouvelle = !widget.review && !progressStore.done.contains(lesson.id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
          decoration: BoxDecoration(
            color: AppColors.sunBg,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: AppColors.sunLine, width: 3),
            boxShadow: const [BoxShadow(color: AppColors.sunLine, offset: Offset(0, 7))],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 92,
                  height: 92,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: AppColors.sunLine, offset: Offset(0, 4))],
                  ),
                  child: const Icon(Icons.track_changes_rounded, size: 56, color: AppColors.sun),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ListenButton(text: lesson.mission, rond: AppColors.sunInk, label: 'Écouter la mission'),
                  const SizedBox(width: 12),
                  Expanded(child: MissionBody(lessonId: lesson.id, mission: lesson.mission)),
                ],
              ),
              if (!progressStore.isClaimed(lesson.id) && !progressStore.isValidated(lesson.id)) ...[
                const SizedBox(height: 8),
                Text('Ou plus tard : elle t\'attend dans tes bonnes actions.',
                    style: bodyStyle(13, weight: FontWeight.w700, color: AppColors.sunInk)),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(color: AppColors.goodBg, borderRadius: BorderRadius.circular(22)),
          child: Row(
            children: [
              const Icon(Icons.eco_rounded, color: Color(0xFF4FA34A), size: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Text(nouvelle ? 'Une feuille va pousser sur ton arbre !' : 'Tu as revu cette leçon, bravo !',
                    style: bodyStyle(17, weight: FontWeight.w800, color: AppColors.green)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _basMission() => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PillButton(
            label: widget.review ? 'J\'ai revu !' : 'Continuer mon chemin',
            height: 62,
            onPressed: _terminer,
          ),
          TextButton.icon(
            onPressed: () => _pourLesParents(context, lesson),
            icon: const Icon(Icons.lock_outline_rounded, size: 16, color: AppColors.muted),
            label: Text('Pour les parents : l\'idée du jour et les sources',
                style: bodyStyle(13, weight: FontWeight.w700, color: AppColors.muted)),
          ),
        ],
      );
}

/// Toute l'histoire, à lire ensemble (le texte entier, avec le gras).
void _histoireEntiere(BuildContext context, Lesson lesson) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (sheet) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(sheet).size.height * 0.75),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: Text('Toute l\'histoire', style: titleStyle(22))),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(color: AppColors.sunBg, borderRadius: BorderRadius.circular(10)),
                    child: Text('À lire ensemble', style: bodyStyle(12, weight: FontWeight.w800, color: AppColors.sunInk)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Flexible(
                child: SingleChildScrollView(
                  child: Text.rich(
                    TextSpan(
                      style: bodyStyle(16, weight: FontWeight.w600, height: 1.5),
                      children: [
                        TextSpan(text: '${lesson.situation}\n\n'),
                        ...boldSpans(lesson.story, bodyStyle(16, weight: FontWeight.w800, height: 1.5)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  ListenButton(text: '${lesson.situation} ${lesson.story}', label: 'Écouter tout'),
                  const Spacer(),
                  FilledButton(
                    onPressed: () => Navigator.of(sheet).pop(),
                    style: FilledButton.styleFrom(backgroundColor: AppColors.green, shape: const StadiumBorder()),
                    child: const Text('Fermer'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// L'espace parents de la leçon (l'idée pour la maison, les sources), dans une feuille.
void _pourLesParents(BuildContext context, Lesson lesson) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (sheet) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(sheet).size.height * 0.8),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
          child: ParentsPanel(lesson: lesson, ouvert: true),
        ),
      ),
    ),
  );
}
