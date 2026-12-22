import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/club.dart';
import '../../../models/user_profile.dart';
import '../repository/club_providers.dart';
import 'club_panel_view_model.dart' show clubProvider;

/// Ekran 9.1 ve 10.1'in ViewModel'leri (Nisa).

/// 9.1: Kod 8 karakter olunca otomatik kontrol (kullanmadan). Geçerliyse kulübü verir,
/// değilse hata (ClubFailure mesajı) verir. ".family": koda göre ayrı ayrı.
final codePreviewProvider = FutureProvider.autoDispose.family<Club, String>(
  (ref, code) => ref.watch(clubRepositoryProvider).checkCode(code),
);

/// 9.1: "Yetkili Ol" butonu. state: boşta / yükleniyor / hata.
class ActivateCodeViewModel extends AutoDisposeAsyncNotifier<void> {
  @override
  void build() {}

  Future<bool> activate(String code) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(clubRepositoryProvider).activateWithCode(code),
    );
    return !state.hasError;
  }
}

final activateCodeViewModelProvider =
    AsyncNotifierProvider.autoDispose<ActivateCodeViewModel, void>(ActivateCodeViewModel.new);

/// 10.1: Kulübün yetkilileri (ad, e-posta). Kulüp değişince (ekle/çıkar) kendiliğinden yenilenir.
final clubAdminsProvider = FutureProvider.autoDispose.family<List<UserProfile>, String>(
  (ref, clubId) async {
    final club = await ref.watch(clubProvider(clubId).future);
    if (club == null) return const [];
    // Kopya liste: getUsers boş listeyi değiştirilemez (const) döndürüyor, sort hata veriyordu.
    final users = [...await ref.watch(clubRepositoryProvider).getUsers(club.adminUids)];
    // Başkan en üstte
    users.sort((a, b) => a.uid == club.presidentUid ? -1 : (b.uid == club.presidentUid ? 1 : 0));
    return users;
  },
);

/// 10.1: Ekle / Çıkar. ".family": kulüp kimliğine göre.
class ClubAdminsViewModel extends AutoDisposeFamilyAsyncNotifier<void, String> {
  @override
  void build(String clubId) {}

  Future<bool> add(String email) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => ref.read(clubRepositoryProvider).addAdmin(arg, email));
    return !state.hasError;
  }

  Future<bool> remove(String uid) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => ref.read(clubRepositoryProvider).removeAdmin(arg, uid));
    return !state.hasError;
  }
}

final clubAdminsViewModelProvider =
    AsyncNotifierProvider.autoDispose.family<ClubAdminsViewModel, void, String>(
  ClubAdminsViewModel.new,
);

/// Giriş yapan kullanıcının uid'i (kendini çıkaramasın, "sen" etiketi için).
String? get currentUid => FirebaseAuth.instance.currentUser?.uid;
