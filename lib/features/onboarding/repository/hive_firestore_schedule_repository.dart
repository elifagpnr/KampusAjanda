import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../models/course_slot.dart';
import 'schedule_local_store.dart';
import 'schedule_repository.dart';

/// Ders programını iki yerde tutar:
///  - Firestore: users/{uid}/courses/{gün-saat}  → asıl kayıt, her cihazdan erişilir
///  - Hive ('schedule' kutusu, anahtar = uid)    → telefondaki kopya, internet yokken okunur
class HiveFirestoreScheduleRepository implements ScheduleRepository {
  /// Telefondaki kopya verilmezse kendisi oluşturur (uygulamada hep böyle).
  HiveFirestoreScheduleRepository({ScheduleLocalStore? localStore})
      : _local = localStore ?? ScheduleLocalStore();

  final ScheduleLocalStore _local; // Hive kısmı (ayrı sınıf, testi var)
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  String get _uid {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw Exception('Önce giriş yapmalısın.');
    return uid;
  }

  CollectionReference<Map<String, dynamic>> _courses(String uid) =>
      _db.collection('users').doc(uid).collection('courses');

  @override
  Future<List<CourseSlot>> getSchedule() async {
    final uid = _uid;
    try {
      // 1) Firestore'dan oku, telefondaki kopyayı güncelle.
      final snap = await _courses(uid).get();
      final slots = snap.docs.map((d) => CourseSlot.fromJson(d.data())).toList();
      await _local.save(uid, slots);
      return slots;
    } catch (_) {
      // 2) İnternet yoksa (ya da Firestore hata verirse) Hive'daki kopyayı döndür.
      return _local.read(uid);
    }
  }

  @override
  Future<void> saveSchedule(List<CourseSlot> slots) async {
    final uid = _uid;
    // Önce telefona yaz: internet gitse bile program kaybolmaz.
    await _local.save(uid, slots);

    // Sonra Firestore: eski dersleri sil, yenilerini yaz. Batch = hepsi birden
    // ya kaydedilir ya hiçbiri (yarım program kalmaz).
    final batch = _db.batch();
    final old = await _courses(uid).get();
    for (final doc in old.docs) {
      batch.delete(doc.reference);
    }
    for (final s in slots) {
      batch.set(_courses(uid).doc('${s.day}-${s.startHour}'), s.toJson());
    }
    await batch.commit();
  }
}
