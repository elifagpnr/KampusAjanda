import 'package:flutter/material.dart';

import '../../../core/router/placeholder_page.dart';

/// Ekran 09.1: Kulüp hesabını etkinleştir (Nisa)
/// Ayrı sayfa değil: Profil'in üstünde alttan açılan pencere.
/// Açmak için: ClubActivateSheet.show(context)
class ClubActivateSheet extends StatelessWidget {
  const ClubActivateSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true, // klavye açılınca pencere yukarı kayabilsin
      builder: (_) => const ClubActivateSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const PlaceholderSheet(screen: '09.1', title: 'Kulüp hesabını etkinleştir');
  }
}
