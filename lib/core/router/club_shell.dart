import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Kulüp yetkilisinin alt menüsü: Panel (10) / Etkinlikler (12).
/// Öğrenci menüsünden (app_shell.dart) ayrıdır; "Öğrenci görünümüne dön"
/// butonu öğrenci menüsüne geri götürür.
class ClubShell extends StatelessWidget {
  const ClubShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.grid_view), label: 'Panel'),
          NavigationDestination(icon: Icon(Icons.event_note), label: 'Etkinlikler'),
        ],
      ),
    );
  }
}
