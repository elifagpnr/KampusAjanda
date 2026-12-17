import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Şu an giriş yapmış kullanıcının uid'si; giriş yoksa null (Nisa).
///
/// Firestore'dan kullanıcıya özel veri okuyan provider'lar bunu izler:
/// - Giriş yapılınca kendiliğinden yeni kullanıcı için baştan okur.
/// - Çıkış yapılınca Firestore'a hiç sormaz, boş döner.
/// Böylece güvenlik kuralları ("giriş yapmayan okuyamaz") yüzünden
/// çıkış sırasında "izin yok" hatası alıp o hatada takılı kalmazlar.
final currentUidProvider = StreamProvider<String?>(
  (ref) => FirebaseAuth.instance.authStateChanges().map((user) => user?.uid).distinct(),
);

/// Kısayol: giriş durumu henüz bilinmiyor mu (uygulama yeni açıldı)?
/// Bu durumda provider'lar boş liste yerine "yükleniyor"da beklemeli.
extension AuthWaiting on AsyncValue<String?> {
  bool get isWaiting => !hasValue && !hasError;
}
