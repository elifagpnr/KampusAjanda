import 'package:flutter/material.dart';

import '../../../core/router/placeholder_page.dart';

/// Ekran 10.1: Yetkililer (Nisa)
/// Ayrı sayfa değil: Kulüp Paneli'nin üstünde alttan açılan pencere.
/// Açmak için: ClubAdminsSheet.show(context)
class ClubAdminsSheet extends StatelessWidget {
  const ClubAdminsSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => const ClubAdminsSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const PlaceholderSheet(screen: '10.1', title: 'Yetkililer');
  }
}
