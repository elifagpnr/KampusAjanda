import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'adaptive_nav.dart';

/// Öğrenci menüsü: Sana Uygun / Takvim / Profil.
/// Telefonda altta, tablette ve yatay telefonda solda (ekran 13).
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return AdaptiveNavScaffold(
      navigationShell: navigationShell,
      items: const [
        NavItem(Icons.auto_awesome, 'Sana Uygun'),
        NavItem(Icons.calendar_month, 'Takvim'),
        NavItem(Icons.person, 'Profil'),
      ],
    );
  }
}
