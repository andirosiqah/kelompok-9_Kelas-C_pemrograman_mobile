import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_model.dart';

class UsernameAlreadyTakenException implements Exception {
  const UsernameAlreadyTakenException();

  @override
  String toString() => 'Username sudah digunakan.';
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
    final cleanUsername = username.trim();
    final normalizedUsername = cleanUsername.toLowerCase();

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
      username: cleanUsername,
    );

    await _db.runTransaction((transaction) async {
      final usernameSnapshot = await transaction.get(usernameRef);

      if (usernameSnapshot.exists) {
        throw const UsernameAlreadyTakenException();
      }

      transaction.set(usernameRef, {
        'uid': uid,
        'usernameLower': normalizedUsername,
        'createdAt': FieldValue.serverTimestamp(),
      });

      transaction.set(
        userRef,
        {
          ...user.toMap(),
          'usernameLower': normalizedUsername,
          'createdAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );

      transaction.set(publicProfileRef, {
        'uid': uid,
        'name': name.trim(),
        'username': cleanUsername,
        'usernameLower': normalizedUsername,
        'dailyGoalMl': defaultDailyGoal,
      });
    });
  }

  // Mengambil profil privat pengguna.
  Future<UserModel?> getUserProfile(String uid) async {
    final snapshot = await _db.collection('users').doc(uid).get();

    if (!snapshot.exists || snapshot.data() == null) {
      return null;
    }

    return UserModel.fromMap(snapshot.data()!);
  }

  
  // Memperbarui username pada ketiga koleksi.
  Future<void> updateUsername({
    required String uid,
    required String newUsername,
  }) async {
    final cleanUsername = newUsername.trim();
    final normalizedUsername = cleanUsername.toLowerCase();

    final usernameRegex = RegExp(r'^[a-zA-Z0-9_]{3,20}$');

    if (!usernameRegex.hasMatch(cleanUsername)) {
      throw Exception(
        'Username harus terdiri dari 3–20 karakter '
        'dan hanya boleh berisi huruf, angka, atau underscore.',
      );
    }

    final userRef = _db.collection('users').doc(uid);
    final publicProfileRef =
        _db.collection('publicProfiles').doc(uid);
    final newUsernameRef =
        _db.collection('usernames').doc(normalizedUsername);

    await _db.runTransaction((transaction) async {
      // Baca semua dokumen terlebih dahulu.
      final userSnapshot = await transaction.get(userRef);
      final publicSnapshot =
          await transaction.get(publicProfileRef);
      final newUsernameSnapshot =
          await transaction.get(newUsernameRef);

      if (!userSnapshot.exists || userSnapshot.data() == null) {
        throw Exception('Profil pengguna tidak ditemukan.');
      }

      final userData = userSnapshot.data()!;

      final oldUsername =
          userData['username']?.toString().trim() ?? '';

      final oldNormalizedUsername = oldUsername.toLowerCase();

      if (oldNormalizedUsername == normalizedUsername) {
        return;
      }

      if (newUsernameSnapshot.exists) {
        throw const UsernameAlreadyTakenException();
      }

      final oldUsernameRef =
          oldNormalizedUsername.isEmpty
              ? null
              : _db.collection('usernames').doc(oldNormalizedUsername);

      final oldUsernameSnapshot = oldUsernameRef == null
          ? null
          : await transaction.get(oldUsernameRef);

      // Perbarui profil privat.
      transaction.update(userRef, {
        'username': cleanUsername,
        'usernameLower': normalizedUsername,
      });

      // Buat atau perbarui profil publik.
      if (publicSnapshot.exists) {
        transaction.update(publicProfileRef, {
          'username': cleanUsername,
          'usernameLower': normalizedUsername,
        });
      } else {
        transaction.set(publicProfileRef, {
          'uid': uid,
          'name': userData['name'] ?? '',
          'username': cleanUsername,
          'usernameLower': normalizedUsername,
          'dailyGoalMl': userData['dailyGoalMl'] ?? 2000,
        });
      }

      // Hapus indeks username lama jika tersedia.
      if (oldUsernameRef != null &&
          oldUsernameSnapshot != null &&
          oldUsernameSnapshot.exists) {
        transaction.delete(oldUsernameRef);
      }

      // Daftarkan username baru.
      transaction.set(newUsernameRef, {
        'uid': uid,
        'usernameLower': normalizedUsername,
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }


  // Memperbarui informasi profil selain username.
  
  // Memperbarui informasi profil selain username.
  Future<void> updateProfile({
    required String uid,
    required Map<String, dynamic> data,
  }) async {
    if (data.containsKey('username')) {
      throw Exception(
        'Gunakan updateUsername() untuk mengubah username.',
      );
    }

    final userRef = _db.collection('users').doc(uid);
    final publicProfileRef =
        _db.collection('publicProfiles').doc(uid);

    await _db.runTransaction((transaction) async {
      final publicSnapshot =
          await transaction.get(publicProfileRef);

      transaction.set(
        userRef,
        data,
        SetOptions(merge: true),
      );

      if (publicSnapshot.exists) {
        transaction.update(publicProfileRef, {
          if (data.containsKey('name')) 'name': data['name'],
          if (data.containsKey('dailyGoalMl'))
            'dailyGoalMl': data['dailyGoalMl'],
        });
      } else {
        // Buat profil publik untuk akun lama.
        transaction.set(publicProfileRef, {
          'uid': uid,
          'name': data['name'] ?? '',
          'username': '',
          'usernameLower': '',
          'dailyGoalMl': data['dailyGoalMl'] ?? 2000,
        });
      }
    });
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

    await _db.collection('publicProfiles').doc(uid).update({
      'dailyGoalMl': goal,
    });
  }
}