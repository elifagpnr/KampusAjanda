import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../models/course_slot.dart';
import 'schedule_repository.dart';

/// Ders programını iki yerde tutar:
///  - Firestore: users/{uid}/courses/{gün-saat}  → asıl kayıt, her cihazdan erişilir
///  - Hive ('schedule' kutusu, anahtar = uid)    → telefondaki kopya, internet yokken okunur
class HiveFirestoreScheduleRepository implements ScheduleRepository {
  static const _boxName = 'schedule';

  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  String get _uid {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw Exception('Önce giriş yapmalısın.');
    return uid;
  }

  CollectionReference<Map<String, dynamic>> _courses(String uid) =>
      _db.collection('users').doc(uid).collection('courses');

  /// Hive kutusu ilk kullanımda açılır (main.dart'a dokunmamak için).
  Future<Box> _box() => Hive.openBox(_boxName);

  @override
  Future<List<CourseSlot>> getSchedule() async {
    final uid = _uid;
    try {
      // 1) Firestore'dan oku, telefondaki kopyayı güncelle.
      final snap = await _courses(uid).get();
      final slots = snap.docs.map((d) => CourseSlot.fromJson(d.data())).toList();
      await _saveLocal(uid, slots);
      return slots;
    } catch (_) {
      // 2) İnternet yoksa (ya da Firestore hata verirse) Hive'daki kopyayı döndür.
      return _readLocal(uid);
    }
  }

  @override
  Future<void> saveSchedule(List<CourseSlot> slots) async {
    final uid = _uid;
    // Önce telefona yaz: internet gitse bile program kaybolmaz.
    await _saveLocal(uid, slots);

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

  Future<void> _saveLocal(String uid, List<CourseSlot> slots) async {
    final box = await _box();
    await box.put(uid, slots.map((s) => s.toJson()).toList());
  }

  Future<List<CourseSlot>> _readLocal(String uid) async {
    final box = await _box();
    final raw = box.get(uid) as List? ?? const [];
    // Hive Map'leri Map<dynamic, dynamic> olarak verir; modele uygun hale getiriyoruz.
    return raw
        .map((m) => CourseSlot.fromJson(Map<String, dynamic>.from(m as Map)))
        .toList();
  }
}
