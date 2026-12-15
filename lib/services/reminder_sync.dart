import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/calendar/viewmodel/calendar_view_model.dart' show myAttendedEventsProvider;
import '../features/events/repository/event_providers.dart' show myAttendanceProvider;
import '../features/events/viewmodel/for_you_view_model.dart' show userProfileProvider;
import 'notification_service.dart';

/// Hatırlatmaları güncel tutar (Elif).
///
/// Katıldığın etkinlikleri ve profildeki hatırlatma süresini canlı izler:
/// - Kulüp etkinliği **iptal ederse** → telefondaki hatırlatma silinir.
/// - Kulüp **saati/yeri değiştirirse** → hatırlatma yeni saate göre kurulur.
/// - Profil'de **hatırlatma süresi** değişirse → bütün hatırlatmalar yeni süreye göre kurulur.
/// - Etkinlik bittiyse ya da "hatırlat" kapalıysa → hatırlatma silinir.
///
/// main.dart'ta bir kez izlenir: ref.watch(reminderSyncProvider);
final reminderSyncProvider = Provider.autoDispose<void>((ref) {
  if (kIsWeb) return; // Chrome'da planlı bildirim yok

  final attendance = ref.watch(myAttendanceProvider).valueOrNull;
  final events = ref.watch(myAttendedEventsProvider).valueOrNull;
  final minutes = ref.watch(userProfileProvider).valueOrNull?.reminderMinutes;
  if (attendance == null || events == null || minutes == null) return; // veri henüz gelmedi

  final service = ref.read(notificationServiceProvider);
  final reminderOn = {for (final a in attendance) a.eventId: a.reminderOn};
  final now = DateTime.now();

  for (final e in events) {
    final wanted = (reminderOn[e.id] ?? false) && !e.isCancelled && e.endTime.isAfter(now);
    if (wanted) {
      service.syncReminder(e, minutes);
    } else {
      service.cancelReminder(e.id);
    }
  }
});
