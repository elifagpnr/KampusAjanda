import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/router/placeholder_page.dart';

/// Ekran 05: Ders Programım (Elif)
/// Geçici sayfa. Gerçek tasarım yazılınca PlaceholderPage kaldırılacak.
class ScheduleView extends StatelessWidget {
  const ScheduleView({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaceholderPage(
      screen: '05',
      title: 'Ders Programım',
      links: [
        ('Devam Et', () => context.go(AppRoutes.forYou)),
      ],
    );
  }
}
