import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// İlgi alanlarını kaydetme sözleşmesi (ekran 4, sonra ekran 9 Profil).
/// ViewModel sadece bunu bilir; arkada Firestore olduğunu bilmez.
abstract class InterestsRepository {
  Future<void> saveInterests(List<String> interests);
}

/// Firestore'lu hali: users/{uid} belgesindeki interests alanını günceller.
class FirestoreInterestsRepository implements InterestsRepository {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  @override
  Future<void> saveInterests(List<String> interests) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw Exception('Önce giriş yapmalısın.');
    // update: belgenin sadece bu alanını değiştirir, ad/e-posta olduğu gibi kalır.
    await _db.collection('users').doc(uid).update({'interests': interests});
  }
}

/// Uygulamanın her yerinde kullanılacak tek InterestsRepository.
final interestsRepositoryProvider = Provider<InterestsRepository>(
  (ref) => FirestoreInterestsRepository(),
);
