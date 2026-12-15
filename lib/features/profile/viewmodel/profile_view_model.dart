import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/course_slot.dart';
import '../../auth/repository/auth_providers.dart';
import '../../events/repository/event_providers.dart';
import '../../events/viewmodel/for_you_view_model.dart';
import '../../onboarding/repository/schedule_providers.dart';
import '../../onboarding/viewmodel/schedule_view_model.dart';
import '../repository/reminder_repository.dart';

/// Profil'deki "Hatırlatma süresi" seçenekleri: dakika → ekranda görünen yazı.
/// Varsayılan 1 gün (ankette öğrencilerin %79'u bunu seçti).
const reminderOptions = <int, String>{
  60: '1 saat önce',
  180: '3 saat önce',
  1440: '1 gün önce',
  4320: '3 gün önce',
  10080: '1 hafta önce',
};

/// Dakikayı kısa yazıya çevirir: 60 → "1 saat", 1440 → "1 gün", 10080 → "1 hafta".
String reminderLabel(int minutes) {
  if (minutes >= 10080 && minutes % 10080 == 0) return '${minutes ~/ 10080} hafta';
  if (minutes >= 1440) return '${minutes ~/ 1440} gün';
  return '${minutes ~/ 60} saat';
}

/// Haftalık boş saat: ızgaradaki toplam saat (5 gün × 8 saat = 40)
/// eksi ders saatleri. Profil'deki "Bu hafta boş zaman" kutusu.
int weeklyFreeHours(List<CourseSlot> courses) {
  final total = scheduleDays.length * scheduleHours.length;
  final busy = courses.fold<int>(0, (sum, c) => sum + (c.endHour - c.startHour));
  return (total - busy).clamp(0, total);
}

/// Ekran 9'un ViewModel'i: hatırlatma süresini değiştirme ve çıkış.
/// Çıkıştan sonra yönlendirmeyi router yapar (giriş yoksa → Karşılama).
class ProfileViewModel extends AutoDisposeAsyncNotifier<void> {
  @override
  void build() {}

  /// Hatırlatma süresini kaydeder. Profil ekranı Firestore'u canlı dinlediği
  /// için yeni süre ekranda hemen görünür. Bundan sonra katılınan etkinliklerin
  /// bildirimi bu süreye göre kurulur.
  Future<bool> setReminder(int minutes) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(reminderRepositoryProvider).saveReminderMinutes(minutes),
    );
    return !state.hasError;
  }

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
