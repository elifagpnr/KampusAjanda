import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/repository/current_user_provider.dart';

import '../../../models/attendance.dart';
import '../../../models/event.dart';
import 'event_repository.dart';
import 'firestore_event_repository.dart';

/// Uygulamanın her yerinde kullanılacak tek EventRepository.
final eventRepositoryProvider = Provider<EventRepository>(
  (ref) => FirestoreEventRepository(),
);

/// Yaklaşan etkinliklerin canlı listesi (ekran 6). Firestore'da bir şey
/// değişince ekran kendiliğinden güncellenir.
/// Giriş yapan kullanıcı değişince (giriş / çıkış) kendiliğinden baştan okunur.
final upcomingEventsProvider = StreamProvider<List<Event>>((ref) {
  final auth = ref.watch(currentUidProvider);
  if (auth.isWaiting) return const Stream.empty(); // "yükleniyor"da bekle
  if (auth.valueOrNull == null) return Stream.value(const []); // çıkış yapılmış
  return ref.watch(eventRepositoryProvider).watchEvents();
});

/// Giriş yapan öğrencinin katılımları (07 butonu, 8 Takvim, 9 Profil).
final myAttendanceProvider = StreamProvider<List<Attendance>>((ref) {
  final auth = ref.watch(currentUidProvider);
  if (auth.isWaiting) return const Stream.empty();
  if (auth.valueOrNull == null) return Stream.value(const []);
  return ref.watch(eventRepositoryProvider).watchMyAttendance();
});
