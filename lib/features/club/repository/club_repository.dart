import '../../../models/club.dart';

/// Kulüp yetkilisi olma ve yetkili yönetimi sözleşmesi (protokoller.md ile aynı).
/// Gerçek sınıf Firestore ile Nisa tarafından yazılacak (ekran 9.1, 10.1).
abstract class ClubRepository {
  Future<Club> activateWithCode(String code);
  Future<void> addAdmin(String clubId, String email);
  Future<void> removeAdmin(String clubId, String uid);
}
