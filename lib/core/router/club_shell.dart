import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'adaptive_nav.dart';

/// Kulüp yetkilisinin menüsü: Panel (10) / Etkinlikler (12).
/// Öğrenci menüsünden (app_shell.dart) ayrıdır; "Öğrenci görünümüne dön"
/// butonu öğrenci menüsüne geri götürür.
class ClubShell extends StatelessWidget {
  const ClubShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return AdaptiveNavScaffold(
      navigationShell: navigationShell,
      items: const [
        NavItem(Icons.grid_view, 'Panel'),
        NavItem(Icons.event_note, 'Etkinlikler'),
      ],
    );
  }
}
