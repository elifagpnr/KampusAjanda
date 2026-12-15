import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'club_repository.dart';
import 'firestore_club_repository.dart';

/// Uygulamanın her yerinde kullanılacak tek ClubRepository.
final clubRepositoryProvider = Provider<ClubRepository>(
  (ref) => FirestoreClubRepository(),
);
