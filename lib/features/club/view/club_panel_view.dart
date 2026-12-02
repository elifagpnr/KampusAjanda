import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/router/placeholder_page.dart';

/// Ekran 10: Kulüp Paneli (Nisa)
/// Geçici sayfa. Gerçek tasarım yazılınca PlaceholderPage kaldırılacak.
class ClubPanelView extends StatelessWidget {
  const ClubPanelView({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaceholderPage(
      screen: '10',
      title: 'Kulüp Paneli',
      links: [
        ('Yetkililer', () => context.push(AppRoutes.clubAdmins)),
        ('Etkinlik Oluştur', () => context.push(AppRoutes.createEvent)),
        ('Etkinliklerim', () => context.push(AppRoutes.myEvents)),
        ('Öğrenci görünümüne dön', () => context.go(AppRoutes.forYou)),
      ],
    );
  }
}
