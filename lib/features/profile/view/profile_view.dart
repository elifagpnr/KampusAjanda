import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/router/placeholder_page.dart';
import '../../club/view/club_activate_view.dart';

/// Ekran 09: Profil (Elif)
/// Geçici sayfa. Gerçek tasarım yazılınca PlaceholderPage kaldırılacak.
class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaceholderPage(
      screen: '09',
      title: 'Profil',
      links: [
        ('Kulüp hesabını etkinleştir', () => ClubActivateSheet.show(context)),
        ('Kulüp Paneli', () => context.go(AppRoutes.clubPanel)),
      ],
    );
  }
}
