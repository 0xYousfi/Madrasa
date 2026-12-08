import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../theme.dart';
import '../content/contenu.dart';
import 'ecoute.dart';

/// Adresse d'un fichier de `web/videos/`, publié avec le site (hébergé sur GitHub Pages).
/// Sur le web, l'adresse est relative au site ; sur téléphone, c'est l'adresse complète.
Uri videoUri(String file) => Contenu.media(file);

/// La vidéo d'une leçon. Rien ne se charge avant que l'enfant touche ▶ :
/// on affiche d'abord une image légère, et la vidéo n'est téléchargée qu'à ce moment-là.
/// Pause : un bouton ⏸ toujours visible pendant la lecture (à moitié effacé quand la souris n'est pas
/// sur la vidéo), ou un toucher n'importe où sur l'image
/// (une couche transparente posée au-dessus, car sur le web la vidéo ne reçoit pas les touchers).
class LessonVideo extends StatefulWidget {
  const LessonVideo({super.key, required this.id});

  /// Nom des fichiers, sans extension : `web/videos/<id>.mp4` et `web/videos/<id>.jpg`.
  final String id;

  @override
  State<LessonVideo> createState() => _LessonVideoState();
}

class _LessonVideoState extends State<LessonVideo> {
  VideoPlayerController? _controller;
  bool _loading = false;
  bool _failed = false;

  /// La souris est sur la vidéo : le bouton pause est net ; sinon il s'efface à moitié.
  bool _hover = false;

  @override
  void dispose() {
    Ecoute.lacher(this);
    _controller?.dispose();
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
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
    if (c == null) return;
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
          if (ready)
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _toggle,
                child: const SizedBox.expand(),
              ),
            ),
          if (ready && c!.value.isPlaying)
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
          if (!ready || !c!.value.isPlaying)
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
          if (ready)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: VideoProgressIndicator(
                c!,
                allowScrubbing: true,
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
