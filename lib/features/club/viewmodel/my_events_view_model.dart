import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/event.dart';
import '../../events/repository/event_providers.dart';
import '../../events/viewmodel/for_you_view_model.dart' show userProfileProvider;
import 'club_panel_view_model.dart' show clubEventsProvider;

/// Ekran 12'nin gösterdiği iki liste.
class MyEventsData {
  const MyEventsData({required this.upcoming, required this.past});

  final List<Event> upcoming; // bitmemiş ve iptal edilmemiş, en yakın üstte
  final List<Event> past; // bitmiş ya da iptal edilmiş, en yeni üstte
}

/// Bir etkinlik "geçmiş" listesine mi girer? (Ayrı fonksiyon: test edilebilsin.)
bool isPastOrCancelled(Event e, DateTime now) => e.isCancelled || !e.endTime.isAfter(now);

/// Ekran 12'nin ViewModel'i (Nisa). Panel'deki (10) ile aynı kaynak: clubEventsProvider.
/// data(null) → kullanıcı kulüp yetkilisi değil.
final myEventsProvider = Provider<AsyncValue<MyEventsData?>>((ref) {
  final profile = ref.watch(userProfileProvider);
  if (profile.hasError) return AsyncError(profile.error!, profile.stackTrace ?? StackTrace.current);
  if (!profile.hasValue) return const AsyncLoading();

  final clubId = profile.value?.adminClubId;
  if (clubId == null) return const AsyncData(null);

  return ref.watch(clubEventsProvider(clubId)).whenData((all) {
    final now = DateTime.now();
    final past = all.where((e) => isPastOrCancelled(e, now)).toList()
      ..sort((a, b) => b.startTime.compareTo(a.startTime)); // yeniden eskiye
    final upcoming = all.where((e) => !isPastOrCancelled(e, now)).toList(); // zaten tarih sıralı
    return MyEventsData(upcoming: upcoming, past: past);
  });
});

/// "İptal et" butonu. state = boşta / yükleniyor / hata.
class CancelEventViewModel extends AutoDisposeAsyncNotifier<void> {
  @override
  void build() {}

  Future<bool> cancel(String eventId) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(eventRepositoryProvider).cancelEvent(eventId),
    );
    return !state.hasError;
  }
}

final cancelEventViewModelProvider =
    AutoDisposeAsyncNotifierProvider<CancelEventViewModel, void>(CancelEventViewModel.new);
