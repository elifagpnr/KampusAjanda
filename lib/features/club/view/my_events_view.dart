import 'package:flutter/material.dart';

import '../../../core/router/placeholder_page.dart';

/// Ekran 12: Etkinliklerim (Nisa)
/// Geçici sayfa. Gerçek tasarım yazılınca PlaceholderPage kaldırılacak.
class MyEventsView extends StatelessWidget {
  const MyEventsView({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderPage(screen: '12', title: 'Etkinliklerim');
  }
}
