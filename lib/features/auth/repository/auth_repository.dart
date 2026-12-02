import '../../../models/user_profile.dart';

/// Kayıt / giriş / çıkış işlemlerinin sözleşmesi (protokoller.md ile aynı).
/// ViewModel sadece bunu bilir; arkada Firebase Auth olduğunu bilmez.
/// Gerçek sınıf (FirebaseAuthRepository) Elif tarafından yazılacak.
abstract class AuthRepository {
  Future<UserProfile> register(String name, String email, String password);
  Future<UserProfile> login(String email, String password);
  Future<void> logout();
}
