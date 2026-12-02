import 'package:flutter/material.dart';

import '../../../core/router/placeholder_page.dart';

/// Ekran 07 / 07.1: Etkinlik Detayı (Zeynep)
/// Açık hava etkinliğinde (isOutdoor) hava durumu kutusu da gösterilecek (07.1).
/// Geçici sayfa. Gerçek tasarım yazılınca PlaceholderPage kaldırılacak.
class EventDetailView extends StatelessWidget {
  const EventDetailView({super.key, required this.eventId});

  /// Adresten gelen etkinlik kimliği: /event/abc123 → 'abc123'
  final String eventId;

  @override
  Widget build(BuildContext context) {
    return PlaceholderPage(screen: '07', title: 'Etkinlik Detayı ($eventId)');
  }
}
