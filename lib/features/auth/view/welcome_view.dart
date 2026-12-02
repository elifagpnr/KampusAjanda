import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/router/placeholder_page.dart';

/// Ekran 01: Karşılama (Elif)
/// Geçici sayfa. Gerçek tasarım yazılınca PlaceholderPage kaldırılacak.
class WelcomeView extends StatelessWidget {
  const WelcomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaceholderPage(
      screen: '01',
      title: 'Karşılama',
      links: [
        ('Giriş Yap', () => context.push(AppRoutes.login)),
        ('Kayıt Ol', () => context.push(AppRoutes.register)),
      ],
    );
  }
}
