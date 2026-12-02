import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

enum FriendStatus {
  none,
  following,
  followsYou,
  friends,
}

class FriendsService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _myUid {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User is not logged in.');
    }

    return user.uid;
  }

  // =====================================
  // SEARCH USERS BY USERNAME
  // =====================================

  
  Stream<List<Map<String, dynamic>>> searchUsers(
    String keyword,
  ) {
    final query = keyword.trim().toLowerCase();

    if (query.isEmpty) {
      return Stream<List<Map<String, dynamic>>>.value([])
          .asBroadcastStream();
    }

    return _db
        .collection('publicProfiles')
        .orderBy('usernameLower')
        .startAt([query])
        .endAt(['$query\uf8ff'])
        .limit(20)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => doc.data())
              .where((user) => user['uid'] != _myUid)
              .toList();
        })
        .asBroadcastStream();
  }


  // =====================================
  // CHECK FOLLOW STATUS
  // =====================================

  Future<FriendStatus> getFriendStatus(
    String targetUid,
  ) async {
    final myUid = _myUid;

    // Memeriksa apakah saya mengikuti pengguna tersebut.
    final following = await _db
        .collection('users')
        .doc(myUid)
        .collection('following')
        .doc(targetUid)
        .get();

    // Memeriksa apakah pengguna tersebut mengikuti saya.
    // Membaca followers milik sendiri agar sesuai Rules.
    final followsYou = await _db
        .collection('users')
        .doc(myUid)
        .collection('followers')
        .doc(targetUid)
        .get();

    if (following.exists && followsYou.exists) {
      return FriendStatus.friends;
    }

    if (following.exists) {
      return FriendStatus.following;
    }

    if (followsYou.exists) {
      return FriendStatus.followsYou;
    }

    return FriendStatus.none;
  }

  // =====================================
  // FOLLOW USER
  // =====================================

  Future<void> followUser(String targetUid) async {
    final myUid = _myUid;

    if (targetUid == myUid) {
      throw Exception('You cannot follow yourself.');
    }

    final batch = _db.batch();

    // Dokumen following milik saya.
    final followingRef = _db
        .collection('users')
        .doc(myUid)
        .collection('following')
        .doc(targetUid);

    // Dokumen followers milik teman.
    final followerRef = _db
        .collection('users')
        .doc(targetUid)
        .collection('followers')
        .doc(myUid);

    // Data following:
    // uid harus berisi UID pengguna yang diikuti.
    final followingData = {
      'uid': targetUid,
      'createdAt': FieldValue.serverTimestamp(),
    };

    // Data followers:
    // uid harus berisi UID pengguna yang mengikuti.
    final followerData = {
      'uid': myUid,
      'createdAt': FieldValue.serverTimestamp(),
    };

    batch.set(followingRef, followingData);
    batch.set(followerRef, followerData);

    await batch.commit();
  }
  Future<void> nudgeFriend(String friendUid) async {
  final myUid = _myUid;
  await _db.collection('nudges').doc('${myUid}_$friendUid').set({
    'fromUid': myUid,
    'toUid': friendUid,
    'status': 'pending',
    'createdAt': FieldValue.serverTimestamp(),
  });
}

Future<DateTime?> lastNudgeAt(String friendUid) async {
  final doc = await _db.collection('nudges').doc('${_myUid}_$friendUid').get();
  return (doc.data()?['createdAt'] as Timestamp?)?.toDate();
}

  // =====================================
  // UNFOLLOW USER
  // =====================================

  Future<void> unfollowUser(String targetUid) async {
    final myUid = _myUid;

    final batch = _db.batch();

    // Menghapus following milik saya.
    batch.delete(
      _db
          .collection('users')
          .doc(myUid)
          .collection('following')
          .doc(targetUid),
    );

    // Menghapus followers milik teman.
    batch.delete(
      _db
          .collection('users')
          .doc(targetUid)
          .collection('followers')
          .doc(myUid),
    );

    await batch.commit();
  }

  // =====================================
  // GET MY MUTUAL FRIENDS
  // =====================================

  Stream<List<Map<String, dynamic>>> getMyFriends() {
    final myUid = _myUid;

    final followingRef = _db
        .collection('users')
        .doc(myUid)
        .collection('following');

    final followersRef = _db
        .collection('users')
        .doc(myUid)
        .collection('followers');

    // Mendengarkan perubahan following dan followers
    // milik pengguna yang sedang login.
    return Stream.multi((controller) {
      bool isUpdating = false;
      bool hasPendingUpdate = false;

      Future<void> emitFriends() async {
        if (isUpdating) {
          hasPendingUpdate = true;
          return;
        }

        isUpdating = true;

        try {
          do {
            hasPendingUpdate = false;

            // Mengambil daftar following dan followers sendiri.
            final followingSnapshot =
                await followingRef.get();

            final followersSnapshot =
                await followersRef.get();

            final followerIds = followersSnapshot.docs
                .map((doc) => doc.id)
                .toSet();

            final friends = <Map<String, dynamic>>[];

            // Teman harus ada pada kedua daftar.
            for (final doc in followingSnapshot.docs) {
              final targetUid = doc.id;

              if (!followerIds.contains(targetUid)) {
                continue;
              }

              // Mengambil profil publik teman.
              final profileSnapshot = await _db
                  .collection('publicProfiles')
                  .doc(targetUid)
                  .get();

              if (profileSnapshot.exists) {
                friends.add(profileSnapshot.data()!);
              }
            }

            controller.add(friends);
          } while (hasPendingUpdate);
        } catch (e, stackTrace) {
          controller.addError(e, stackTrace);
        } finally {
          isUpdating = false;

          // Memproses ulang jika ada perubahan
          // selama pengambilan data berlangsung.
          if (hasPendingUpdate) {
            emitFriends();
          }
        }
      }

      final followingSubscription =
          followingRef.snapshots().listen(
        (_) => emitFriends(),
        onError: controller.addError,
      );

      final followersSubscription =
          followersRef.snapshots().listen(
        (_) => emitFriends(),
        onError: controller.addError,
      );

      // Memuat data awal.
      emitFriends();

      // Menghentikan listener ketika stream tidak digunakan.
      controller.onCancel = () {
        followingSubscription.cancel();
        followersSubscription.cancel();
      };
    });
  }

  // =====================================
  // GET FRIEND PROFILE
  // =====================================

  Stream<DocumentSnapshot<Map<String, dynamic>>>
      getFriendProfile(String friendUid) {
    return _db
        .collection('publicProfiles')
        .doc(friendUid)
        .snapshots();
  }

  // =====================================
  // GET FRIEND WATER LOGS
  // =====================================

  Stream<List<QueryDocumentSnapshot<Map<String, dynamic>>>>
      getFriendWaterLogs(String friendUid) {
    return _db
        .collection('users')
        .doc(friendUid)
        .collection('waterLogs')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs);
  }
}