import 'package:shared_preferences/shared_preferences.dart';

import '../providers/water_provider.dart';
import 'notification_service.dart';

/// Memantau WaterProvider dan memunculkan notifikasi saat target harian
/// tercapai untuk pertama kalinya hari ini.
class GoalWatcher {
  GoalWatcher(this._water);

  final WaterProvider _water;
  String? _uid;
  bool _baselineSet = false;
  bool _wasReached = false;

  void start() => _water.addListener(_onChange);
  void stop() => _water.removeListener(_onChange);

  Future<void> _onChange() async {
    if (_water.isLoading) return;

    final uid = _water.currentUid;
    if (uid == null) {
      _uid = null;
      _baselineSet = false;
      return;
    }
    if (uid != _uid) {
      _uid = uid;
      _baselineSet = false;
    }

    final reached =
        _water.dailyGoalMl > 0 && _water.consumedMl >= _water.dailyGoalMl;

    // Pembacaan pertama hanya menjadi acuan awal, tanpa notifikasi.
    if (!_baselineSet) {
      _baselineSet = true;
      _wasReached = reached;
      return;
    }

    if (reached && !_wasReached) {
      _wasReached = true;
      await _notifyOncePerDay(uid);
    } else if (!reached) {
      _wasReached = false;
    }
  }

  Future<void> _notifyOncePerDay(String uid) async {
    final now = DateTime.now();
    final today =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final key = 'goal_reached_notified_$uid';

    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getString(key) == today) return;
      await prefs.setString(key, today);
    } catch (_) {
      // Kalau penyimpanan gagal, tetap tampilkan notifikasinya.
    }

    await NotificationService.instance.showGoalReached(
      consumedMl: _water.consumedMl,
      goalMl: _water.dailyGoalMl,
    );
  }
}