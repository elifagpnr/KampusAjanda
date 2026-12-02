import '../../../models/event.dart';

/// Etkinlik işlemlerinin sözleşmesi (protokoller.md ile aynı).
/// watchEvents ve attend: Zeynep · createEvent ve cancelEvent: Nisa (kulüp ekranları).
abstract class EventRepository {
  Stream<List<Event>> watchEvents();
  Future<void> attend(String eventId, bool reminderOn);
  Future<void> createEvent(Event event);
  Future<void> cancelEvent(String eventId);
}
