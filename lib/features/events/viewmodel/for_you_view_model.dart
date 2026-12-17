import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/user_profile.dart';
import '../../../services/matching_service.dart';
import '../../auth/repository/current_user_provider.dart';
import '../../onboarding/repository/schedule_providers.dart';
import '../repository/event_providers.dart';

/// Ekran 6'nın ViewModel'i (Zeynep): etkinlikleri, öğrencinin ders programını ve
/// ilgi alanlarını birleştirir, eşleştirme algoritmasıyla sıralar, çipe göre süzer.

/// Ekran 6'daki çipler.
enum ForYouFilter { today, thisWeek, all }

final forYouFilterProvider = StateProvider<ForYouFilter>((ref) => ForYouFilter.today);

// GEÇİCİ: Elif'in profil okuması (ekran 9) gelince değiştirilebilir.
final userProfileProvider = StreamProvider<UserProfile?>((ref) {
  // Giriş / çıkış olunca kendiliğinden yeni kullanıcı için baştan okunur.
  final auth = ref.watch(currentUidProvider);
  if (auth.isWaiting) return const Stream.empty();
  final uid = auth.valueOrNull;
  if (uid == null) return Stream.value(null);
  return FirebaseFirestore.instance.collection('users').doc(uid).snapshots().map(
        (doc) => doc.exists ? UserProfile.fromJson(doc.id, doc.data()!) : null,
      );
});

// Ders programı artık Elif'in ScheduleRepository'sinden (Firestore + Hive):
// internet yokken telefondaki kopya okunur. Eski adı korunuyor ki onu kullanan
// ekranlar (6, 7) değişmesin.
final myCoursesProvider = savedScheduleProvider;

/// Ekranın gösterdiği hazır liste: puanlanmış, sıralanmış, çipe göre süzülmüş.
final forYouProvider = Provider<AsyncValue<List<MatchResult>>>((ref) {
  final events = ref.watch(upcomingEventsProvider);
  final profile = ref.watch(userProfileProvider);
  final courses = ref.watch(myCoursesProvider);
  final filter = ref.watch(forYouFilterProvider);

  // Herhangi biri hata verdiyse ekran hata durumunu gösterir (06.2).
  for (final a in [events, profile, courses]) {
    if (a.hasError) return AsyncError(a.error!, a.stackTrace ?? StackTrace.current);
  }
  // Hepsi gelmeden liste gösterilmez (06.3 yükleniyor).
  if (!events.hasValue || !profile.hasValue || !courses.hasValue) {
    return const AsyncLoading();
  }

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final filtered = events.value!.where((e) => switch (filter) {
        ForYouFilter.today => !e.startTime.isBefore(today) &&
            e.startTime.isBefore(today.add(const Duration(days: 1))),
        ForYouFilter.thisWeek => e.startTime.isBefore(today.add(const Duration(days: 7))),
        ForYouFilter.all => true,
      });

  final ranked = const MatchingService().rank(
    events: filtered.toList(),
    courses: courses.value!,
    interests: (profile.value?.interests ?? const []).toSet(),
  );
  return AsyncData(ranked);
});
