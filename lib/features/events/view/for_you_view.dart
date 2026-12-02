import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/router/placeholder_page.dart';

/// Ekran 06: Sana Uygun (Zeynep)
/// Geçici sayfa. Gerçek tasarım yazılınca PlaceholderPage kaldırılacak.
class ForYouView extends StatelessWidget {
  const ForYouView({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaceholderPage(
      screen: '06',
      title: 'Sana Uygun',
      links: [
        ('Örnek etkinlik detayı', () => context.push(AppRoutes.event('demo'))),
      ],
    );
  }
}
