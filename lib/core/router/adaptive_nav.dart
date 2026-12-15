import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_colors.dart';

/// Bu genişlikten (dp) itibaren "geniş ekran" düzeni kullanılır (ekran 13):
/// tablet ve yan çevrilmiş telefon. Menü sola geçer, Sana Uygun iki sütun olur.
const wideLayoutWidth = 700.0;

bool isWideLayout(BuildContext context) => MediaQuery.sizeOf(context).width >= wideLayoutWidth;

/// Menüdeki bir sekme.
class NavItem {
  const NavItem(this.icon, this.label);
  final IconData icon;
  final String label;
}

/// Öğrenci (AppShell) ve kulüp (ClubShell) menülerinin ortak iskeleti.
/// Dar ekranda alttan NavigationBar, geniş ekranda soldan NavigationRail (mockup 13).
class AdaptiveNavScaffold extends StatelessWidget {
  const AdaptiveNavScaffold({super.key, required this.navigationShell, required this.items});

  final StatefulNavigationShell navigationShell;
  final List<NavItem> items;

  void _go(int index) => navigationShell.goBranch(
        index,
        // Zaten açık olan sekmeye tekrar basılırsa o sekmenin başına döner.
        initialLocation: index == navigationShell.currentIndex,
      );

  @override
  Widget build(BuildContext context) {
    if (!isWideLayout(context)) {
      return Scaffold(
        body: navigationShell,
        bottomNavigationBar: NavigationBar(
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: _go,
          destinations: [
            for (final i in items) NavigationDestination(icon: Icon(i.icon), label: i.label),
          ],
        ),
      );
    }

    // Geniş ekran: solda lacivert menü, sağda sayfa.
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: navigationShell.currentIndex,
            onDestinationSelected: _go,
            backgroundColor: AppColors.navy,
            indicatorColor: AppColors.pink,
            labelType: NavigationRailLabelType.all,
            selectedIconTheme: const IconThemeData(color: AppColors.navy),
            unselectedIconTheme: const IconThemeData(color: Colors.white70),
            selectedLabelTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
            unselectedLabelTextStyle: const TextStyle(color: Colors.white70),
            leading: Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 24),
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.bgPink,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.event_note, color: AppColors.navy),
              ),
            ),
            destinations: [
              for (final i in items)
                NavigationRailDestination(icon: Icon(i.icon), label: Text(i.label)),
            ],
          ),
          Expanded(child: navigationShell),
        ],
      ),
    );
  }
}
