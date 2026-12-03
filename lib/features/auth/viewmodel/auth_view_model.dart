import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repository/auth_providers.dart';

/// Giriş ekranının ViewModel'i (ekran 2). state: boşta / yükleniyor / hata.
class LoginViewModel extends AutoDisposeAsyncNotifier<void> {
  @override
  void build() {}

  /// Başarılıysa true. Başarılı girişten sonra yönlendirmeyi router yapar
  /// (giriş yapan kullanıcı Karşılama/Giriş'ten Sana Uygun'a gider).
  Future<bool> login(String email, String password) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(authRepositoryProvider).login(email, password),
    );
    return !state.hasError;
  }

  Future<bool> sendPasswordReset(String email) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(authRepositoryProvider).sendPasswordReset(email),
    );
    return !state.hasError;
  }
}

final loginViewModelProvider =
    AsyncNotifierProvider.autoDispose<LoginViewModel, void>(LoginViewModel.new);

/// Kayıt ekranının ViewModel'i (ekran 3).
class RegisterViewModel extends AutoDisposeAsyncNotifier<void> {
  @override
  void build() {}

  /// Başarılıysa true; ekran o zaman ilgi alanlarına (4) geçer.
  Future<bool> register(String name, String email, String password) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(authRepositoryProvider).register(name, email, password),
    );
    return !state.hasError;
  }
}

final registerViewModelProvider =
    AsyncNotifierProvider.autoDispose<RegisterViewModel, void>(RegisterViewModel.new);
