import 'package:flutter/material.dart';

import '../theme.dart';

/// Bouton rond « retour » de 44 px (taille minimale pour les petits doigts).
class RoundBackButton extends StatelessWidget {
  const RoundBackButton({super.key, this.label = 'Retour', this.borderColor = AppColors.line});

  final String label;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: Colors.white,
        shape: CircleBorder(side: BorderSide(color: borderColor, width: 1.5)),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => Navigator.of(context).maybePop(),
          child: const SizedBox(
            width: 44,
            height: 44,
            child: Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: AppColors.ink),
          ),
        ),
      ),
    );
  }
}

/// En-tête d'écran : bouton retour, petit sur-titre coloré, titre.
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({
    super.key,
    required this.overline,
    required this.title,
    required this.overlineColor,
    this.borderColor = AppColors.line,
  });

  final String overline;
  final String title;
  final Color overlineColor;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        RoundBackButton(borderColor: borderColor),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(overline, style: bodyStyle(13, weight: FontWeight.w800, color: overlineColor)),
              Text(title, style: titleStyle(22)),
            ],
          ),
        ),
      ],
    );
  }
}

/// Carte blanche arrondie avec bordure.
class SoftCard extends StatelessWidget {
  const SoftCard({
    super.key,
    required this.child,
    this.color = Colors.white,
    this.borderColor = AppColors.line,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
  });

  final Widget child;
  final Color color;
  final Color borderColor;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor, width: 1.5),
      ),
      child: child,
    );
  }
}

/// Gros bouton plein, en forme de pilule.
class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.background = AppColors.green,
    this.foreground = Colors.white,
    this.height = 52,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color background;
  final Color foreground;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          shape: const StadiumBorder(),
          textStyle: bodyStyle(16, weight: FontWeight.w800),
        ),
        onPressed: onPressed,
        child: Text(label, textAlign: TextAlign.center),
      ),
    );
  }
}

/// Barre de progression arrondie.
class ProgressBar extends StatelessWidget {
  const ProgressBar({
    super.key,
    required this.value,
    required this.color,
    this.track = const Color(0xFFE3EEE6),
    this.height = 12,
  });

  final double value;
  final Color color;
  final Color track;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(height / 2),
      child: LinearProgressIndicator(
        value: value.clamp(0.0, 1.0),
        minHeight: height,
        color: color,
        backgroundColor: track,
      ),
    );
  }
}

/// Bandeau de retour (bravo / réessaie).
class FeedbackBanner extends StatelessWidget {
  const FeedbackBanner({super.key, required this.text, required this.positive});

  final String text;
  final bool positive;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: positive ? AppColors.goodBg : AppColors.sunBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (positive) ...[
            const Icon(Icons.check_rounded, color: AppColors.green),
            const SizedBox(width: 10),
          ],
          Expanded(child: Text(text, style: bodyStyle(15))),
        ],
      ),
    );
  }
}
