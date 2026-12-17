import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/course_slot.dart';
import '../../auth/repository/current_user_provider.dart';
import 'hive_firestore_schedule_repository.dart';
import 'schedule_repository.dart';

/// Uygulamanın her yerinde kullanılacak tek ScheduleRepository.
final scheduleRepositoryProvider = Provider<ScheduleRepository>(
  (ref) => HiveFirestoreScheduleRepository(),
);

/// Kayıtlı ders programı (ekran 5 açılışta, sonra ekran 6 ve 8 Takvim).
/// Program kaydedilince ref.invalidate(savedScheduleProvider) ile yenilenir.
/// Giriş yapan kullanıcı değişince kendiliğinden baştan okunur (Nisa).
final savedScheduleProvider = FutureProvider<List<CourseSlot>>((ref) async {
  final uid = await ref.watch(currentUidProvider.future);
  if (uid == null) return const []; // çıkış yapılmış
  return ref.watch(scheduleRepositoryProvider).getSchedule();
});
