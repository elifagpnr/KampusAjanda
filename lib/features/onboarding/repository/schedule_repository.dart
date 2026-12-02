import '../../../models/course_slot.dart';

/// Ders programını okuma/kaydetme sözleşmesi (protokoller.md ile aynı).
/// Gerçek sınıf Hive + Firestore ile Elif tarafından yazılacak.
abstract class ScheduleRepository {
  Future<List<CourseSlot>> getSchedule();
  Future<void> saveSchedule(List<CourseSlot> slots);
}
