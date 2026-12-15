import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../models/club.dart';
import '../../../models/club_code.dart';
import '../../../models/event.dart';
import '../../../models/user_profile.dart';
import 'club_repository.dart';

/// ClubRepository'nin Firestore'lu hali (Nisa).
class FirestoreClubRepository implements ClubRepository {
  FirestoreClubRepository({FirebaseFirestore? db, FirebaseAuth? auth})
      : _db = db ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  String get _uid {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw const ClubFailure('Önce giriş yapmalısın.');
    return uid;
  }

  DocumentReference<Map<String, dynamic>> _club(String id) => _db.collection('clubs').doc(id);
  DocumentReference<Map<String, dynamic>> _user(String uid) => _db.collection('users').doc(uid);

  /// Kodu okuyup kurallara göre kontrol eder (kullanmaz). Hata varsa ClubFailure fırlatır.
  ClubCode _validCode(DocumentSnapshot<Map<String, dynamic>> snap) {
    if (!snap.exists) throw const ClubFailure('Bu kod geçersiz. Harfleri kontrol et.');
    final code = ClubCode.fromJson(snap.id, snap.data()!);
    if (code.isUsed) throw const ClubFailure('Bu kod daha önce kullanılmış.');
    if (DateTime.now().isAfter(code.expiresAt)) {
      throw const ClubFailure('Bu kodun süresi dolmuş. SKS\'den yeni kod iste.');
    }
    return code;
  }

  @override
  Future<Club> checkCode(String code) async {
    final snap = await _db.collection('clubCodes').doc(code.trim().toUpperCase()).get();
    final valid = _validCode(snap);
    final club = await _club(valid.clubId).get();
    if (!club.exists) throw const ClubFailure('Bu kodun kulübü bulunamadı.');
    return Club.fromJson(club.id, club.data()!);
  }

  @override
  Future<Club> activateWithCode(String code) {
    final uid = _uid;
    final codeRef = _db.collection('clubCodes').doc(code.trim().toUpperCase());

    // Transaction: kodu okuma, kullanılmış işaretleme ve yetkili ekleme ya hep birlikte
    // olur ya hiç olmaz. Aynı kodu iki kişi aynı anda kullanamaz.
    return _db.runTransaction((tx) async {
      final valid = _validCode(await tx.get(codeRef));
      final clubRef = _club(valid.clubId);
      final clubSnap = await tx.get(clubRef);
      if (!clubSnap.exists) throw const ClubFailure('Bu kodun kulübü bulunamadı.');
      final club = Club.fromJson(clubSnap.id, clubSnap.data()!);

      if (club.adminUids.contains(uid)) {
        throw const ClubFailure('Zaten bu kulübün yetkilisisin.');
      }
      if (!club.canAddAdmin) {
        throw const ClubFailure('Bu kulübün zaten ${Club.maxAdmins} yetkilisi var.');
      }

      tx.update(codeRef, {'isUsed': true});
      tx.update(clubRef, {
        'adminUids': FieldValue.arrayUnion([uid]),
        // Güvenlik kuralı bu kodun aynı anda "kullanıldı" yapıldığını kontrol eder.
        'lastCode': codeRef.id,
        // Kulübün hiç yetkilisi yoksa kodu kullanan kişi başkan olur.
        if (club.adminUids.isEmpty) 'presidentUid': uid,
      });
      tx.update(_user(uid), {'adminClubId': club.id});

      return Club(
        id: club.id,
        name: club.name,
        isVerified: club.isVerified,
        presidentUid: club.adminUids.isEmpty ? uid : club.presidentUid,
        adminUids: [...club.adminUids, uid],
      );
    });
  }

  @override
  Future<void> addAdmin(String clubId, String email) async {
    // E-postayla kullanıcıyı bul (kayıtta yazıldığı gibi aranır).
    final found = await _db
        .collection('users')
        .where('email', isEqualTo: email.trim())
        .limit(1)
        .get();
    if (found.docs.isEmpty) {
      throw const ClubFailure('Bu e-postayla kayıtlı kullanıcı yok. Önce uygulamaya kayıt olmalı.');
    }
    final target = UserProfile.fromJson(found.docs.first.id, found.docs.first.data());

    await _db.runTransaction((tx) async {
      final clubSnap = await tx.get(_club(clubId));
      final club = Club.fromJson(clubSnap.id, clubSnap.data()!);

      if (club.adminUids.contains(target.uid)) {
        throw const ClubFailure('Bu kişi zaten yetkili.');
      }
      if (!club.canAddAdmin) {
        throw const ClubFailure('En fazla ${Club.maxAdmins} yetkili olabilir.');
      }
      if (target.adminClubId != null && target.adminClubId != clubId) {
        throw const ClubFailure('Bu kişi başka bir kulübün yetkilisi.');
      }

      tx.update(_club(clubId), {'adminUids': FieldValue.arrayUnion([target.uid])});
      tx.update(_user(target.uid), {'adminClubId': clubId});
    });
  }

  @override
  Future<void> removeAdmin(String clubId, String uid) async {
    final batch = _db.batch(); // ikisi birlikte: kulüpten çıkar + kullanıcıdan kulübü sil
    batch.update(_club(clubId), {'adminUids': FieldValue.arrayRemove([uid])});
    batch.update(_user(uid), {'adminClubId': null});
    await batch.commit();
  }

  @override
  Stream<Club?> watchClub(String clubId) {
    return _club(clubId).snapshots().map(
          (doc) => doc.exists ? Club.fromJson(doc.id, doc.data()!) : null,
        );
  }

  @override
  Stream<List<Event>> watchClubEvents(String clubId) {
    // Sadece clubId'ye göre süzüyoruz; sıralamayı telefonda yapıyoruz.
    // (where + orderBy birlikte Firestore'da ayrıca "index" oluşturmayı gerektirirdi.)
    return _db
        .collection('events')
        .where('clubId', isEqualTo: clubId)
        .snapshots()
        .map((snap) {
      final list = snap.docs.map((d) => Event.fromJson(d.id, d.data())).toList();
      list.sort((a, b) => a.startTime.compareTo(b.startTime));
      return list;
    });
  }

  @override
  Future<List<UserProfile>> getUsers(List<String> uids) async {
    if (uids.isEmpty) return const [];
    // whereIn en fazla 30 değer alır; bizde en fazla 3 yetkili var.
    final snap = await _db
        .collection('users')
        .where(FieldPath.documentId, whereIn: uids)
        .get();
    return snap.docs.map((d) => UserProfile.fromJson(d.id, d.data())).toList();
  }

  @override
  Future<int> countInterestedStudents(List<String> tags) async {
    if (tags.isEmpty) return 0;
    // count(): belgeleri indirmeden sadece sayıyı getirir (tek okuma kadar ucuz).
    final snap = await _db
        .collection('users')
        .where('interests', arrayContainsAny: tags)
        .count()
        .get();
    return snap.count ?? 0;
  }
}
