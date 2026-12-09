import 'package:flutter/material.dart';

import '../models/lesson.dart';
import '../models/quran.dart';
import '../theme.dart';
import 'surah_card.dart' show quranStyle;

/// « Pour les parents », sous chaque leçon : l'idée pour prolonger à la maison,
/// les sources de la leçon et son état de relecture par le comité.
class ParentsPanel extends StatelessWidget {
  const ParentsPanel({super.key, required this.lesson, this.ouvert = false});

  final Lesson lesson;

  /// Déjà ouvert (dans la feuille « Pour les parents » de la leçon).
  final bool ouvert;

  static const _types = {
    'coran': 'Coran',
    'hadith': 'Hadith',
    'sira': 'Sira',
    'tafsir': 'Tafsir',
  };

  @override
  Widget build(BuildContext context) {
    final validated = lesson.status == 'validee';
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFDDE1E7), width: 1.5),
      ),
      child: Theme(
        // Sans les traits de séparation par défaut d'ExpansionTile.
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: ouvert,
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          leading: const Icon(Icons.lock_outline_rounded, color: AppColors.muted),
          title: Text('Pour les parents', style: titleStyle(17)),
          subtitle: Text('Une idée pour la maison, et les sources',
              style: bodyStyle(13, weight: FontWeight.w500, color: AppColors.muted)),
          children: [
            Text('À FAIRE ENSEMBLE',
                style: bodyStyle(12, weight: FontWeight.w800, color: AppColors.muted)),
            const SizedBox(height: 4),
            Text(lesson.parentTip, style: bodyStyle(15, weight: FontWeight.w600, height: 1.4)),
            const SizedBox(height: 14),
            Text('LES SOURCES DE CETTE LEÇON',
                style: bodyStyle(12, weight: FontWeight.w800, color: AppColors.muted)),
            const SizedBox(height: 6),
            for (final s in lesson.sources)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 3),
                      child: Icon(Icons.menu_book_rounded, size: 16, color: AppColors.green),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _types.containsKey(s.type) ? '${_types[s.type]} · ${s.reference}' : s.reference,
                            style: bodyStyle(14, weight: FontWeight.w800),
                          ),
                          if (s.type == 'coran') _ArabicPassage(reference: s.reference),
                          if (s.note != null && s.note!.isNotEmpty)
                            Text(s.note!,
                                style: bodyStyle(13, weight: FontWeight.w500, color: AppColors.muted, height: 1.35)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: validated ? AppColors.goodBg : AppColors.sunBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Icon(validated ? Icons.verified_rounded : Icons.hourglass_top_rounded,
                      size: 20, color: validated ? AppColors.green : AppColors.sunInk),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      validated
                          ? 'Relue et validée par le comité${lesson.validatedBy != null ? ' (${lesson.validatedBy})' : ''}.'
                          : 'Brouillon : pas encore relue par le comité religieux.',
                      style: bodyStyle(13, weight: FontWeight.w700,
                          color: validated ? AppColors.green : AppColors.sunText),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Le texte arabe du passage cité (uthmani, Mushaf de Médine), avec le numéro de chaque verset.
class _ArabicPassage extends StatelessWidget {
  const _ArabicPassage({required this.reference});

  final String reference;

  static String _digits(int n) =>
      n.toString().split('').map((d) => '٠١٢٣٤٥٦٧٨٩'[int.parse(d)]).join();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, CitedPassage>>(
      future: CitedPassage.all(),
      builder: (context, snap) {
        final p = snap.data?[reference];
        if (p == null) return const SizedBox.shrink();
        final text = [
          for (var i = 0; i < p.verses.length; i++) '${p.verses[i]} ﴿${_digits(p.from + i)}﴾',
        ].join(' ');
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
          decoration: BoxDecoration(
            color: const Color(0xFFFBF8EF),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE9DFC4)),
          ),
          child: Text(
            text,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.right,
            style: quranStyle(20),
          ),
        );
      },
    );
  }
}
