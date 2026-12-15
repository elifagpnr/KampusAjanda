import 'package:flutter_test/flutter_test.dart';
import 'package:kampus_ajanda/features/club/viewmodel/create_event_view_model.dart';

/// Ekran 11 (Etkinlik Oluştur) form kurallarının testleri.
void main() {
  test('etkinlik adı boş, çok kısa ya da çok uzun olamaz', () {
    expect(EventFormValidators.title(''), isNotNull);
    expect(EventFormValidators.title('ab'), isNotNull);
    expect(EventFormValidators.title('a' * 61), isNotNull);
    expect(EventFormValidators.title('Akustik Gecesi'), isNull);
  });

  test('kapasite 1 ile 2000 arasında bir sayı olmalı', () {
    expect(EventFormValidators.capacity(''), isNotNull);
    expect(EventFormValidators.capacity('0'), isNotNull);
    expect(EventFormValidators.capacity('2001'), isNotNull);
    expect(EventFormValidators.capacity('40'), isNull);
  });

  test('en az 1, en fazla 3 etiket', () {
    expect(EventFormValidators.tags({}), isNotNull);
    expect(EventFormValidators.tags({'Müzik'}), isNull);
    expect(EventFormValidators.tags({'Müzik', 'Dans', 'Oyun', 'Spor'}), isNotNull);
  });

  test('başlangıç gelecekte, bitiş başlangıçtan sonra olmalı', () {
    final now = DateTime(2026, 12, 15, 15);
    final tomorrowNoon = DateTime(2026, 12, 16, 12);
    expect(EventFormValidators.times(DateTime(2026, 12, 15, 10), tomorrowNoon, now: now), isNotNull);
    expect(EventFormValidators.times(tomorrowNoon, DateTime(2026, 12, 16, 11), now: now), isNotNull);
    expect(EventFormValidators.times(tomorrowNoon, DateTime(2026, 12, 16, 13), now: now), isNull);
  });

  test('düzenlemede kapasite katılan sayısının altına inemez', () {
    expect(EventFormValidators.capacity('30', attending: 35), isNotNull);
    expect(EventFormValidators.capacity('40', attending: 35), isNull);
  });
}
