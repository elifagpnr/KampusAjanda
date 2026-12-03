import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'firebase_auth_repository.dart';

/// Uygulamanın her yerinde kullanılacak tek AuthRepository.
/// (sendPasswordReset de lazım olduğu için tipi FirebaseAuthRepository.)
final authRepositoryProvider = Provider<FirebaseAuthRepository>(
  (ref) => FirebaseAuthRepository(),
);
