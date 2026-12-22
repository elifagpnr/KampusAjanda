import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/club.dart';
import '../../../models/event.dart';
import '../../auth/repository/current_user_provider.dart';
import '../../events/viewmodel/for_you_view_model.dart' show userProfileProvider;
import '../repository/club_providers.dart';

/// Ekran 10'un gösterdiği hazır bilgi.
class ClubPanelData {
  const ClubPanelData({
    required this.club,
    required this.upcoming,
    required this.activeCount,
    required this.totalAttendance,
  });

  final Club club;
  final List<Event> upcoming; // tarihe göre sıralı, sadece gelecektekiler
  final int activeCount; // yaklaşan etkinlik sayısı
  final int totalAttendance; // bütün etkinliklerdeki katılımcıların toplamı
}

/// Bir kulübün bilgisi ve etkinlikleri. ".family": kulüp kimliğine göre ayrı ayrı.
/// İkisi de giriş / çıkış olunca baştan okunur (çıkışta "izin yok" hatasında takılmasın).
final clubProvider = StreamProvider.family<Club?, String>((ref, clubId) {
  final auth = ref.watch(currentUidProvider);
  if (auth.isWaiting) return const Stream.empty();
  if (auth.valueOrNull == null) return Stream.value(null);
  return ref.watch(clubRepositoryProvider).watchClub(clubId);
});

final clubEventsProvider = StreamProvider.family<List<Event>, String>((ref, clubId) {
  final auth = ref.watch(currentUidProvider);
  if (auth.isWaiting) return const Stream.empty();
  if (auth.valueOrNull == null) return Stream.value(const []);
  return ref.watch(clubRepositoryProvider).watchClubEvents(clubId);
});

/// Ekran 10'un ViewModel'i (Nisa).
/// data(null) → kullanıcı kulüp yetkilisi değil (adminClubId boş).
final clubPanelProvider = Provider<AsyncValue<ClubPanelData?>>((ref) {
  final profile = ref.watch(userProfileProvider);
  if (profile.hasError) return AsyncError(profile.error!, profile.stackTrace ?? StackTrace.current);
  if (!profile.hasValue) return const AsyncLoading();

  final clubId = profile.value?.adminClubId;
  if (clubId == null) return const AsyncData(null);

  final club = ref.watch(clubProvider(clubId));
  final events = ref.watch(clubEventsProvider(clubId));
  for (final a in [club, events]) {
    if (a.hasError) return AsyncError(a.error!, a.stackTrace ?? StackTrace.current);
  }
  if (!club.hasValue || !events.hasValue) return const AsyncLoading();
  if (club.value == null) return const AsyncData(null); // kulüp belgesi silinmişse
  // Profilde kulüp yazıyor ama kulübün yetkili listesinde yoksa (ör. demo verisi
  // sıfırlandıysa ya da başka bir yetkili çıkardıysa) panel açılmasın.
  if (!club.value!.adminUids.contains(ref.watch(currentUidProvider).valueOrNull)) {
    return const AsyncData(null);
  }

  final now = DateTime.now();
  final all = events.value!;
  final upcoming = all.where((e) => e.endTime.isAfter(now) && !e.isCancelled).toList();

  return AsyncData(ClubPanelData(
    club: club.value!,
    upcoming: upcoming,
    activeCount: upcoming.length,
    totalAttendance: all.fold(0, (sum, e) => sum + e.attendeeCount),
  ));
});
