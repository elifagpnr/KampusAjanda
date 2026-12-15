import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../models/club.dart';
import '../../../models/event.dart';
import 'club_repository.dart';

/// ClubRepository'nin Firestore'lu hali (Nisa).
class FirestoreClubRepository implements ClubRepository {
  FirestoreClubRepository({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  @override
  Stream<Club?> watchClub(String clubId) {
    return _db.collection('clubs').doc(clubId).snapshots().map(
          (doc) => doc.exists ? Club.fromJson(doc.id, doc.data()!) : null,
        );
  }

  @override
  Stream<List<Event>> watchClubEvents(String clubId) {
    // Sadece clubId'ye göre süzüyoruz; sıralamayı telefonda yapıyoruz.
    // (where + orderBy birlikte Firestore'da ayrıca "index" oluşturmayı gerektirirdi.)
    return _db
        .collection('events')
        .where('clubId', isEqualTo: clubId)
        .snapshots()
        .map((snap) {
      final list = snap.docs.map((d) => Event.fromJson(d.id, d.data())).toList();
      list.sort((a, b) => a.startTime.compareTo(b.startTime));
      return list;
    });
  }

  // 9.1 ve 10.1 (16 Aralık).
  @override
  Future<Club> activateWithCode(String code) =>
      throw UnimplementedError('Ekran 9.1 henüz yazılmadı');

  @override
  Future<void> addAdmin(String clubId, String email) =>
      throw UnimplementedError('Ekran 10.1 henüz yazılmadı');

  @override
  Future<void> removeAdmin(String clubId, String uid) =>
      throw UnimplementedError('Ekran 10.1 henüz yazılmadı');
}
