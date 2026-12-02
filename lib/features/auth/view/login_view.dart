import 'package:flutter/material.dart';

import '../../../core/router/placeholder_page.dart';

/// Ekran 02: Giriş (Elif)
/// Geçici sayfa. Gerçek tasarım yazılınca PlaceholderPage kaldırılacak.
class LoginView extends StatelessWidget {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderPage(screen: '02', title: 'Giriş');
  }
}
