import 'package:cloud_firestore/cloud_firestore.dart';

/// Öğrenci "Katılıyorum" dediğinde kaydedilir (ekran 7, 8).
/// Firestore'da: users/{uid}/attending/{eventId}
class Attendance {
  const Attendance({
    required this.eventId,
    required this.joinedAt,
    required this.reminderOn,
  });

  final String eventId;
  final DateTime joinedAt;
  final bool reminderOn; // "1 gün önce hatırlat" anahtarı

  factory Attendance.fromJson(String eventId, Map<String, dynamic> json) {
    return Attendance(
      eventId: eventId,
      joinedAt: (json['joinedAt'] as Timestamp).toDate(),
      reminderOn: json['reminderOn'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'joinedAt': Timestamp.fromDate(joinedAt),
      'reminderOn': reminderOn,
    };
  }
}
