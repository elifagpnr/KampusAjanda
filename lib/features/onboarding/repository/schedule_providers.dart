import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/course_slot.dart';
import 'hive_firestore_schedule_repository.dart';
import 'schedule_repository.dart';

/// Uygulamanın her yerinde kullanılacak tek ScheduleRepository.
final scheduleRepositoryProvider = Provider<ScheduleRepository>(
  (ref) => HiveFirestoreScheduleRepository(),
);

/// Kayıtlı ders programı (ekran 5 açılışta, sonra ekran 6 ve 8 Takvim).
/// Program kaydedilince ref.invalidate(savedScheduleProvider) ile yenilenir.
final savedScheduleProvider = FutureProvider<List<CourseSlot>>(
  (ref) => ref.watch(scheduleRepositoryProvider).getSchedule(),
);
