import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/router/placeholder_page.dart';
import 'club_admins_view.dart';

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
        ('+ Yeni Etkinlik Oluştur', () => context.push(AppRoutes.createEvent)),
        ('Tümünü gör', () => context.go(AppRoutes.myEvents)),
        ('Yetkilileri yönet', () => ClubAdminsSheet.show(context)),
        ('Öğrenci görünümüne dön', () => context.go(AppRoutes.forYou)),
      ],
    );
  }
}
