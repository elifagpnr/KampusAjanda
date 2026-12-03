import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Etkinliğin öğrencinin boş saatine uyumu (eşleştirme algoritmasından gelir).
enum FitStatus { fits, partly, conflicts }

/// Kartlardaki "Boşluğuna uyuyor" gibi küçük rozet.
/// Renk tek başına anlam taşımasın diye her zaman yazıyla birlikte (WCAG).
class FitBadge extends StatelessWidget {
  const FitBadge({super.key, required this.status, this.label});

  final FitStatus status;

  /// Varsayılan yazı yerine başka bir şey göstermek için (ör. "Kariyer ilgi alanı").
  final String? label;

  @override
  Widget build(BuildContext context) {
    final (text, fg, bg) = switch (status) {
      FitStatus.fits => ('Boşluğuna uyuyor', AppColors.greenText, AppColors.greenBg),
      FitStatus.partly => ('Kısmen çakışıyor', AppColors.yellowText, AppColors.yellowBg),
      FitStatus.conflicts => ('Dersle çakışıyor', AppColors.redText, AppColors.redBg),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
      child: Text(
        label ?? text,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: fg,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}
