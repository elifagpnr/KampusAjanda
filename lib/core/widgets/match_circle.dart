import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Kartın sağındaki uyum yüzdesi dairesi (%92 gibi).
/// 80 ve üstü yeşil, 50-79 sarı, altı kırmızı.
class MatchCircle extends StatelessWidget {
  const MatchCircle({super.key, required this.score, this.size = 52});

  /// 0-100 arası uyum puanı
  final int score;
  final double size;

  @override
  Widget build(BuildContext context) {
    final (fg, bg) = score >= 80
        ? (AppColors.greenText, AppColors.greenBg)
        : score >= 50
            ? (AppColors.yellowText, AppColors.yellowBg)
            : (AppColors.redText, AppColors.redBg);
    return Semantics(
      label: 'Uyum yüzde $score',
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          shape: BoxShape.circle,
          border: Border.all(color: fg, width: 2),
        ),
        child: Text(
          '%$score',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: fg,
                fontWeight: FontWeight.w700,
              ),
        ),
      ),
    );
  }
}
