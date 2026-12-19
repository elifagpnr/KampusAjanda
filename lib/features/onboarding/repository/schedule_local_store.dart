import 'package:hive/hive.dart';

import '../../../models/course_slot.dart';

/// Ders programının telefondaki kopyası (Hive, 'schedule' kutusu, anahtar = uid).
/// Firebase'e hiç dokunmaz; bu yüzden testte Firebase başlatmadan denenebilir.
class ScheduleLocalStore {
  static const boxName = 'schedule';

  /// Kutu ilk kullanımda açılır (main.dart'a dokunmamak için).
  /// Kutu zaten açıksa Hive aynı kutuyu geri verir.
  Future<Box> _box() => Hive.openBox(boxName);

  /// Kullanıcının programını kaydeder. Aynı uid ile tekrar kaydedilirse
  /// eski program tamamen yenisiyle değişir.
  Future<void> save(String uid, List<CourseSlot> slots) async {
    final box = await _box();
    await box.put(uid, slots.map((s) => s.toJson()).toList());
  }

  /// Kullanıcının programını okur. Hiç kayıt yoksa boş liste döner.
  Future<List<CourseSlot>> read(String uid) async {
    final box = await _box();
    final raw = box.get(uid) as List? ?? const [];
    // Hive Map'leri Map<dynamic, dynamic> olarak verir; modele uygun hale getiriyoruz.
    return raw
        .map((m) => CourseSlot.fromJson(Map<String, dynamic>.from(m as Map)))
        .toList();
  }

  /// Kullanıcının telefondaki programını siler.
  Future<void> delete(String uid) async {
    final box = await _box();
    await box.delete(uid);
  }
}
