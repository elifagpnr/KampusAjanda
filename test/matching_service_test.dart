import 'package:flutter_test/flutter_test.dart';
import 'package:kampus_ajanda/models/course_slot.dart';
import 'package:kampus_ajanda/models/event.dart';
import 'package:kampus_ajanda/services/matching_service.dart';

/// Test etkinliği. 14 Aralık 2026 Pazartesi (weekday = 1).
Event ev({
  String id = 'e',
  int day = 14,
  required int startH,
  int startM = 0,
  required int endH,
  int endM = 0,
  List<String> tags = const ['Teknoloji'],
  int capacity = 40,
  int count = 34,
}) =>
    Event(
      id: id,
      title: id,
      description: '',
      clubId: 'c',
      clubName: 'Kulüp',
      startTime: DateTime(2026, 12, day, startH, startM),
      endTime: DateTime(2026, 12, day, endH, endM),
      location: 'KMF',
      tags: tags,
      capacity: capacity,
      attendeeCount: count,
      isOutdoor: false,
    );

void main() {
  const service = MatchingService();

  // Pazartesi 10-12 ve 14-16 arası dersi olan öğrenci
  const courses = [
    CourseSlot(day: 1, startHour: 10, endHour: 12),
    CourseSlot(day: 1, startHour: 14, endHour: 16),
  ];
  const interests = {'Teknoloji', 'Kariyer'};

  test('Flutter Workshop: boşluğa sığıyor, ilgi eşleşiyor, 34/40 dolu → 98', () {
    final r = service.score(
      event: ev(startH: 12, startM: 15, endH: 13, endM: 30),
      courses: courses,
      interests: interests,
    );
    // 100 × (0.50·1 + 0.35·1 + 0.15·0.85) = 97.75 → 98
    expect(r.score, 98);
    expect(r.timeFit, TimeFit.fits);
    expect(r.reasons, contains('"Teknoloji" ilgi alanınla eşleşiyor'));
  });

  test('Dersin içine tamamen denk gelen etkinlik → conflicts', () {
    final r = service.score(
      event: ev(startH: 10, startM: 30, endH: 11, endM: 30),
      courses: courses,
      interests: interests,
    );
    expect(r.timeFit, TimeFit.conflicts);
    // 100 × (0 + 0.35·1 + 0.15·0.85) = 47.75 → 48
    expect(r.score, 48);
  });

  test('Dersle kısmen çakışan etkinlik (11-13) → partly', () {
    final r = service.score(
      event: ev(startH: 11, endH: 13),
      courses: courses,
      interests: interests,
    );
    expect(r.timeFit, TimeFit.partly);
  });

  test('Akşam ve hafta sonu etkinlikleri dersle çakışmaz', () {
    final evening = ev(startH: 19, endH: 21);
    final saturday = ev(day: 19, startH: 10, endH: 12); // 19 Aralık Cumartesi
    expect(service.timeFitOf(evening, courses), TimeFit.fits);
    expect(service.timeFitOf(saturday, courses), TimeFit.fits);
  });

  test('İlgi alanı hiç eşleşmezse ilgi puanı 0', () {
    final r = service.score(
      event: ev(startH: 12, startM: 15, endH: 13, endM: 30, tags: ['Spor']),
      courses: courses,
      interests: interests,
    );
    // 100 × (0.50·1 + 0 + 0.15·0.85) = 62.75 → 63
    expect(r.score, 63);
  });

  test('rank: en yüksek puan en üstte', () {
    final list = service.rank(
      events: [
        ev(id: 'cakisan', startH: 10, startM: 30, endH: 11, endM: 30),
        ev(id: 'uygun', startH: 12, startM: 15, endH: 13, endM: 30),
        ev(id: 'spor', startH: 12, startM: 15, endH: 13, endM: 30, tags: ['Spor']),
      ],
      courses: courses,
      interests: interests,
    );
    expect(list.map((r) => r.event.id), ['uygun', 'spor', 'cakisan']);
  });
}
