import 'package:flutter_riverpod/flutter_riverpod.dart';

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
final upcomingEventsProvider = StreamProvider<List<Event>>(
  (ref) => ref.watch(eventRepositoryProvider).watchEvents(),
);

/// Giriş yapan öğrencinin katılımları (07 butonu, 8 Takvim, 9 Profil).
final myAttendanceProvider = StreamProvider<List<Attendance>>(
  (ref) => ref.watch(eventRepositoryProvider).watchMyAttendance(),
);
