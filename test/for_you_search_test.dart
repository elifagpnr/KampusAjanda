import 'package:flutter_test/flutter_test.dart';
import 'package:kampus_ajanda/features/events/viewmodel/for_you_view_model.dart';
import 'package:kampus_ajanda/models/event.dart';
import 'package:kampus_ajanda/services/matching_service.dart';

/// Ekran 6: arama ve "Yeni" (son eklenenler) sıralaması testleri.
MatchResult _result(String id, {DateTime? createdAt, int score = 50}) => MatchResult(
      event: Event(
        id: id,
        title: id,
        description: '',
        clubId: 'c',
        clubName: 'Kulüp',
        startTime: DateTime(2026, 12, 22, 12),
        endTime: DateTime(2026, 12, 22, 13),
        location: 'B-204',
        tags: const [],
        capacity: 10,
        attendeeCount: 0,
        isOutdoor: false,
        createdAt: createdAt,
      ),
      score: score,
      timeFit: TimeFit.fits,
      reasons: const [],
    );

void main() {
  test('Arama büyük-küçük harf ve Türkçe karakter farkını yok sayar', () {
    expect(matchesQuery('YTÜ İşletme Günü', 'işletme'), isTrue);
    expect(matchesQuery('YTÜ İşletme Günü', 'ISLETME'), isTrue);
    expect(matchesQuery('Flutter Workshop', 'flut'), isTrue);
    expect(matchesQuery('Flutter Workshop', 'koro'), isFalse);
    expect(matchesQuery('Flutter Workshop', '   '), isTrue); // boş arama her şeyi gösterir
  });

  test('"Yeni" sıralaması: en son eklenen üstte, eklenme zamanı olmayan sonda', () {
    final sorted = sortNewestFirst([
      _result('eski', createdAt: DateTime(2026, 12, 1)),
      _result('zamansiz'),
      _result('yeni', createdAt: DateTime(2026, 12, 15)),
    ]);
    expect(sorted.map((r) => r.event.id).toList(), ['yeni', 'eski', 'zamansiz']);
  });
}
