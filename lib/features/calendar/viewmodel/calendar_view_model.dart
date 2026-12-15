import 'package:flutter/material.dart' show DateUtils;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/course_slot.dart';
import '../../../models/event.dart';
import '../../events/repository/event_providers.dart';
import '../../events/viewmodel/event_detail_view_model.dart' show eventDetailProvider;
import '../../onboarding/repository/schedule_providers.dart';

/// Ekran 8'in gösterdiği hazır bilgi.
class CalendarData {
  const CalendarData({
    required this.weekStart,
    required this.courses,
    required this.weekEvents,
    required this.upcoming,
    required this.cancelled,
  });

  final DateTime weekStart; // gösterilen haftanın pazartesisi, 00:00
  final List<CourseSlot> courses; // her hafta aynı
  final List<Event> weekEvents; // katıldığın, bu haftaki (iptal edilmemiş) etkinlikler
  /// Katıldığın, henüz bitmemiş etkinlikler; en yakından uzağa (hafta sonu dahil).
  final List<Event> upcoming;
  Event? get next => upcoming.isEmpty ? null : upcoming.first; // "Sıradaki"
  final List<Event> cancelled; // katıldığın ama kulübün iptal ettiği yaklaşan etkinlikler
}

/// Tablodaki bir hücrede ne var?
enum CellKind { empty, course, event, both }

/// Bir tarihin haftasının pazartesisi (saat 00:00).
DateTime mondayOf(DateTime d) =>
    DateUtils.dateOnly(d).subtract(Duration(days: d.weekday - 1));

/// [day] günü (1 = Pzt), [hour]:00–[hour+1]:00 aralığında ders / etkinlik var mı?
/// Ayrı fonksiyon: ekrandan bağımsız test edilebilsin.
CellKind cellKind({
  required int day,
  required int hour,
  required DateTime weekStart,
  required List<CourseSlot> courses,
  required List<Event> events,
}) {
  final hasCourse = courses.any((c) => c.day == day && c.startHour <= hour && hour < c.endHour);
  final cellStart = weekStart.add(Duration(days: day - 1, hours: hour));
  final cellEnd = cellStart.add(const Duration(hours: 1));
  // Etkinlik bu saatin herhangi bir kısmına değiyorsa hücre etkinlik sayılır.
  final hasEvent = events.any((e) => e.startTime.isBefore(cellEnd) && e.endTime.isAfter(cellStart));
  if (hasCourse && hasEvent) return CellKind.both;
  if (hasEvent) return CellKind.event;
  if (hasCourse) return CellKind.course;
  return CellKind.empty;
}

/// "2 sa 20 dk sonra", "45 dk sonra", "3 gün sonra", "Şu an devam ediyor".
String timeUntil(Event e, DateTime now) {
  if (!e.startTime.isAfter(now)) return 'Şu an devam ediyor';
  final diff = e.startTime.difference(now);
  if (diff.inDays >= 1) return '${diff.inDays} gün sonra';
  final h = diff.inHours;
  final m = diff.inMinutes % 60;
  if (h == 0) return '${m < 1 ? 1 : m} dk sonra';
  return m == 0 ? '$h sa sonra' : '$h sa $m dk sonra';
}

/// Hangi hafta gösteriliyor: 0 = bu hafta, 1 = gelecek hafta, -1 = geçen hafta.
final calendarWeekOffsetProvider = StateProvider.autoDispose<int>((ref) => 0);

/// Katıldığın etkinliklerin hepsi (iptal edilenler ve geçmiştekiler dahil).
/// Sana Uygun listesi iptalleri gizlediği için her etkinlik tek tek okunur.
final myAttendedEventsProvider = Provider.autoDispose<AsyncValue<List<Event>>>((ref) {
  final attendance = ref.watch(myAttendanceProvider);
  if (attendance.hasError) {
    return AsyncError(attendance.error!, attendance.stackTrace ?? StackTrace.current);
  }
  if (!attendance.hasValue) return const AsyncLoading();

  final events = <Event>[];
  for (final a in attendance.value!) {
    final e = ref.watch(eventDetailProvider(a.eventId));
    if (e.isLoading && !e.hasValue) return const AsyncLoading();
    final event = e.valueOrNull;
    if (event != null) events.add(event); // belge yoksa (eskiden silinmiş) atla
  }
  events.sort((a, b) => a.startTime.compareTo(b.startTime));
  return AsyncData(events);
});

/// Ekran 8'in ViewModel'i (Nisa). Elif'in ders programı + katıldığın etkinlikler.
final calendarProvider = Provider.autoDispose<AsyncValue<CalendarData>>((ref) {
  final courses = ref.watch(savedScheduleProvider);
  final events = ref.watch(myAttendedEventsProvider);
  for (final a in [courses, events]) {
    if (a.hasError) return AsyncError(a.error!, a.stackTrace ?? StackTrace.current);
  }
  if (!courses.hasValue || !events.hasValue) return const AsyncLoading();

  final now = DateTime.now();
  final offset = ref.watch(calendarWeekOffsetProvider);
  final weekStart = mondayOf(now).add(Duration(days: 7 * offset));
  final weekEnd = weekStart.add(const Duration(days: 7));

  final all = events.value!;
  final active = all.where((e) => !e.isCancelled).toList();
  final notEnded = active.where((e) => e.endTime.isAfter(now)).toList();

  return AsyncData(CalendarData(
    weekStart: weekStart,
    courses: courses.value!,
    weekEvents: active
        .where((e) => e.startTime.isBefore(weekEnd) && e.endTime.isAfter(weekStart))
        .toList(),
    upcoming: notEnded, // myAttendedEventsProvider zaten tarihe göre sıralı
    cancelled: all.where((e) => e.isCancelled && e.endTime.isAfter(now)).toList(),
  ));
});
