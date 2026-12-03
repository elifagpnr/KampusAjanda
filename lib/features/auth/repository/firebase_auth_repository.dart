import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../models/user_profile.dart';
import 'auth_repository.dart';

/// Kullanıcıya gösterilecek Türkçe hata. Ekranlar sadece [message]'ı gösterir.
class AuthFailure implements Exception {
  const AuthFailure(this.message);
  final String message;

  @override
  String toString() => message;
}

/// AuthRepository'nin Firebase Auth + Firestore ile çalışan hali (Elif).
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({FirebaseAuth? auth, FirebaseFirestore? db})
      : _auth = auth ?? FirebaseAuth.instance,
        _db = db ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _db.collection('users').doc(uid);

  @override
  Future<UserProfile> register(String name, String email, String password) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = cred.user!;
      await user.updateDisplayName(name.trim());

      // Herkes öğrenci olarak başlar; ilgi alanları ekran 4'te doldurulur,
      // hatırlatma varsayılanı 1 gün (1440 dk).
      final profile = UserProfile(
        uid: user.uid,
        name: name.trim(),
        email: email.trim(),
        interests: const [],
      );
      await _userDoc(user.uid).set(profile.toJson());
      return profile;
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_message(e.code));
    }
  }

  @override
  Future<UserProfile> login(String email, String password) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final uid = cred.user!.uid;
      final doc = await _userDoc(uid).get();
      if (doc.exists) return UserProfile.fromJson(uid, doc.data()!);

      // Belgesi olmayan eski bir hesapsa (ör. konsoldan açılan test hesabı) oluştur.
      final profile = UserProfile(
        uid: uid,
        name: cred.user!.displayName ?? '',
        email: email.trim(),
        interests: const [],
      );
      await _userDoc(uid).set(profile.toJson());
      return profile;
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_message(e.code));
    }
  }

  @override
  Future<void> logout() => _auth.signOut();

  /// "Şifremi unuttum": şifre sıfırlama e-postası gönderir.
  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_message(e.code));
    }
  }

  /// Firebase hata kodları → Türkçe mesaj.
  String _message(String code) => switch (code) {
        'invalid-credential' || 'wrong-password' || 'user-not-found' =>
          'E-posta veya şifre hatalı.',
        'email-already-in-use' => 'Bu e-posta ile zaten bir hesap var. Giriş yapmayı dene.',
        'invalid-email' => 'Geçerli bir e-posta adresi gir.',
        'weak-password' => 'Şifre en az 8 karakter olmalı.',
        'network-request-failed' => 'İnternet bağlantını kontrol et.',
        'too-many-requests' => 'Çok fazla deneme yaptın. Biraz sonra tekrar dene.',
        _ => 'Bir sorun oluştu ($code). Tekrar dene.',
      };
}
