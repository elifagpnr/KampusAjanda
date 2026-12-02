/// Uygulamayı kullanan kişi. Herkes öğrenci olarak kayıt olur;
/// kulüp koduyla yetkili olursa adminClubId dolar (ekran 3, 4, 9, 9.1).
/// Firestore'da: users/{uid}
class UserProfile {
  const UserProfile({
    required this.uid,
    required this.name,
    required this.email,
    required this.interests,
    this.reminderMinutes = 1440, // 1 gün (ankette %79)
    this.adminClubId,
  });

  final String uid;
  final String name;
  final String email;
  final List<String> interests;
  final int reminderMinutes;
  final String? adminClubId; // normal öğrencide boş

  /// Kulüp yetkilisi mi? Profil ekranında "Kulüp Paneli" bunu kullanır.
  bool get isClubAdmin => adminClubId != null;

  factory UserProfile.fromJson(String uid, Map<String, dynamic> json) {
    return UserProfile(
      uid: uid,
      name: json['name'] as String,
      email: json['email'] as String,
      interests: List<String>.from(json['interests'] as List? ?? []),
      reminderMinutes: json['reminderMinutes'] as int? ?? 1440,
      adminClubId: json['adminClubId'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'interests': interests,
      'reminderMinutes': reminderMinutes,
      'adminClubId': adminClubId,
    };
  }
}
