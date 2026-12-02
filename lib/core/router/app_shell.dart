import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Alt menüyü (Sana Uygun / Takvim / Profil) taşıyan iskelet.
/// Geçici, sade bir menü. Zeynep kendi bottom_nav widget'ını ve
/// tablet için NavigationRail düzenini (ekran 13) buraya bağlayacak.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => navigationShell.goBranch(
          index,
          // Zaten açık olan sekmeye tekrar basılırsa o sekmenin başına döner.
          initialLocation: index == navigationShell.currentIndex,
        ),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.auto_awesome), label: 'Sana Uygun'),
          NavigationDestination(icon: Icon(Icons.calendar_month), label: 'Takvim'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}
