import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kampus_ajanda/core/utils/tr_date.dart';
import 'package:kampus_ajanda/core/widgets/event_card.dart';
import 'package:kampus_ajanda/core/widgets/fit_badge.dart';
import 'package:kampus_ajanda/features/events/view/widgets/offline_banner.dart';
import 'package:kampus_ajanda/models/event.dart';

/// Widget testleri: ekran parçalarını telefon / emülatör olmadan sanal olarak çizip dener.
/// Firebase ve internet kullanılmaz; çalıştırmak için: flutter test

/// Test için örnek etkinlik.
final _event = Event(
  id: 'e1',
  title: 'Flutter Workshop',
  description: '',
  clubId: 'yazilim',
  clubName: 'YTÜ Yazılım Kulübü',
  startTime: DateTime(2026, 12, 22, 12, 15),
  endTime: DateTime(2026, 12, 22, 13, 30),
  location: 'KMF B-201',
  tags: const ['Teknoloji'],
  capacity: 40,
  attendeeCount: 12,
  isOutdoor: false,
);

/// Parçayı basit bir uygulamanın içine koyar (Material yazı ve renkleri için gerekli).
Widget _app(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  testWidgets('Etkinlik kartı (ekran 6): ad, saat, yer, uyum yüzdesi ve rozet görünür', (tester) async {
    var tapped = false;
    await tester.pumpWidget(_app(EventCard(
      event: _event,
      score: 92,
      fitStatus: FitStatus.fits,
      onTap: () => tapped = true,
    )));

    expect(find.text('Flutter Workshop'), findsOneWidget);
    expect(find.textContaining('12:15-13:30'), findsOneWidget); // "<gün> · 12:15-13:30"
    expect(find.text('KMF B-201'), findsOneWidget);
    expect(find.text('%92'), findsOneWidget);
    expect(find.text('Boşluğuna uyuyor'), findsOneWidget);
    expect(find.text('F'), findsOneWidget); // afiş yerine baş harf kutusu

    await tester.tap(find.byType(EventCard));
    expect(tapped, isTrue); // karta dokununca detay açılacak
  });

  testWidgets('Kulüp listesinde (puansız) uyum yüzdesi ve rozet görünmez', (tester) async {
    await tester.pumpWidget(_app(EventCard(event: _event)));

    expect(find.text('Flutter Workshop'), findsOneWidget);
    expect(find.text('%92'), findsNothing);
    expect(find.byType(FitBadge), findsNothing);
  });

  testWidgets('Uyum rozeti üç durumda doğru yazıyı gösterir', (tester) async {
    await tester.pumpWidget(_app(const Column(children: [
      FitBadge(status: FitStatus.fits),
      FitBadge(status: FitStatus.partly),
      FitBadge(status: FitStatus.conflicts),
    ])));

    expect(find.text('Boşluğuna uyuyor'), findsOneWidget);
    expect(find.text('Kısmen çakışıyor'), findsOneWidget);
    expect(find.text('Dersle çakışıyor'), findsOneWidget);
  });

  testWidgets('İnternet yokken kırmızı bant görünür (06.1)', (tester) async {
    await tester.pumpWidget(ProviderScope(
      // Gerçek bağlantı kontrolü yerine "internet yok" veriyoruz.
      overrides: [isOnlineProvider.overrideWith((ref) => Stream.value(false))],
      child: _app(const OfflineBanner()),
    ));
    await tester.pumpAndSettle(); // akıştan değer gelsin, bant açılma animasyonu bitsin

    expect(find.textContaining('Çevrimdışısın'), findsOneWidget);
  });

  testWidgets('İnternet varken bant görünmez', (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [isOnlineProvider.overrideWith((ref) => Stream.value(true))],
      child: _app(const OfflineBanner()),
    ));
    await tester.pumpAndSettle();

    expect(find.textContaining('Çevrimdışısın'), findsNothing);
  });

  test('Kartın gün yazısı: Bugün, Yarın, sonra gün ve tarih', () {
    final now = DateTime(2026, 12, 17, 18, 0); // Perşembe
    expect(trRelativeDay(DateTime(2026, 12, 17, 20, 0), now: now), 'Bugün');
    expect(trRelativeDay(DateTime(2026, 12, 18, 9, 0), now: now), 'Yarın');
    expect(trRelativeDay(DateTime(2026, 12, 19, 10, 0), now: now), 'Cumartesi 19 Aralık');
  });
}
