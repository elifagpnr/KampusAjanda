/// Kulüp (ekran 10, 10.1). Firestore'da: clubs/{id}
class Club {
  const Club({
    required this.id,
    required this.name,
    required this.isVerified,
    required this.presidentUid,
    required this.adminUids,
  });

  /// Bir kulübün en fazla kaç yetkilisi olabilir (ekran 10.1).
  static const maxAdmins = 3;

  final String id;
  final String name;
  final bool isVerified;
  final String presidentUid;
  final List<String> adminUids;

  bool get canAddAdmin => adminUids.length < maxAdmins;

  factory Club.fromJson(String id, Map<String, dynamic> json) {
    return Club(
      id: id,
      name: json['name'] as String,
      isVerified: json['isVerified'] as bool? ?? false,
      presidentUid: json['presidentUid'] as String,
      adminUids: List<String>.from(json['adminUids'] as List? ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'isVerified': isVerified,
      'presidentUid': presidentUid,
      'adminUids': adminUids,
    };
  }
}
