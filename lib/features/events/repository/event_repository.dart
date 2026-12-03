import '../../../models/attendance.dart';
import '../../../models/event.dart';

/// Etkinlik işlemlerinin sözleşmesi (protokoller.md ile aynı).
/// watchEvents, attend, leave, watchMyAttendance: Zeynep · createEvent ve cancelEvent: Nisa (kulüp ekranları).
abstract class EventRepository {
  Stream<List<Event>> watchEvents();
  Future<void> attend(String eventId, bool reminderOn);

  /// Katılmaktan vazgeç (ekran 07.2'deki "Geri al"): attending kaydını siler,
  /// attendeeCount'u 1 azaltır.
  Future<void> leave(String eventId);

  /// Giriş yapan öğrencinin katıldığı etkinlikler (07 butonu, 8 Takvim, 9 Profil sayısı).
  Stream<List<Attendance>> watchMyAttendance();

  Future<void> createEvent(Event event);
  Future<void> cancelEvent(String eventId);
}
