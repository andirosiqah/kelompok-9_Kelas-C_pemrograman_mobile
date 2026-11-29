import 'dart:async';

import 'package:flutter/material.dart';

import '../models/water_intake.dart';
import '../services/water_firestore_service.dart';
import '../services/user_service.dart';

class WaterProvider extends ChangeNotifier {
  final WaterFirestoreService _waterService =
      WaterFirestoreService();

  final UserService _userService = UserService();

  List<WaterIntake> _intakes = [];

  int _dailyGoalMl = 2000;

  String? _uid;

  StreamSubscription? _waterSubscription;

  bool _isLoading = false;

  String? _error;

  List<WaterIntake> get intakes =>
      List.unmodifiable(_intakes);

  int get dailyGoalMl => _dailyGoalMl;

  bool get isLoading => _isLoading;

  String? get error => _error;

  String? get currentUid => _uid;

  // TOTAL KONSUMSI HARI INI
  int get consumedMl {
    final now = DateTime.now();

    return _intakes
        .where((intake) =>
            intake.timestamp.year == now.year &&
            intake.timestamp.month == now.month &&
            intake.timestamp.day == now.day)
        .fold(
          0,
          (total, intake) => total + intake.amountMl,
        );
  }

  // SISA TARGET
  int get remainingMl =>
      (dailyGoalMl - consumedMl).clamp(0, dailyGoalMl);

  // PROGRESS
  double get progress {
    if (dailyGoalMl <= 0) return 0;

    return (consumedMl / dailyGoalMl).clamp(0.0, 1.0);
  }

  // ==========================================
  // BIND USER
  // ==========================================

  Future<void> bindUser(String uid) async {
    if (_uid == uid && _waterSubscription != null) {
      return;
    }

    await _waterSubscription?.cancel();
    _waterSubscription = null;

    _uid = uid;
    _isLoading = true;
    _error = null;
    _intakes = [];
    _dailyGoalMl = 2000;

    notifyListeners();

    try {
      // LOAD USER PROFILE
      final profile =
          await _userService.getUserProfile(uid);

      // Stop if the account changed during loading.
      if (_uid != uid) return;

      _dailyGoalMl = profile?.dailyGoalMl ?? 2000;

      // LISTEN TO FIRESTORE WATER LOGS
      _waterSubscription = _waterService
          .getWaterLogs(uid)
          .listen(
        (documents) {
          if (_uid != uid) return;

          _intakes = documents.map((doc) {
            return WaterIntake.fromFirestore(doc);
          }).toList();

          _isLoading = false;
          _error = null;

          notifyListeners();
        },
        onError: (error) {
          if (_uid != uid) return;

          _error = error.toString();
          _isLoading = false;

          notifyListeners();
        },
      );
    } catch (e) {
      if (_uid != uid) return;

      _error = e.toString();
      _isLoading = false;

      notifyListeners();

      rethrow;
    }
  }

  // ==========================================
  // CLEAR USER ON LOGOUT
  // ==========================================

  Future<void> clearUser(String uid) async {
    if (_uid != uid) return;

    _uid = null;

    final subscription = _waterSubscription;
    _waterSubscription = null;

    await subscription?.cancel();

    _intakes = [];
    _dailyGoalMl = 2000;
    _isLoading = false;
    _error = null;

    notifyListeners();
  }

  // ==========================================
  // ADD WATER
  // ==========================================

  Future<void> addWater(int amount) async {
    if (_uid == null) {
      throw StateError(
        'User is not connected. Please log in again.',
      );
    }

    if (amount <= 0) {
      throw ArgumentError(
        'Water amount must be greater than zero.',
      );
    }

    try {
      await _waterService.addWaterIntake(
        uid: _uid!,
        amountMl: amount,
      );
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  // ==========================================
  // UPDATE DAILY GOAL
  // ==========================================

  Future<void> setDailyGoal(int amount) async {
    if (_uid == null) {
      throw StateError('User is not connected.');
    }

    if (amount <= 0) {
      throw ArgumentError('Invalid daily goal.');
    }

    await _userService.updateDailyGoal(
      uid: _uid!,
      goal: amount,
    );

    _dailyGoalMl = amount;
    notifyListeners();
  }

  // ==========================================
  // EDIT WATER RECORD
  // ==========================================

  Future<void> updateWater(
    String id,
    int newAmount,
  ) async {
    if (_uid == null) {
      throw StateError('User is not connected.');
    }

    if (newAmount <= 0) {
      throw ArgumentError('Invalid water amount.');
    }

    await _waterService.updateWaterIntake(
      uid: _uid!,
      logId: id,
      newAmount: newAmount,
    );
  }

  // ==========================================
  // DELETE WATER RECORD
  // ==========================================

  Future<void> removeWater(String id) async {
    if (_uid == null) {
      throw StateError('User is not connected.');
    }

    await _waterService.deleteWaterIntake(
      uid: _uid!,
      logId: id,
    );
  }

  @override
  void dispose() {
    _waterSubscription?.cancel();
    super.dispose();
  }
}