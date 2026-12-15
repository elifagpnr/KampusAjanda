import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repository/interests_repository.dart';

/// Ekran 4'te gösterilen ilgi alanları (mockup'taki sırayla).
/// Demo verisindeki etkinlik etiketleri de bunlardan seçildi.
const allInterests = [
  'Teknoloji', 'Müzik', 'Kariyer', 'Spor', 'Sinema', 'Girişimcilik', 'Tiyatro',
  'Fotoğraf', 'Doğa', 'Oyun', 'Dans', 'Gönüllülük', 'Edebiyat', 'Bilim',
];

/// En az kaç alan seçilmeli (eşleştirmenin anlamlı çalışması için).
const minInterests = 3;

/// Ekran 4'ün ViewModel'i. Giriş ekranındakiyle aynı yapı:
/// state = boşta / yükleniyor / hata.
class InterestsViewModel extends AutoDisposeAsyncNotifier<void> {
  @override
  void build() {}

  /// Başarılıysa true; ekran o zaman ders programına (5) geçer.
  Future<bool> save(Set<String> selected) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(interestsRepositoryProvider).saveInterests(selected.toList()),
    );
    return !state.hasError;
  }
}

final interestsViewModelProvider =
    AsyncNotifierProvider.autoDispose<InterestsViewModel, void>(InterestsViewModel.new);
