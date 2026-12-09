part of '../lesson_screen.dart';

// Un choix de réponse : sa couleur selon qu'il est lu, juste ou faux.

final _arabic = RegExp(r'[\u0600-\u06FF]');

enum _ChoiceState { idle, read, right, wrong }

class _ChoiceButton extends StatelessWidget {
  const _ChoiceButton({required this.label, required this.state, required this.onTap});

  final String label;
  final _ChoiceState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color border) = switch (state) {
      _ChoiceState.idle => (Colors.white, AppColors.line),
      _ChoiceState.read => (const Color(0xFFF3F7FF), const Color(0xFF4C7BD0)),
      _ChoiceState.right => (AppColors.goodBg, AppColors.green),
      _ChoiceState.wrong => (AppColors.sunBg, const Color(0xFFE0A23C)),
    };
    return Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: border, width: 2),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            // Un mot arabe seul : au milieu, en grand, écrit de droite à gauche.
            child: _arabic.hasMatch(label) && !RegExp(r'[A-Za-z]').hasMatch(label)
                ? Center(child: Text(label, textDirection: TextDirection.rtl, style: arabeGrand(34)))
                : Align(
                    alignment: Alignment.centerLeft,
                    child: Text(label, style: bodyStyle(16, weight: FontWeight.w800, height: 1.3)),
                  ),
          ),
        ),
      ),
    );
  }
}
