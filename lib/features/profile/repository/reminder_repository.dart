import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Hatırlatma süresini kaydetme sözleşmesi (ekran 9 Profil).
/// ViewModel sadece bunu bilir; arkada Firestore olduğunu bilmez.
abstract class ReminderRepository {
  Future<void> saveReminderMinutes(int minutes);
}

/// Firestore'lu hali: users/{uid} belgesindeki reminderMinutes alanını günceller.
class FirestoreReminderRepository implements ReminderRepository {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  @override
  Future<void> saveReminderMinutes(int minutes) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw Exception('Önce giriş yapmalısın.');
    // update: sadece bu alan değişir, ad/e-posta/ilgi alanları olduğu gibi kalır.
    await _db.collection('users').doc(uid).update({'reminderMinutes': minutes});
  }
}

final reminderRepositoryProvider = Provider<ReminderRepository>(
  (ref) => FirestoreReminderRepository(),
);
