import 'package:cloud_firestore/cloud_firestore.dart';

/// SKS'nin kulübe verdiği 8 karakterlik kod (ekran 9.1).
/// Firestore'da: clubCodes/{code}. Kodun kendisi belge adıdır,
/// böylece tek okumayla "bu kod var mı?" kontrol edilir.
class ClubCode {
  const ClubCode({
    required this.code,
    required this.clubId,
    required this.isUsed,
    required this.expiresAt,
  });

  final String code;
  final String clubId;
  final bool isUsed; // bir kod sadece bir kez kullanılır
  final DateTime expiresAt; // 30 gün geçerli

  /// Kod kullanılabilir mi? (kullanılmamış ve süresi dolmamış)
  bool get isValid => !isUsed && DateTime.now().isBefore(expiresAt);

  factory ClubCode.fromJson(String code, Map<String, dynamic> json) {
    return ClubCode(
      code: code,
      clubId: json['clubId'] as String,
      isUsed: json['isUsed'] as bool,
      expiresAt: (json['expiresAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'clubId': clubId,
      'isUsed': isUsed,
      'expiresAt': Timestamp.fromDate(expiresAt),
    };
  }
}
