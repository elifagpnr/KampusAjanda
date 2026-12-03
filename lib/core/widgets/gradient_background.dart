import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Mockup'lardaki pembe → mavi yumuşak arka plan.
/// Kullanım: Scaffold(body: GradientBackground(child: ...))
class GradientBackground extends StatelessWidget {
  const GradientBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.bgPink, AppColors.bgPinkLight, AppColors.bgBlue],
        ),
      ),
      child: SizedBox.expand(child: child),
    );
  }
}
