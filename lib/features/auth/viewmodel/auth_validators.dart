/// Form kuralları (ekran 2-3). Hata yoksa null döner; TextFormField'ın
/// validator'ı bu şekilde çalışır.
class AuthValidators {
  AuthValidators._();

  static const schoolDomain = '@std.yildiz.edu.tr';

  static String? email(String? v) {
    final s = (v ?? '').trim().toLowerCase();
    if (s.isEmpty) return 'Okul e-postanı gir.';
    if (!s.endsWith(schoolDomain)) return 'Sadece $schoolDomain adresleri kabul edilir.';
    if (s.length <= schoolDomain.length) return 'E-posta adresi eksik.';
    return null;
  }

  static String? password(String? v) {
    if ((v ?? '').isEmpty) return 'Şifreni gir.';
    if (v!.length < 8) return 'Şifre en az 8 karakter olmalı.';
    return null;
  }

  static String? name(String? v) {
    final s = (v ?? '').trim();
    if (s.isEmpty) return 'Adını ve soyadını gir.';
    if (!s.contains(' ')) return 'Ad ve soyad arasında boşluk olmalı.';
    return null;
  }
}
