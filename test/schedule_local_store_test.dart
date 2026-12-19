import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
// Testte Flutter eklentisi yok; bu yüzden hive_flutter değil, düz hive kullanılır.
import 'package:hive/hive.dart';
import 'package:kampus_ajanda/features/onboarding/repository/schedule_local_store.dart';
import 'package:kampus_ajanda/models/course_slot.dart';

/// Ders programının Hive'daki kopyası (ScheduleLocalStore) için servis testleri.
/// Hafta 9: "servis katmanı için birim testleri".
void main() {
  late Directory tempDir;
  late ScheduleLocalStore store;

  setUp(() {
    // Her test boş, geçici bir klasörde başlar; gerçek veriye dokunulmaz.
    tempDir = Directory.systemTemp.createTempSync('schedule_test_');
    Hive.init(tempDir.path);
    store = ScheduleLocalStore();
  });

  tearDown(() async {
    // Kutuları kapatıp diskten siler, sonra geçici klasörü temizler.
    await Hive.deleteFromDisk();
    tempDir.deleteSync(recursive: true);
  });

  // Örnek program: Pazartesi 9-11 ve Çarşamba 13-15.
  const program = [
    CourseSlot(day: 1, startHour: 9, endHour: 11),
    CourseSlot(day: 3, startHour: 13, endHour: 15),
  ];

  // CourseSlot'ta == yok; karşılaştırmak için (gün, başlangıç, bitiş) listesine çeviriyoruz.
  List<List<int>> asList(List<CourseSlot> slots) =>
      slots.map((s) => [s.day, s.startHour, s.endHour]).toList();

  test('Kaydedilen ders programı aynı uid ile okununca aynısı geliyor', () async {
    await store.save('ali', program);

    final okunan = await store.read('ali');

    expect(asList(okunan), [
      [1, 9, 11],
      [3, 13, 15],
    ]);
  });

  test('Hiç kaydı olmayan kullanıcı için boş liste dönüyor', () async {
    final okunan = await store.read('kimse');

    expect(okunan, isEmpty);
  });

  test('İki farklı kullanıcının programı birbirine karışmıyor', () async {
    await store.save('ali', program);
    await store.save('ayse', const [CourseSlot(day: 5, startHour: 10, endHour: 12)]);

    expect(asList(await store.read('ali')), [
      [1, 9, 11],
      [3, 13, 15],
    ]);
    expect(asList(await store.read('ayse')), [
      [5, 10, 12],
    ]);
  });

  test('Aynı kullanıcı tekrar kaydedince eski program tamamen yenisiyle değişiyor', () async {
    await store.save('ali', program);
    await store.save('ali', const [CourseSlot(day: 2, startHour: 14, endHour: 16)]);

    // Eski iki ders kalmamalı, sadece yeni ders olmalı.
    expect(asList(await store.read('ali')), [
      [2, 14, 16],
    ]);
  });

  test('Program silindikten sonra okununca boş liste dönüyor', () async {
    await store.save('ali', program);

    await store.delete('ali');

    expect(await store.read('ali'), isEmpty);
  });
}
