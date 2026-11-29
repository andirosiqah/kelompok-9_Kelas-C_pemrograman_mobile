import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_model.dart';

class UsernameAlreadyTakenException implements Exception {
  const UsernameAlreadyTakenException();

  @override
  String toString() {
    return 'Username sudah digunakan.';
  }
}

class UserService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Membuat profil pengguna dan mendaftarkan username unik.
  Future<void> createUserProfile({
    required String uid,
    required String name,
    required String email,
    required String username,
  }) async {
    final normalizedUsername = username.trim().toLowerCase();

    final userRef = _db.collection('users').doc(uid);

    final usernameRef =
        _db.collection('usernames').doc(normalizedUsername);

    final publicProfileRef =
        _db.collection('publicProfiles').doc(uid);

    const defaultDailyGoal = 2000;

    final user = UserModel(
      uid: uid,
      name: name.trim(),
      email: email.trim(),
      username: username.trim(),
    );

    await _db.runTransaction((transaction) async {
      // Memeriksa apakah username sudah digunakan.
      final usernameSnapshot = await transaction.get(usernameRef);

      if (usernameSnapshot.exists) {
        throw const UsernameAlreadyTakenException();
      }

      // Menyimpan username ke registry.
      transaction.set(usernameRef, {
        'uid': uid,
        'usernameLower': normalizedUsername,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Menyimpan profil privat pengguna.
      transaction.set(userRef, {
        ...user.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      // Menyimpan profil publik untuk pencarian teman.
      transaction.set(publicProfileRef, {
        'uid': uid,
        'name': name.trim(),
        'username': username.trim(),
        'usernameLower': normalizedUsername,
        'dailyGoalMl': defaultDailyGoal,
      });
    });
  }

  // Mengambil profil privat pengguna.
  Future<UserModel?> getUserProfile(String uid) async {
    final snapshot =
        await _db.collection('users').doc(uid).get();

    if (!snapshot.exists || snapshot.data() == null) {
      return null;
    }

    return UserModel.fromMap(snapshot.data()!);
  }

  // Memperbarui profil privat pengguna.
  Future<void> updateProfile({
    required String uid,
    required Map<String, dynamic> data,
  }) async {
    await _db.collection('users').doc(uid).set(
      data,
      SetOptions(merge: true),
    );
  }

  // Mengubah target konsumsi air harian.
  Future<void> updateDailyGoal({
    required String uid,
    required int goal,
  }) async {
    if (goal <= 0) {
      throw ArgumentError('Goal harus lebih dari 0');
    }

    await _db.collection('users').doc(uid).update({
      'dailyGoalMl': goal,
    });

    // Menyinkronkan target pada profil publik.
    await _db.collection('publicProfiles').doc(uid).update({
      'dailyGoalMl': goal,
    });
  }
}