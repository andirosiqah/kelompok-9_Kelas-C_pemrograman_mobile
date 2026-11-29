import 'package:cloud_firestore/cloud_firestore.dart';

class WaterIntake {
  final String id;
  final int amountMl;
  final DateTime timestamp;

  const WaterIntake({
    required this.id,
    required this.amountMl,
    required this.timestamp,
  });

  factory WaterIntake.fromFirestore(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    final timestamp = data['timestamp'];

    if (timestamp is! Timestamp) {
      throw const FormatException(
        'Invalid water log timestamp.',
      );
    }

    return WaterIntake(
      id: document.id,
      amountMl: (data['amountMl'] as num).toInt(),
      timestamp: timestamp.toDate(),
    );
  }
}