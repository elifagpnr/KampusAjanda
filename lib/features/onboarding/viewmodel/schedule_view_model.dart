import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/course_slot.dart';
import '../repository/schedule_providers.dart';

/// Izgaradaki günler ve saatler (mockup: Pzt-Cuma, 09:00-16:00).
const scheduleDays = ['Pzt', 'Salı', 'Çarş', 'Perş', 'Cuma']; // gün 1..5
const scheduleHours = [9, 10, 11, 12, 13, 14, 15, 16]; // her hücre 1 saat

/// Izgaradaki bir hücre: (gün, saat), ör. (1, 9) = Pazartesi 09:00-10:00.
typedef Cell = (int day, int hour);

/// Seçili hücreleri derslere çevirir. Arka arkaya saatler tek derste
/// birleşir: Pzt 9 + Pzt 10 + Pzt 11 → CourseSlot(day 1, 9-12).
List<CourseSlot> cellsToSlots(Set<Cell> cells) {
  final slots = <CourseSlot>[];
  for (var day = 1; day <= scheduleDays.length; day++) {
    int? start;
    for (final hour in [...scheduleHours, -1]) { // -1: son bloğu kapatmak için
      final selected = cells.contains((day, hour));
      if (selected && start == null) start = hour;
      if (!selected && start != null) {
        slots.add(CourseSlot(day: day, startHour: start, endHour: hour == -1 ? scheduleHours.last + 1 : hour));
        start = null;
      }
    }
  }
  return slots;
}

/// Kayıtlı dersleri ızgara hücrelerine çevirir (ekran açılınca eski seçimi göstermek için).
Set<Cell> slotsToCells(List<CourseSlot> slots) => {
      for (final s in slots)
        for (var h = s.startHour; h < s.endHour; h++) (s.day, h),
    };

/// Ekran 5'in ViewModel'i. Ekran 2-4'tekiyle aynı yapı: boşta / yükleniyor / hata.
class ScheduleViewModel extends AutoDisposeAsyncNotifier<void> {
  @override
  void build() {}

  /// Başarılıysa true; ekran o zaman Sana Uygun'a (6) geçer.
  Future<bool> save(Set<Cell> cells) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(scheduleRepositoryProvider).saveSchedule(cellsToSlots(cells)),
    );
    if (!state.hasError) ref.invalidate(savedScheduleProvider); // diğer ekranlar yeni programı görsün
    return !state.hasError;
  }
}

final scheduleViewModelProvider =
    AsyncNotifierProvider.autoDispose<ScheduleViewModel, void>(ScheduleViewModel.new);
