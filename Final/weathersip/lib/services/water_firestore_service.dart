import 'package:cloud_firestore/cloud_firestore.dart';

class WaterFirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _logs(
    String uid,
  ) {
    return _db
        .collection('users')
        .doc(uid)
        .collection('waterLogs');
  }

  // Menambahkan konsumsi air
  Future<void> addWaterIntake({
    required String uid,
    required int amountMl,
  }) async {
    if (amountMl <= 0) {
      throw ArgumentError('Jumlah air harus lebih dari 0');
    }

    await _logs(uid).add({
      'amountMl': amountMl,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  // Mengambil riwayat secara realtime
  Stream<List<QueryDocumentSnapshot<Map<String, dynamic>>>>
      getWaterLogs(String uid) {
    return _logs(uid)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs);
  }

  // Menghapus catatan
  Future<void> deleteWaterIntake({
    required String uid,
    required String logId,
  }) async {
    await _logs(uid).doc(logId).delete();
  }

  // Mengedit catatan
  Future<void> updateWaterIntake({
    required String uid,
    required String logId,
    required int newAmount,
  }) async {
    if (newAmount <= 0) {
      throw ArgumentError('Jumlah air tidak valid');
    }

    await _logs(uid).doc(logId).update({
      'amountMl': newAmount,
    });
  }
}