import '../../../models/event.dart';

/// Etkinlik işlemlerinin sözleşmesi (protokoller.md ile aynı).
/// watchEvents, attend ve leave: Zeynep · createEvent ve cancelEvent: Nisa (kulüp ekranları).
abstract class EventRepository {
  Stream<List<Event>> watchEvents();
  Future<void> attend(String eventId, bool reminderOn);

  /// Katılmaktan vazgeç (ekran 07.2'deki "Geri al"): attending kaydını siler,
  /// attendeeCount'u 1 azaltır.
  Future<void> leave(String eventId);
  Future<void> createEvent(Event event);
  Future<void> cancelEvent(String eventId);
}
