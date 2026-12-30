import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../theme.dart';
import '../content/contenu.dart';
import '../models/pause_question.dart';
import 'ecoute.dart';
import 'jeu_arche/jeu_arche.dart';
import 'pause_question.dart';

/// Adresse d'un fichier de `web/videos/`, publié avec le site (hébergé sur GitHub Pages).
/// Sur le web, l'adresse est relative au site ; sur téléphone, c'est l'adresse complète.
Uri videoUri(String file) => Contenu.media(file);

/// La vidéo d'une leçon. Rien ne se charge avant que l'enfant touche ▶ :
/// on affiche d'abord une image légère, et la vidéo n'est téléchargée qu'à ce moment-là.
/// Pause : un bouton ⏸ toujours visible pendant la lecture (à moitié effacé quand la souris n'est pas
/// sur la vidéo), ou un toucher n'importe où sur l'image
/// (une couche transparente posée au-dessus, car sur le web la vidéo ne reçoit pas les touchers).
///
/// Récits : avec [pause], la vidéo s'arrête sur sa question, à chaque fois qu'on la revoit. Sur le web,
/// on ne peut ni flouter ni recouvrir proprement la vidéo, et l'instant exact de l'arrêt n'est connu
/// qu'à 200 ms près : la lecture s'arrête juste avant `pause.t`, l'image figée exacte se pose dessus
/// ([PauseQuestionOverlay]), puis la vidéo reprend à `pause.t`. Rien ne l'annonce sur la barre de
/// lecture : la question reste une surprise, comme au cinéma (choix du 28 décembre 2026).
class LessonVideo extends StatefulWidget {
  const LessonVideo({super.key, required this.id, this.pause, this.pauseJeu, this.onPause});

  /// Nom des fichiers, sans extension : `web/videos/<id>.mp4` et `web/videos/<id>.jpg`.
  final String id;

  /// La question du milieu de la vidéo, sinon null.
  final PauseQuestion? pause;

  /// Récits choisis : un jeu à la place de la question ; il s'ouvre en grand, puis la vidéo reprend.
  final PauseJeu? pauseJeu;

  /// L'instant de la pause (question ou jeu), s'il y en a une.
  Duration? get _moment => pause?.moment ?? pauseJeu?.moment;

  /// Prévenu quand la vidéo s'arrête sur sa question (true) et quand elle repart (false).
  final ValueChanged<bool>? onPause;

  @override
  State<LessonVideo> createState() => _LessonVideoState();
}

class _LessonVideoState extends State<LessonVideo> {
  VideoPlayerController? _controller;
  bool _loading = false;
  bool _failed = false;

  /// La souris est sur la vidéo : le bouton pause est net ; sinon il s'efface à moitié.
  bool _hover = false;

  /// La question est à l'écran / a été posée depuis le dernier passage avant elle.
  bool _enPause = false;
  bool _posee = false;

  @override
  void dispose() {
    Ecoute.lacher(this);
    _controller?.dispose();
    super.dispose();
  }

  void _refresh() {
    _surveiller();
    if (mounted) setState(() {});
  }

  /// Arrête la vidéo juste avant sa question (le lecteur web ne donne la position qu'à ~200 ms près).
  void _surveiller() {
    final m = widget._moment;
    final c = _controller;
    if (m == null || c == null || _enPause) return;
    final ici = c.value.position;
    // On revient avant la question (vidéo revue, ou barre ramenée en arrière) : elle sera reposée.
    if (_posee && ici < m - const Duration(seconds: 1)) _posee = false;
    if (_posee || !c.value.isPlaying) return;
    final avant = m - const Duration(milliseconds: 250);
    // Seulement en lisant jusqu'à la question : pas si l'on a sauté plus loin avec la barre.
    if (ici >= avant && ici < m + const Duration(milliseconds: 1500)) {
      _posee = true;
      _enPause = true;
      c.pause();
      widget.onPause?.call(true);
      if (widget.pause == null && widget.pauseJeu != null) _ouvrirJeu(widget.pauseJeu!);
    }
  }

  /// Le jeu s'ouvre en grand par-dessus la leçon ; quand il est fini (ou fermé), la vidéo reprend.
  Future<void> _ouvrirJeu(PauseJeu j) async {
    await Navigator.of(context).push(MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (ctx) => Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: switch (j.jeu) {
              'arche' => JeuArche(
                  color: AppColors.teal,
                  finLabel: 'La suite de l\'histoire',
                  onFini: () => Navigator.of(ctx).pop(),
                ),
              _ => TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Continuer')),
            },
          ),
        ),
      ),
    ));
    _reprendre();
  }

  void _reprendre() {
    final c = _controller;
    final m = widget._moment;
    if (!mounted) return;
    setState(() => _enPause = false);
    widget.onPause?.call(false);
    if (c == null || m == null) return;
    c.seekTo(m).then((_) {
      if (!mounted) return;
      Ecoute.prendre(this, () => _controller?.pause());
      c.play();
    });
  }

  Future<void> _start() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    final controller = VideoPlayerController.networkUrl(videoUri('${widget.id}.mp4'));
    try {
      await controller.initialize();
      controller.addListener(_refresh);
      // L'image figée de la question se charge pendant la lecture, pour être prête à l'arrêt.
      final p = widget.pause;
      if (p != null && mounted) {
        precacheImage(NetworkImage(videoUri(p.image).toString()), context).catchError((_) {});
      }
      Ecoute.prendre(this, () => _controller?.pause());
      await controller.play();
      if (!mounted) {
        controller.dispose();
        return;
      }
      setState(() {
        _controller = controller;
        _loading = false;
      });
    } catch (_) {
      controller.dispose();
      if (mounted) {
        setState(() {
          _loading = false;
          _failed = true;
        });
      }
    }
  }

  void _toggle() {
    final c = _controller;
    if (c == null || _enPause) return;
    if (c.value.isPlaying) {
      c.pause();
    } else {
      if (c.value.position >= c.value.duration) c.seekTo(Duration.zero);
      Ecoute.prendre(this, () => _controller?.pause());
      c.play();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _controller;
    final ready = c != null && c.value.isInitialized;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AspectRatio(
      aspectRatio: 16 / 9,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (ready)
            VideoPlayer(c!)
          else
            Image.network(
              videoUri('${widget.id}.jpg').toString(),
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(color: AppColors.tealBg),
            ),
          if (ready && !_enPause)
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _toggle,
                child: const SizedBox.expand(),
              ),
            ),
          if (ready && c!.value.isPlaying && !_enPause)
            Positioned(
              left: 10,
              bottom: 14,
              child: AnimatedOpacity(
                opacity: _hover ? 1 : 0.35,
                duration: const Duration(milliseconds: 250),
                child: Semantics(
                button: true,
                label: 'Mettre la vidéo en pause',
                child: GestureDetector(
                  onTap: _toggle,
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.85),
                      shape: BoxShape.circle,
                      boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 8)],
                    ),
                    child: const Icon(Icons.pause_rounded, size: 34, color: AppColors.green),
                  ),
                ),
              ),
              ),
            ),
          if (!_enPause && (!ready || !c!.value.isPlaying))
            Center(
              child: _loading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Semantics(
                      button: true,
                      label: ready ? 'Reprendre la vidéo' : 'Regarder la vidéo',
                      child: GestureDetector(
                        onTap: ready ? _toggle : _start,
                        child: Container(
                          width: 76,
                          height: 76,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.92),
                            shape: BoxShape.circle,
                            boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 12)],
                          ),
                          child: const Icon(Icons.play_arrow_rounded, size: 50, color: AppColors.green),
                        ),
                      ),
                    ),
            ),
          if (_failed)
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text('La vidéo ne se charge pas. Vérifie ta connexion internet.',
                    style: bodyStyle(13, color: AppColors.sunInk)),
              ),
            ),
          if (_enPause && widget.pause != null)
            Positioned.fill(
              child: PauseQuestionOverlay(question: widget.pause!, video: widget.id, onFini: _reprendre),
            ),
          if (ready)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: VideoProgressIndicator(
                c!,
                allowScrubbing: !_enPause,
                colors: const VideoProgressColors(
                  playedColor: AppColors.sun,
                  bufferedColor: Color(0x66FFFFFF),
                  backgroundColor: Color(0x33000000),
                ),
              ),
            ),
        ],
      ),
      ),
    );
  }
}
