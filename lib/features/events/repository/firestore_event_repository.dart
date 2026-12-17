import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../models/attendance.dart';
import '../../../models/event.dart';
import 'event_repository.dart';

/// EventRepository'nin Firestore ile çalışan gerçek hali (Zeynep).
/// ViewModel'ler bu sınıfı değil, EventRepository arayüzünü bilir.
class FirestoreEventRepository implements EventRepository {
  FirestoreEventRepository({FirebaseFirestore? db, FirebaseAuth? auth})
      : _db = db ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> get _events =>
      _db.collection('events');

  /// Giriş yapan kullanıcının katılım kayıtları: users/{uid}/attending
  CollectionReference<Map<String, dynamic>> get _myAttending {
    final user = _auth.currentUser;
    if (user == null) throw StateError('Giriş yapılmamış.');
    return _db.collection('users').doc(user.uid).collection('attending');
  }

  @override
  Stream<List<Event>> watchEvents() {
    return _events
        .where('startTime', isGreaterThan: Timestamp.now())
        .orderBy('startTime')
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => Event.fromJson(doc.id, doc.data()))
            .where((e) => !e.isCancelled) // iptal edilenler önerilmesin (Nisa, ekran 12)
            .toList());
  }

  @override
  Stream<Event?> watchEvent(String eventId) {
    return _events.doc(eventId).snapshots().map(
          (doc) => doc.exists ? Event.fromJson(doc.id, doc.data()!) : null,
        );
  }

  @override
  Future<void> attend(String eventId, bool reminderOn) {
    final attendRef = _myAttending.doc(eventId);
    final eventRef = _events.doc(eventId);
    return _db.runTransaction((tx) async {
      final already = await tx.get(attendRef);
      if (already.exists) return; // iki kez basılırsa sayı iki kez artmasın
      final attendance = Attendance(
        eventId: eventId,
        joinedAt: DateTime.now(),
        reminderOn: reminderOn,
      );
      tx.set(attendRef, attendance.toJson());
      tx.update(eventRef, {'attendeeCount': FieldValue.increment(1)});
    });
  }

  @override
  Future<void> leave(String eventId) {
    final attendRef = _myAttending.doc(eventId);
    final eventRef = _events.doc(eventId);
    return _db.runTransaction((tx) async {
      final existing = await tx.get(attendRef);
      if (!existing.exists) return; // zaten katılmıyorsa sayı azalmasın
      tx.delete(attendRef);
      tx.update(eventRef, {'attendeeCount': FieldValue.increment(-1)});
    });
  }

  @override
  Stream<List<Attendance>> watchMyAttendance() {
    return _myAttending.snapshots().map((snap) => snap.docs
        .map((doc) => Attendance.fromJson(doc.id, doc.data()))
        .toList());
  }

  // Kulüp tarafı (Nisa, ekran 11-12).
  @override
  Future<void> createEvent(Event event) => _events.add({
        ...event.toJson(),
        // Oluşturulma zamanını telefon değil Firestore sunucusu yazar:
        // telefonun saati yanlış olsa da "son eklenenler" doğru sıralanır.
        'createdAt': FieldValue.serverTimestamp(),
      });

  @override
  Future<void> updateEvent(Event event) {
    final data = event.toJson()
      // Bunlar düzenlemeyle değişmemeli: sayı öğrencilerin katılımıyla artıp azalıyor,
      // arada biri katılırsa eski sayıyı yazıp onu silmeyelim.
      ..remove('attendeeCount')
      ..remove('clubId')
      ..remove('clubName')
      ..remove('isCancelled');
    return _events.doc(event.id).update(data);
  }

  @override
  Future<void> cancelEvent(String eventId) =>
      _events.doc(eventId).update({'isCancelled': true});
}
