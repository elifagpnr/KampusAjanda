import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/club.dart';
import '../../../models/event.dart';
import '../../events/repository/event_providers.dart';
import '../repository/club_providers.dart';

/// Ekran 11'in kuralları. Ekrandan ayrı, böylece test edilebilir.
/// Her fonksiyon: sorun yoksa null, varsa Türkçe hata mesajı.
class EventFormValidators {
  static const maxTags = 3;
  static const maxCapacity = 2000;

  static String? title(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return 'Etkinlik adını yaz';
    if (t.length < 3) return 'En az 3 karakter olmalı';
    if (t.length > 60) return 'En fazla 60 karakter olabilir';
    return null;
  }

  static String? description(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return 'Kısa bir açıklama yaz';
    if (t.length > 300) return 'En fazla 300 karakter olabilir';
    return null;
  }

  static String? location(String? v) =>
      (v?.trim() ?? '').isEmpty ? 'Yeri yaz (ör. Derslik B-204)' : null;

  /// [attending]: düzenlemede, şu an katılan kişi sayısı (kapasite bunun altına inemez).
  static String? capacity(String? v, {int attending = 0}) {
    final n = int.tryParse(v?.trim() ?? '');
    if (n == null) return 'Kişi sayısını yaz';
    if (n < 1) return 'En az 1 kişi olmalı';
    if (n > maxCapacity) return 'En fazla $maxCapacity kişi';
    if (n < attending) return 'Şu an $attending kişi katılıyor, daha az olamaz';
    return null;
  }

  static String? tags(Set<String> tags) {
    if (tags.isEmpty) return 'En az 1 etiket seç (eşleştirme bunlara göre yapılır)';
    if (tags.length > maxTags) return 'En fazla $maxTags etiket seçebilirsin';
    return null;
  }

  /// Başlangıç gelecekte, bitiş başlangıçtan sonra olmalı.
  static String? times(DateTime start, DateTime end, {DateTime? now}) {
    if (!start.isAfter(now ?? DateTime.now())) return 'Başlangıç zamanı geçmiş olamaz';
    if (!end.isAfter(start)) return 'Bitiş saati başlangıçtan sonra olmalı';
    return null;
  }
}

/// Ekran 11'in ViewModel'i (Nisa): "Yayınla" ya da (12'den gelindiyse) "Kaydet".
/// state = boşta / yükleniyor / hata (Elif'in giriş ekranındakiyle aynı yapı).
class CreateEventViewModel extends AutoDisposeAsyncNotifier<void> {
  @override
  void build() {}

  /// Başarılıysa true; ekran o zaman kapanır.
  /// [editing] doluysa yeni etkinlik açılmaz, o etkinlik güncellenir.
  Future<bool> publish({
    Event? editing,
    required Club club,
    required String title,
    required String description,
    required Set<String> tags,
    required DateTime start,
    required DateTime end,
    required String location,
    required int capacity,
    required bool isOutdoor,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() {
      final event = Event(
        id: editing?.id ?? '', // yeni etkinlikte Firestore belgeye kendisi ad verir
        title: title.trim(),
        description: description.trim(),
        clubId: club.id,
        clubName: club.name,
        startTime: start,
        endTime: end,
        location: location.trim(),
        tags: tags.toList(),
        capacity: capacity,
        attendeeCount: editing?.attendeeCount ?? 0, // yeni etkinlikte henüz katılan yok
        isOutdoor: isOutdoor,
      );
      final repo = ref.read(eventRepositoryProvider);
      return editing == null ? repo.createEvent(event) : repo.updateEvent(event);
    });
    return !state.hasError;
  }
}

final createEventViewModelProvider =
    AutoDisposeAsyncNotifierProvider<CreateEventViewModel, void>(CreateEventViewModel.new);

/// "Tahmini erişim": seçili etiketlerle ilgilenen öğrenci sayısı.
/// Anahtar yazı olarak verilir ("Kariyer,Teknoloji"), çünkü family'de liste
/// her seferinde yeni nesne sayılır ve gereksiz yeniden sorgu olur.
final estimatedReachProvider = FutureProvider.autoDispose.family<int, String>((ref, tagsKey) {
  final tags = tagsKey.isEmpty ? <String>[] : tagsKey.split(',');
  return ref.watch(clubRepositoryProvider).countInterestedStudents(tags);
});
