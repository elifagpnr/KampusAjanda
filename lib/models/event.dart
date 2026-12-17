import 'package:cloud_firestore/cloud_firestore.dart';

/// Bir kulübün yayınladığı kampüs etkinliği (ekran 6, 7, 7.1, 11, 12).
/// Firestore'da: events/{id}
class Event {
  const Event({
    required this.id,
    required this.title,
    required this.description,
    required this.clubId,
    required this.clubName,
    this.posterUrl,
    required this.startTime,
    required this.endTime,
    required this.location,
    required this.tags,
    required this.capacity,
    required this.attendeeCount,
    required this.isOutdoor,
    this.isCancelled = false,
    this.createdAt,
  });

  final String id;
  final String title;
  final String description;
  final String clubId;
  final String clubName;
  final String? posterUrl; // isteğe bağlı
  final DateTime startTime;
  final DateTime endTime;
  final String location;
  final List<String> tags;
  final int capacity;
  final int attendeeCount;
  final bool isOutdoor;

  /// Kulüp iptal ettiyse true (ekran 12). Belge silinmez: katılmış öğrenciler
  /// takviminde "İptal edildi" olarak görebilsin diye.
  final bool isCancelled;

  /// Etkinliğin oluşturulduğu an. Telefonun saati değil, Firestore sunucusunun saati
  /// (FieldValue.serverTimestamp). "Son eklenenler" sıralaması için. Eski belgelerde yok (null).
  final DateTime? createdAt;

  /// Firestore'dan gelen veriyi Event nesnesine çevirir.
  /// id belge adıdır, verinin içinde değil; o yüzden ayrı verilir.
  factory Event.fromJson(String id, Map<String, dynamic> json) {
    return Event(
      id: id,
      title: json['title'] as String,
      description: json['description'] as String,
      clubId: json['clubId'] as String,
      clubName: json['clubName'] as String,
      posterUrl: json['posterUrl'] as String?,
      startTime: (json['startTime'] as Timestamp).toDate(),
      endTime: (json['endTime'] as Timestamp).toDate(),
      location: json['location'] as String,
      tags: List<String>.from(json['tags'] as List),
      capacity: json['capacity'] as int,
      attendeeCount: json['attendeeCount'] as int,
      isOutdoor: json['isOutdoor'] as bool,
      isCancelled: json['isCancelled'] as bool? ?? false, // eski belgelerde alan yok
      // Sunucu saati yazılırken telefonda bir an null görünebilir.
      createdAt: (json['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  /// Event nesnesini Firestore'a yazılacak hale getirir (id ve createdAt hariç;
  /// createdAt'i oluşturulurken sunucu yazar, sonra hiç değişmez).
  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'clubId': clubId,
      'clubName': clubName,
      'posterUrl': posterUrl,
      'startTime': Timestamp.fromDate(startTime),
      'endTime': Timestamp.fromDate(endTime),
      'location': location,
      'tags': tags,
      'capacity': capacity,
      'attendeeCount': attendeeCount,
      'isOutdoor': isOutdoor,
      'isCancelled': isCancelled,
    };
  }
}
