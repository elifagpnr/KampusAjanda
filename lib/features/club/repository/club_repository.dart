import '../../../models/club.dart';
import '../../../models/event.dart';

/// Kulüp işlemlerinin sözleşmesi (protokoller.md + ekran 10 için iki izleme fonksiyonu).
/// Gerçek sınıf: FirestoreClubRepository (Nisa).
abstract class ClubRepository {
  Future<Club> activateWithCode(String code);
  Future<void> addAdmin(String clubId, String email);
  Future<void> removeAdmin(String clubId, String uid);

  /// Kulübün bilgisi, canlı (ekran 10'daki ad ve "Onaylı kulüp").
  Stream<Club?> watchClub(String clubId);

  /// Kulübün bütün etkinlikleri (geçmiş + yaklaşan), canlı (ekran 10 ve 12).
  Stream<List<Event>> watchClubEvents(String clubId);
}
