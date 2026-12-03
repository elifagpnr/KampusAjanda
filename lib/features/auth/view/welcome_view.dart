import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import 'auth_widgets.dart';

/// Ekran 01: Karşılama (Elif)
class WelcomeView extends StatelessWidget {
  const WelcomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: AuthBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 0, 28, 32),
            child: Column(
              children: [
                const Spacer(flex: 2),
                const AppLogo(size: 88),
                const SizedBox(height: 18),
                Text('KampüsAjanda',
                    style: text.headlineMedium?.copyWith(color: Colors.white)),
                const SizedBox(height: 6),
                Text('Sana uygun kampüs etkinliklerini keşfet',
                    textAlign: TextAlign.center,
                    style: text.bodyMedium?.copyWith(color: Colors.white)),
                const Spacer(flex: 3),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.pink, // beyaz yazı pembede okunmaz (1.9:1)
                      foregroundColor: AppColors.navy,
                    ),
                    onPressed: () => context.push(AppRoutes.login),
                    child: const Text('Giriş Yap'),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white),
                    ),
                    onPressed: () => context.push(AppRoutes.register),
                    child: const Text('Kayıt Ol'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
