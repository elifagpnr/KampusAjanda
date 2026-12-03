# KampüsAjanda: yapay zeka asistanları için proje kuralları

Bu dosya, bu projede kod yazan yapay zeka asistanları (Claude, Copilot, ChatGPT vb.)
içindir. Kod önermeden önce oku ve buradaki kurallara uy. Ekip: Elif Ağpınar,
Zeynep Yüksel, Nisa Ay (YTÜ MTM4681 dönem projesi, Flutter, 3 kişi).

## Proje
YTÜ öğrencilerine boş saatlerine ve ilgi alanlarına göre kampüs etkinlikleri öneren
Flutter uygulaması. Öğrenci tarafı (ekran 1-9, 13) ve kulüp yetkilisi tarafı
(ekran 9.1, 10, 10.1, 11, 12). Final teslim: Android APK. Sunum ~24 Aralık 2026,
kod dondurma 20 Aralık 2026.

## Sürümler (DEĞİŞTİRME)
- Flutter **3.50.1** (stable), Dart 3.14. Ekipte herkes bu sürümü kullanır.
- `flutter_riverpod` **2.6.x** (Riverpod 3 DEĞİL). `Notifier`, `AsyncNotifier`,
  `AutoDisposeAsyncNotifier`, `StreamProvider`, `StateProvider` kullanılır.
  Riverpod 3 sözdizimi önerme, code generation (`@riverpod`, build_runner) kullanma.
- `go_router` 17.x, `firebase_core` 5.x, `firebase_auth` 7.x, `cloud_firestore` 7.x,
  `hive` 2.x + `hive_flutter`, `google_fonts`, `intl`, `http`,
  `flutter_local_notifications` 22.x, `timezone`, `connectivity_plus`.
- Android: Gradle 9.5.0, Android Gradle Plugin 9.3.1, Kotlin 2.4.20, Java 17,
  core library desugaring açık. Derleme hatası olursa bu sürümleri düşürmeyi
  ÖNERME; hatayı ekibe (Nisa) bildir.
- `package:flutter/material.dart` için analyzer'ın verdiği "deprecated" **info**
  uyarıları bilinen durum; import'ları `material_ui`'a çevirme.

## Dokunulmayacak dosyalar (sadece Nisa değiştirir)
- `pubspec.yaml`, `pubspec.lock` (yeni paket gerekiyorsa ekleme, öner ve Nisa'ya sor)
- `lib/core/router/` (ekran adresleri ve yönlendirme)
- `android/` ayar dosyaları, `lib/firebase_options.dart`, `firebase.json`
  (`flutterfire configure` çalıştırma)
- `lib/models/` alan adları (Firestore'daki veriyle eşleşir)

## Mimari: MVVM + Riverpod + Repository
```
lib/
  main.dart                 Firebase.initializeApp, Hive.initFlutter, ProviderScope
  core/router/              AppRoutes (bütün adresler), app_shell (öğrenci alt menüsü),
                            club_shell (kulüp alt menüsü), placeholder_page
  core/theme/               AppColors (bütün renkler), AppTheme (Inter, bileşen stilleri)
  core/widgets/             EventCard, FitBadge, MatchCircle, InterestChip, GradientBackground
  models/                   Event, UserProfile, Club, ClubCode, CourseSlot, Attendance,
                            FreeSlot, WeatherInfo (fromJson(id, json) / toJson)
  services/                 matching_service.dart (eşleştirme algoritması)
  features/<özellik>/view|viewmodel|repository
    auth/        ekran 1-3   (Elif)
    onboarding/  ekran 4-5   (Elif)
    profile/     ekran 9     (Elif)
    events/      ekran 6, 7, 7.1, 07.2, 13 (Zeynep); 06.1/06.2 widget'ları Elif, 06.3 Nisa
    calendar/    ekran 8     (Nisa)
    club/        ekran 9.1, 10, 10.1, 11, 12 (Nisa)
  dev/                      deneme uygulamaları (APK'ya girmez)
```
Kurallar:
- View sadece ViewModel/provider'ı bilir; Firebase'e doğrudan View'dan erişme.
- Repository arayüzü (abstract class) + Firebase'li uygulaması ayrı dosyada.
- Ekranlar arası geçiş: `context.go(AppRoutes.forYou)`, `context.push(AppRoutes.event(id))`.
  Adresi elle string olarak yazma.
- Renk kodu yazma: `AppColors.navy` vb. Hazır bileşenler (`FilledButton`, `Card`,
  `TextField`) temadan stil alır; tekrar stil verme.
- Her ekranın kendi dosyası var; başkasının dosyasını değiştirme. Ortak bir şey
  gerekiyorsa ayrı widget dosyası yaz (ör. `features/events/view/widgets/...`).
- Dokunma alanı en az 48 px; durum renkleri her zaman yazıyla birlikte (WCAG AA).

## Mevcut provider'lar (yeniden yazma, kullan)
- `authRepositoryProvider`, `loginViewModelProvider`, `registerViewModelProvider`
- `eventRepositoryProvider`, `upcomingEventsProvider`, `myAttendanceProvider`
  (`features/events/repository/event_providers.dart`)
- `forYouProvider`, `forYouFilterProvider` (ekran 6)
- `userProfileProvider`, `myCoursesProvider`: GEÇİCİ, Elif'in ScheduleRepository'si
  gelince değişecek.

## Firestore yapısı
- `users/{uid}`: name, email, interests[], reminderMinutes (varsayılan 1440), adminClubId?
- `users/{uid}/courses/{day-startHour}`: day (1=Pzt..5=Cum), startHour, endHour
- `users/{uid}/attending/{eventId}`: joinedAt, reminderOn
- `events/{id}`: title, description, clubId, clubName, posterUrl?, startTime, endTime
  (Timestamp), location, tags[], capacity, attendeeCount, isOutdoor
- `clubs/{id}`: name, isVerified, presidentUid, adminUids[] (en fazla 3)
- `clubCodes/{code}`: clubId, isUsed, expiresAt (8 karakter, tek kullanımlık, 30 gün)
- Katıl / vazgeç transaction ile yapılır ve `attendeeCount` ±1 değişir.
- Firebase Storage KULLANILMAZ (ücretsiz Spark planı). Afiş yoksa baş harf kutusu.

## Verilmiş kararlar (değiştirme)
- Eşleştirme: `MatchingService` (services/matching_service.dart).
  puan = 100 × (0.50·zaman + 0.35·ilgi + 0.15·popülerlik). Zaman: ders programındaki
  (CourseSlot) derslerle çakışma yok 1, kısmen 0.5, tamamen 0. İlgi: etiketlerin
  ilgi alanında olan oranı. Popülerlik: attendeeCount / capacity. Testler:
  `test/matching_service_test.dart` (Flutter Workshop örneği = 98).
- 9.1 ve 10.1 ayrı sayfa değil, alttan açılan pencere:
  `ClubActivateSheet.show(context)`, `ClubAdminsSheet.show(context)`.
- Kulüp ekranlarının ayrı alt menüsü var (Panel / Etkinlikler); 11 üstüne açılır.
- Yönlendirme: giriş yoksa /welcome; giriş varsa /welcome ve /login'den /for-you'ya.
  Kayıttan sonra `context.go(AppRoutes.interests)`.
- Kayıt: sadece `@std.yildiz.edu.tr`, şifre en az 8 karakter. Hata mesajları Türkçe.
- Varsayılan hatırlatma: etkinlikten 1 gün önce.
- Firebase sadece Android ve Web'e bağlı (iOS yok). Geliştirmede `flutter run -d chrome` olur.

## Çalışma akışı
- Herkes kendi dalında çalışır (elif / zeynep / nisa), iş bitince PR açıp kendisi
  birleştirir. Başlamadan: `git checkout main && git pull`, sonra kendi dalına
  `git merge main`.
- Commit'ten önce `flutter analyze` (error olmamalı). Commit'te genelde `git add lib`.
- Commit mesajları Türkçe ve ne yapıldığını söyler ("Ekran 4: en az 3 ilgi alanı kontrolü").
- Demo/test: `flutter run -t lib/dev/demo_app_main.dart --dart-define=DEMO_PASSWORD=...`
  (şifre repoda değil, ekipten iste). Kulüp yetkilisi için `--dart-define=DEMO_USER=kulup`.

## Asistana not
Öğrenciler bu kodu soru-cevapta anlatacak: yazdığın kodu kısa Türkçe yorumlarla
açıkla, gereksiz karmaşıklıktan kaçın ve bu dosyadaki kararlarla çelişen bir şey
önermeden önce kullanıcıya sor.
