import 'package:flutter_test/flutter_test.dart';
import 'package:kampus_ajanda/features/calendar/viewmodel/calendar_view_model.dart';
import 'package:kampus_ajanda/models/course_slot.dart';
import 'package:kampus_ajanda/models/event.dart';

/// Ekran 8 (Takvim) yardımcı fonksiyonlarının testleri.
Event _event(DateTime start, DateTime end) => Event(
      id: 'e1',
      title: 'Deneme',
      description: '',
      clubId: 'c',
      clubName: 'Kulüp',
      startTime: start,
      endTime: end,
      location: 'B-204',
      tags: const [],
      capacity: 10,
      attendeeCount: 0,
      isOutdoor: false,
    );

void main() {
  final monday = DateTime(2026, 12, 14); // 14 Aralık 2026 Pazartesi

  test('mondayOf haftanın pazartesisini verir', () {
    expect(mondayOf(DateTime(2026, 12, 17, 15, 30)), monday); // Perşembe → Pazartesi
    expect(mondayOf(DateTime(2026, 12, 20)), monday); // Pazar → aynı haftanın Pazartesisi
  });

  test('hücre: ders, etkinlik, ikisi birden, boş', () {
    const courses = [CourseSlot(day: 2, startHour: 9, endHour: 11)]; // Salı 09-11
    // Salı 10:30-12:00 etkinlik
    final events = [_event(DateTime(2026, 12, 15, 10, 30), DateTime(2026, 12, 15, 12))];
    CellKind at(int day, int hour) =>
        cellKind(day: day, hour: hour, weekStart: monday, courses: courses, events: events);

    expect(at(2, 9), CellKind.course);
    expect(at(2, 10), CellKind.both); // ders + etkinlik çakışıyor
    expect(at(2, 11), CellKind.event);
    expect(at(2, 12), CellKind.empty); // etkinlik 12:00'de bitti
    expect(at(1, 10), CellKind.empty); // Pazartesi boş
  });

  test('timeUntil yazıları', () {
    final now = DateTime(2026, 12, 15, 10);
    Event startsAt(DateTime t) => _event(t, t.add(const Duration(hours: 1)));
    expect(timeUntil(startsAt(DateTime(2026, 12, 15, 12, 20)), now), '2 sa 20 dk sonra');
    expect(timeUntil(startsAt(DateTime(2026, 12, 15, 10, 45)), now), '45 dk sonra');
    expect(timeUntil(startsAt(DateTime(2026, 12, 18, 10)), now), '3 gün sonra');
    expect(timeUntil(startsAt(DateTime(2026, 12, 15, 9, 30)), now), 'Şu an devam ediyor');
  });
}
