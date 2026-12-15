import '../../../models/club.dart';
import '../../../models/event.dart';
import '../../../models/user_profile.dart';

/// Kullanıcıya gösterilecek Türkçe hata (kulüp işlemleri). Ekran sadece message'ı gösterir.
class ClubFailure implements Exception {
  const ClubFailure(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Kulüp işlemlerinin sözleşmesi (protokoller.md + ekran 9.1, 10, 10.1 için eklemeler).
/// Gerçek sınıf: FirestoreClubRepository (Nisa).
abstract class ClubRepository {
  /// 9.1: kodu kullanmadan kontrol eder; geçerliyse kodun ait olduğu kulübü döndürür.
  Future<Club> checkCode(String code);

  /// 9.1: kodu kullanır, giriş yapan kullanıcıyı kulübün yetkilisi yapar.
  Future<Club> activateWithCode(String code);

  /// 10.1: e-postası verilen kayıtlı kullanıcıyı yetkili yapar (en fazla 3).
  Future<void> addAdmin(String clubId, String email);

  /// 10.1: yetkiliyi çıkarır.
  Future<void> removeAdmin(String clubId, String uid);

  /// 10: kulübün bilgisi, canlı.
  Stream<Club?> watchClub(String clubId);

  /// 10, 12: kulübün bütün etkinlikleri (geçmiş + yaklaşan), canlı.
  Stream<List<Event>> watchClubEvents(String clubId);

  /// 10.1: yetkililerin ad ve e-postaları.
  Future<List<UserProfile>> getUsers(List<String> uids);

  /// 11: "Tahmini erişim". İlgi alanlarında bu etiketlerden en az biri olan öğrenci sayısı.
  Future<int> countInterestedStudents(List<String> tags);
}
