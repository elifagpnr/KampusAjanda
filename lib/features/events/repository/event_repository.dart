import '../../../models/attendance.dart';
import '../../../models/event.dart';

/// Etkinlik işlemlerinin sözleşmesi (protokoller.md ile aynı).
/// watchEvents, watchEvent, attend, leave, watchMyAttendance: Zeynep · createEvent ve cancelEvent: Nisa (kulüp ekranları).
abstract class EventRepository {
  Stream<List<Event>> watchEvents();

  /// Tek bir etkinlik, canlı (ekran 7: katılımcı sayısı anında güncellensin).
  Stream<Event?> watchEvent(String eventId);
  Future<void> attend(String eventId, bool reminderOn);

  /// Katılmaktan vazgeç (ekran 07.2'deki "Geri al"): attending kaydını siler,
  /// attendeeCount'u 1 azaltır.
  Future<void> leave(String eventId);

  /// Giriş yapan öğrencinin katıldığı etkinlikler (07 butonu, 8 Takvim, 9 Profil sayısı).
  Stream<List<Attendance>> watchMyAttendance();

  Future<void> createEvent(Event event);

  /// 12: etkinliği düzenler. Katılımcı sayısına ve kulübe dokunmaz.
  Future<void> updateEvent(Event event);

  /// 12: etkinliği iptal eder (silmez, isCancelled = true yapar).
  Future<void> cancelEvent(String eventId);
}
