import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/club.dart';
import '../models/club_code.dart';
import '../models/course_slot.dart';
import '../models/event.dart';
import '../models/user_profile.dart';

/// Demo hesaplarının şifresi koda yazılmaz (repo herkese açık);
/// çalıştırırken --dart-define=DEMO_PASSWORD=... ile verilir.
const _demoPassword = String.fromEnvironment('DEMO_PASSWORD');

/// Güvenlik kuralları açıkken demo verisini sadece bu "kurulum" hesabı yazabilir
/// (firestore.rules > isSeeder). Şifresi --dart-define=SEED_PASSWORD=... ile verilir, repoya yazılmaz.
const seedEmail = 'kurulum@kampusajanda.dev';
const _seedPassword = String.fromEnvironment('SEED_PASSWORD');

const studentEmail = 'demo.ogrenci@std.yildiz.edu.tr';
const adminEmail = 'demo.kulup@std.yildiz.edu.tr';

/// Ekran 9.1'de denemek için kulüp kodu (mockup'taki kod). Müzik Kulübü'ne ait.
const demoClubCode = 'K7Q2M4XA';

/// Her kulübün SKS kodu (9.1). Müzik'inki yukarıdaki demo kodu; diğer kulüplerin
/// yetkilisi yok, kodu ilk kullanan kişi o kulübün başkanı olur (sunumda canlı gösterim için).
/// Karışmasın diye 0/O ve 1/I gibi benzer karakterler kullanılmadı.
const clubCodes = {
  'muzik': demoClubCode,
  'yazilim': 'YZ4P8KTM',
  'ieee': 'EE7R3NWQ',
  'isletme': 'SL5H9BVD',
  'girisimcilik': 'GR6C2XJL',
  'astronomi': 'AS8F4YQP',
  'cevre': 'CV3M7TRK',
};

/// Kulüpler: id → ad. Müzik ve Yazılım mockup'tan, diğerleri gerçek YTÜ kulüpleri.
const _clubs = {
  'muzik': 'YTÜ Müzik Kulübü',
  'yazilim': 'YTÜ Yazılım Kulübü',
  'ieee': 'YTÜ IEEE Öğrenci Kolu',
  'isletme': 'YTÜ İşletme Kulübü',
  'girisimcilik': 'YTÜ Girişimcilik Kulübü',
  'astronomi': 'YTÜ Astronomi Kulübü',
  'cevre': 'YTÜ Çevre Kulübü',
};

/// Bugünden [days] gün sonra, saat [h]:[m]. Böylece veri her çalıştırmada güncel olur.
/// Video / sunum için kaydırma (varsayılan 0):
///   --dart-define=SEED_DAY_SHIFT=-1  → "yarın"ki etkinlikler bugüne gelir
///   --dart-define=SEED_HOUR_SHIFT=4  → bütün etkinlikler 4 saat ileri kayar
const _dayShift = int.fromEnvironment('SEED_DAY_SHIFT');
const _hourShift = int.fromEnvironment('SEED_HOUR_SHIFT');

DateTime _at(int days, int h, [int m = 0]) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day + days + _dayShift, h + _hourShift, m);
}

/// Etkinlikler. Etiketler ekran 4'teki ilgi alanlarıyla birebir aynı yazılmalı.
List<Event> _events() {
  Event e(String id, String title, String desc, String club, int day,
      List<int> start, List<int> end, String place, List<String> tags,
      int cap, int count, {bool outdoor = false}) {
    return Event(
      id: id,
      title: title,
      description: desc,
      clubId: club,
      clubName: _clubs[club]!,
      startTime: _at(day, start[0], start[1]),
      endTime: _at(day, end[0], end[1]),
      location: place,
      tags: tags,
      capacity: cap,
      attendeeCount: count,
      isOutdoor: outdoor,
    );
  }

  return [
    e('evt-flutter-workshop', 'Flutter Workshop',
        'İlk Flutter uygulamanı 75 dakikada yaz. Bilgisayarını getir.',
        'yazilim', 1, [12, 15], [13, 30], 'KMF B-201', ['Teknoloji'], 40, 34),
    // Sunum günü (seed sunumdan 1 gün önce çalıştırılınca "Bugün") için iki etkinlik daha:
    // biri boş saate uyuyor, biri dersle kısmen çakışıyor ve açık hava (hava durumu görünsün).
    e('evt-staj-atolyesi', 'Staj Başvuru Atölyesi',
        'CV ve staj başvurusu için ipuçları, sonunda kısa soru-cevap.',
        'isletme', 1, [13, 30], [14, 45], 'KMF B-104', ['Kariyer'], 60, 22),
    e('evt-teleskop-gozlemi', 'Gün Batımı Teleskop Gözlemi',
        'Kampüs çimlerinde teleskopla güneş batarken gözlem. Hava kapalıysa iptal.',
        'astronomi', 1, [16, 0], [17, 30], 'Davutpaşa Çim Alan', ['Bilim', 'Doğa'], 30, 11,
        outdoor: true),
    e('evt-gomulu-sistemler', 'Gömülü Sistemler Atölyesi',
        'Arduino ile sensör okuma ve basit bir otomasyon projesi.',
        'ieee', 2, [12, 15], [13, 45], 'EEF Laboratuvar 3', ['Teknoloji', 'Bilim'], 35, 21),
    e('evt-kariyer-soylesisi', 'Kariyer Söyleşisi',
        'Sektörden mezunlarla staj ve ilk iş deneyimleri üzerine söyleşi.',
        'isletme', 2, [16, 30], [17, 30], 'Oditoryum', ['Kariyer'], 120, 76),
    e('evt-doga-fotograf', 'Doğa ve Fotoğraf Yürüyüşü',
        'Yıldız Parkı\'nda telefonla doğa fotoğrafçılığı yürüyüşü.',
        'cevre', 3, [12, 30], [13, 45], 'Yıldız Parkı girişi', ['Fotoğraf', 'Doğa'], 30, 18,
        outdoor: true),
    e('evt-mezun-kahve', 'Kahve & Sohbet: Mezunlarla',
        'Mezunlarla küçük gruplar halinde sohbet.',
        'isletme', 3, [16, 0], [17, 0], 'Kampüs Kafe', ['Kariyer'], 25, 12),
    e('evt-girisimcilik-zirvesi', 'Girişimcilik Zirvesi',
        'Girişimcilerle paneller, yatırımcı oturumu ve ağ kurma.',
        'girisimcilik', 4, [10, 0], [17, 0], 'Kongre ve Kültür Merkezi', ['Girişimcilik', 'Kariyer'], 300, 210),
    e('evt-gozlem-gecesi', 'Gökyüzü Gözlem Gecesi',
        'Teleskoplarla Ay ve gezegen gözlemi. Hava bulutluysa iptal edilir.',
        'astronomi', 5, [19, 0], [21, 0], 'Davutpaşa Orta Bahçe', ['Bilim', 'Doğa'], 60, 41,
        outdoor: true),
    e('evt-akustik-gecesi', 'Akustik Gecesi',
        'Kulüp üyelerinden akustik performanslar.',
        'muzik', 6, [19, 0], [21, 0], 'Kafeterya Sahnesi', ['Müzik'], 80, 64),
    e('evt-yapay-zeka', 'Yapay Zeka Söyleşisi',
        'Görüntü işleme ve büyük dil modelleri üzerine sohbet.',
        'ieee', 7, [15, 0], [16, 30], 'EEF Konferans Salonu', ['Teknoloji', 'Bilim', 'Kariyer'], 150, 98),
    e('evt-muzik-produksiyonu', 'Müzik Prodüksiyonu Atölyesi',
        'Bilgisayarda ilk parçanı kaydet ve düzenle.',
        'muzik', 8, [14, 0], [16, 0], 'Derslik A-101', ['Müzik', 'Teknoloji'], 30, 28),
    e('evt-campus-fest', 'Campus Fest 2026',
        'Konserler, stantlar ve yarışmalarla dönem sonu festivali.',
        'muzik', 9, [16, 0], [22, 0], 'Orta Bahçe', ['Müzik', 'Dans'], 500, 342,
        outdoor: true),
    e('evt-pitch-gecesi', 'Startup Pitch Gecesi',
        'Öğrenci girişimleri 3 dakikada fikirlerini sunuyor.',
        'girisimcilik', 10, [18, 0], [20, 0], 'Teknopark Salonu', ['Girişimcilik'], 100, 47),
    e('evt-koro-secmeleri', 'Koro Seçmeleri',
        'Yeni dönem korosu için seçmeler. Hazırlık gerekmez.',
        'muzik', 11, [13, 0], [15, 0], 'Kültür Merkezi', ['Müzik'], 40, 21),
    e('evt-cevre-temizlik', 'Kampüs Temizlik Günü',
        'Gönüllülerle kampüs ve çevresinde temizlik.',
        'cevre', 12, [10, 0], [12, 0], 'Davutpaşa Ana Kapı', ['Gönüllülük', 'Doğa'], 80, 23,
        outdoor: true),
    e('evt-oyun-gelistirme', 'Oyun Geliştirme Atölyesi',
        'Unity ile 2 saatte basit bir 2D oyun.',
        'yazilim', 13, [12, 30], [14, 0], 'KMF B-105', ['Oyun', 'Teknoloji'], 35, 15),
    // Geçmiş etkinlik: ekran 12'deki "Geçmiş" sekmesi boş kalmasın.
    e('evt-tanisma-konseri', 'Tanışma Konseri',
        'Dönem başı tanışma konseri.',
        'muzik', -5, [18, 0], [20, 0], 'Kafeterya Sahnesi', ['Müzik'], 100, 92),
  ];
}

/// Hesabı açar; zaten varsa (ikinci çalıştırma) giriş yapar. uid döndürür.
Future<String> _account(String email, [String password = _demoPassword]) async {
  final auth = FirebaseAuth.instance;
  try {
    final cred = await auth.createUserWithEmailAndPassword(
        email: email, password: password);
    return cred.user!.uid;
  } on FirebaseAuthException catch (e) {
    if (e.code != 'email-already-in-use') rethrow;
    final cred = await auth.signInWithEmailAndPassword(
        email: email, password: password);
    return cred.user!.uid;
  }
}

Future<void> seedDemoData({required void Function(String) log}) async {
  if (_demoPassword.length < 6 || _seedPassword.length < 6) {
    log('HATA: Şifre verilmedi. --dart-define=DEMO_PASSWORD=... ve '
        '--dart-define=SEED_PASSWORD=... ekleyin (en az 6 karakter).');
    return;
  }
  try {
    final db = FirebaseFirestore.instance;

    // 1) Demo hesapları
    final adminUid = await _account(adminEmail);
    log('✓ Demo yetkili hesabı: $adminEmail');
    final studentUid = await _account(studentEmail);
    log('✓ Demo öğrenci hesabı: $studentEmail');

    // Verileri kurulum hesabıyla yaz (güvenlik kuralları sadece ona izin veriyor).
    await _account(seedEmail, _seedPassword);
    log('✓ Kurulum hesabıyla giriş yapıldı');

    final batch = db.batch();

    // 2) Kulüpler. Müzik Kulübü'nün yetkilisi demo yetkili hesabı.
    _clubs.forEach((id, name) {
      final isMuzik = id == 'muzik';
      final club = Club(
        id: id,
        name: name,
        isVerified: true,
        presidentUid: isMuzik ? adminUid : 'demo-$id',
        adminUids: isMuzik ? [adminUid] : [],
      );
      batch.set(db.collection('clubs').doc(id), club.toJson());
    });

    // 3) Kulüp kodları (9.1): her kulübe bir tane, kullanılmamış, 30 gün geçerli.
    clubCodes.forEach((clubId, value) {
      final code = ClubCode(
        code: value,
        clubId: clubId,
        isUsed: false,
        expiresAt: DateTime.now().add(const Duration(days: 30)),
      );
      batch.set(db.collection('clubCodes').doc(code.code), code.toJson());
    });

    // 4) Kullanıcı belgeleri
    batch.set(
      db.collection('users').doc(adminUid),
      const UserProfile(
        uid: '',
        name: 'Mert Demir',
        email: adminEmail,
        interests: ['Müzik', 'Girişimcilik', 'Teknoloji'],
        adminClubId: 'muzik',
      ).toJson(),
    );
    batch.set(
      db.collection('users').doc(studentUid),
      const UserProfile(
        uid: '',
        name: 'Ayşe Yılmaz',
        email: studentEmail,
        interests: ['Teknoloji', 'Kariyer', 'Müzik'],
      ).toJson(),
    );

    // 5) Demo öğrencinin ders programı (gün: 1 = Pazartesi ... 5 = Cuma)
    const courses = [
      CourseSlot(day: 1, startHour: 9, endHour: 12),
      CourseSlot(day: 1, startHour: 14, endHour: 16),
      CourseSlot(day: 2, startHour: 10, endHour: 12),
      CourseSlot(day: 2, startHour: 14, endHour: 17),
      CourseSlot(day: 3, startHour: 9, endHour: 11),
      CourseSlot(day: 3, startHour: 13, endHour: 15),
      CourseSlot(day: 4, startHour: 10, endHour: 12),
      CourseSlot(day: 4, startHour: 15, endHour: 17),
      CourseSlot(day: 5, startHour: 9, endHour: 12),
    ];
    for (final c in courses) {
      batch.set(
        db.collection('users').doc(studentUid).collection('courses')
            .doc('${c.day}-${c.startHour}'),
        c.toJson(),
      );
    }

    // 6) Etkinlikler
    final events = _events();
    for (var i = 0; i < events.length; i++) {
      batch.set(db.collection('events').doc(events[i].id), {
        ...events[i].toJson(),
        // "Son eklenenler" için: her etkinlik bir öncekinden 5 saat önce eklenmiş gibi.
        'createdAt': Timestamp.fromDate(DateTime.now().subtract(Duration(hours: 5 * i))),
      });
    }

    await batch.commit();
    log('✓ ${_clubs.length} kulüp, ${events.length} etkinlik, ${clubCodes.length} kulüp kodu (Müzik: $demoClubCode), '
        '${courses.length} ders yüklendi.');

    await FirebaseAuth.instance.signOut();
    log('BİTTİ. Uygulamayı kapatabilirsiniz (Terminal\'de q).');
  } catch (e) {
    log('HATA: $e');
  }
}
