import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/course_slot.dart';
import '../../../models/user_profile.dart';
import '../../../services/matching_service.dart';
import '../repository/event_providers.dart';

/// Ekran 6'nın ViewModel'i (Zeynep): etkinlikleri, öğrencinin ders programını ve
/// ilgi alanlarını birleştirir, eşleştirme algoritmasıyla sıralar, çipe göre süzer.

/// Ekran 6'daki çipler.
enum ForYouFilter { today, thisWeek, all }

final forYouFilterProvider = StateProvider<ForYouFilter>((ref) => ForYouFilter.today);

String? get _uid => FirebaseAuth.instance.currentUser?.uid;

// GEÇİCİ: Elif'in AuthRepository / ScheduleRepository'si gelince
// bu iki provider onlarınkiyle değiştirilecek.
final userProfileProvider = StreamProvider<UserProfile?>((ref) {
  final uid = _uid;
  if (uid == null) return Stream.value(null);
  return FirebaseFirestore.instance.collection('users').doc(uid).snapshots().map(
        (doc) => doc.exists ? UserProfile.fromJson(doc.id, doc.data()!) : null,
      );
});

final myCoursesProvider = StreamProvider<List<CourseSlot>>((ref) {
  final uid = _uid;
  if (uid == null) return Stream.value(const []);
  return FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .collection('courses')
      .snapshots()
      .map((snap) => snap.docs.map((d) => CourseSlot.fromJson(d.data())).toList());
});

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
