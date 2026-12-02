import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/router/placeholder_page.dart';

/// Ekran 04: İlgi Alanları (Elif)
/// Geçici sayfa. Gerçek tasarım yazılınca PlaceholderPage kaldırılacak.
class InterestsView extends StatelessWidget {
  const InterestsView({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaceholderPage(
      screen: '04',
      title: 'İlgi Alanları',
      links: [
        ('Devam Et', () => context.go(AppRoutes.schedule)),
      ],
    );
  }
}
