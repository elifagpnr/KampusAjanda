import '../models/course_slot.dart';
import '../models/event.dart';

/// Etkinliğin öğrencinin ders saatlerine uyumu. Ekranda rozet olarak görünür:
/// fits → "Boşluğuna uyuyor", partly → "Kısmen çakışıyor", conflicts → "Dersle çakışıyor"
enum TimeFit { fits, partly, conflicts }

/// Bir etkinliğin eşleştirme sonucu: puan, zaman uyumu ve "Neden önerildi?" maddeleri.
class MatchResult {
  const MatchResult({
    required this.event,
    required this.score,
    required this.timeFit,
    required this.reasons,
  });

  final Event event;
  final int score; // 0-100
  final TimeFit timeFit;
  final List<String> reasons;
}

/// Eşleştirme algoritması (Nisa).
///
///   puan = 100 × (0.50·zaman + 0.35·ilgi + 0.15·popülerlik)
///
/// zaman      : derslerle hiç çakışmıyor 1, kısmen çakışıyor 0.5, tamamen çakışıyor 0
/// ilgi       : etkinliğin etiketlerinden kaçı öğrencinin ilgi alanı (oran, 0-1)
/// popülerlik : doluluk oranı = katılan / kapasite (0-1)
///
/// Saf Dart: Firebase'e ya da ekrana bağlı değil, bu yüzden birim testi kolay.
class MatchingService {
  const MatchingService();

  static const timeWeight = 0.50;
  static const interestWeight = 0.35;
  static const popularityWeight = 0.15;

  /// Bütün etkinlikleri puanlar ve en uygundan en az uyguna sıralar (ekran 6).
  List<MatchResult> rank({
    required List<Event> events,
    required List<CourseSlot> courses,
    required Set<String> interests,
  }) {
    final results = [
      for (final e in events) score(event: e, courses: courses, interests: interests),
    ];
    results.sort((a, b) => b.score.compareTo(a.score));
    return results;
  }

  /// Tek bir etkinliği puanlar (ekran 7'deki "Neden önerildi? %92").
  MatchResult score({
    required Event event,
    required List<CourseSlot> courses,
    required Set<String> interests,
  }) {
    // 1) Zaman
    final timeFit = timeFitOf(event, courses);
    final time = switch (timeFit) {
      TimeFit.fits => 1.0,
      TimeFit.partly => 0.5,
      TimeFit.conflicts => 0.0,
    };

    // 2) İlgi alanı
    final common = event.tags.where(interests.contains).toList();
    final interest = event.tags.isEmpty ? 0.0 : common.length / event.tags.length;

    // 3) Popülerlik
    final popularity = event.capacity <= 0
        ? 0.0
        : (event.attendeeCount / event.capacity).clamp(0.0, 1.0);

    final total = 100 *
        (timeWeight * time +
            interestWeight * interest +
            popularityWeight * popularity);

    return MatchResult(
      event: event,
      score: total.round(),
      timeFit: timeFit,
      reasons: [
        switch (timeFit) {
          TimeFit.fits => 'Ders saatlerinle çakışmıyor',
          TimeFit.partly => 'Bir dersinle kısmen çakışıyor',
          TimeFit.conflicts => 'Bir dersinle çakışıyor',
        },
        for (final tag in common) '"$tag" ilgi alanınla eşleşiyor',
        '${event.attendeeCount} kişi katılıyor',
      ],
    );
  }

  /// Etkinlik, aynı gündeki derslerle ne kadar çakışıyor?
  TimeFit timeFitOf(Event event, List<CourseSlot> courses) {
    final start = event.startTime;
    final end = event.endTime;
    final total = end.difference(start).inMinutes;
    if (total <= 0) return TimeFit.fits;

    var overlap = 0; // derse denk gelen dakika
    for (final c in courses) {
      if (c.day != start.weekday) continue; // ders programı haftalık: sadece aynı gün
      final cStart = DateTime(start.year, start.month, start.day, c.startHour);
      final cEnd = DateTime(start.year, start.month, start.day, c.endHour);
      final from = start.isAfter(cStart) ? start : cStart; // kesişimin başı
      final to = end.isBefore(cEnd) ? end : cEnd; // kesişimin sonu
      if (to.isAfter(from)) overlap += to.difference(from).inMinutes;
    }

    if (overlap == 0) return TimeFit.fits;
    if (overlap >= total) return TimeFit.conflicts;
    return TimeFit.partly;
  }
}
