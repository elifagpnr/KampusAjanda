import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/course_slot.dart';
import '../../auth/repository/auth_providers.dart';
import '../../events/repository/event_providers.dart';
import '../../events/viewmodel/for_you_view_model.dart';
import '../../onboarding/repository/schedule_providers.dart';
import '../../onboarding/viewmodel/schedule_view_model.dart';

/// Haftalık boş saat: ızgaradaki toplam saat (5 gün × 8 saat = 40)
/// eksi ders saatleri. Profil'deki "Bu hafta boş zaman" kutusu.
int weeklyFreeHours(List<CourseSlot> courses) {
  final total = scheduleDays.length * scheduleHours.length;
  final busy = courses.fold<int>(0, (sum, c) => sum + (c.endHour - c.startHour));
  return (total - busy).clamp(0, total);
}

/// Ekran 9'un ViewModel'i: şimdilik sadece çıkış.
/// Çıkıştan sonra yönlendirmeyi router yapar (giriş yoksa → Karşılama).
class ProfileViewModel extends AutoDisposeAsyncNotifier<void> {
  @override
  void build() {}

  Future<void> logout() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => ref.read(authRepositoryProvider).logout());
    // Önceki kullanıcının verisi hafızada kalmasın: başka hesapla girilince
    // bu provider'lar yeni kullanıcı için baştan okunur.
    ref.invalidate(userProfileProvider);
    ref.invalidate(myAttendanceProvider);
    ref.invalidate(savedScheduleProvider);
  }
}

final profileViewModelProvider =
    AsyncNotifierProvider.autoDispose<ProfileViewModel, void>(ProfileViewModel.new);
