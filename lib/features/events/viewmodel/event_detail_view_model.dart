import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/event.dart';
import '../../../services/matching_service.dart';
import '../../../services/notification_service.dart';
import '../../auth/repository/current_user_provider.dart';
import '../repository/event_providers.dart';
import 'for_you_view_model.dart' show userProfileProvider, myCoursesProvider;

/// Ekran 7 / 7.1 / 07.2'nin ViewModel'i (Zeynep).
/// ".family": her etkinlik kimliği için ayrı çalışır (/event/:id).

/// Etkinliğin kendisi, canlı.
final eventDetailProvider = StreamProvider.family<Event?, String>((ref, eventId) {
  // Giriş / çıkış olunca baştan okunur (çıkışta "izin yok" hatasında takılmasın).
  final auth = ref.watch(currentUidProvider);
  if (auth.isWaiting) return const Stream.empty();
  if (auth.valueOrNull == null) return Stream.value(null);
  return ref.watch(eventRepositoryProvider).watchEvent(eventId);
});

/// Öğrenci bu etkinliğe katılıyor mu? (07 "Katılıyorum" ↔ 07.2 "Katılıyorsun")
final isAttendingProvider = Provider.family<bool, String>((ref, eventId) {
  final list = ref.watch(myAttendanceProvider).valueOrNull ?? const [];
  return list.any((a) => a.eventId == eventId);
});

/// "Neden önerildi? %92" kutusu: Nisa'nın algoritmasıyla tek etkinlik puanı.
/// Veri eksikse null (kutu gösterilmez).
final eventMatchProvider = Provider.family<MatchResult?, String>((ref, eventId) {
  final event = ref.watch(eventDetailProvider(eventId)).valueOrNull;
  final profile = ref.watch(userProfileProvider).valueOrNull;
  final courses = ref.watch(myCoursesProvider).valueOrNull;
  if (event == null || profile == null || courses == null) return null;
  return const MatchingService().score(
    event: event,
    courses: courses,
    interests: profile.interests.toSet(),
  );
});

/// Katıl / vazgeç işlemi. state: boşta / yükleniyor / hata.
class AttendViewModel extends AutoDisposeFamilyAsyncNotifier<void, String> {
  @override
  void build(String eventId) {}

  Future<bool> attend({required bool reminderOn}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(eventRepositoryProvider).attend(arg, reminderOn),
    );
    // Katılım kaydedildiyse ve hatırlatma açıksa bildirimi planla (Elif).
    if (!state.hasError && reminderOn) {
      final event = ref.read(eventDetailProvider(arg)).valueOrNull;
      final minutes = ref.read(userProfileProvider).valueOrNull?.reminderMinutes ?? 1440;
      if (event != null) {
        await ref.read(notificationServiceProvider).scheduleReminder(event, reminderMinutes: minutes);
      }
    }
    return !state.hasError;
  }

  Future<bool> leave() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(eventRepositoryProvider).leave(arg),
    );
    // Vazgeçildiyse planlanmış bildirimi iptal et (Elif).
    if (!state.hasError) await ref.read(notificationServiceProvider).cancelReminder(arg);
    return !state.hasError;
  }
}

final attendViewModelProvider =
    AsyncNotifierProvider.autoDispose.family<AttendViewModel, void, String>(
  AttendViewModel.new,
);
