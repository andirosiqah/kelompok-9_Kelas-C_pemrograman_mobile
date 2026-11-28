// lib/services/reminder_settings_store.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Pengaturan pengingat minum yang disimpan di perangkat.
class ReminderSettings {
  final bool enabled;
  final TimeOfDay start;
  final TimeOfDay end;
  final int intervalMinutes;

  const ReminderSettings({
    this.enabled = false,
    this.start = const TimeOfDay(hour: 8, minute: 0),
    this.end = const TimeOfDay(hour: 22, minute: 0),
    this.intervalMinutes = 120,
  });

  static const _kEnabled = 'reminder_enabled';
  static const _kStart = 'reminder_start_min';
  static const _kEnd = 'reminder_end_min';
  static const _kInterval = 'reminder_interval_min';

  static TimeOfDay _fromMinutes(int m) =>
      TimeOfDay(hour: m ~/ 60, minute: m % 60);
  static int _toMinutes(TimeOfDay t) => t.hour * 60 + t.minute;

  static Future<ReminderSettings> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      const d = ReminderSettings();
      return ReminderSettings(
        enabled: p.getBool(_kEnabled) ?? d.enabled,
        start: _fromMinutes(p.getInt(_kStart) ?? _toMinutes(d.start)),
        end: _fromMinutes(p.getInt(_kEnd) ?? _toMinutes(d.end)),
        intervalMinutes: p.getInt(_kInterval) ?? d.intervalMinutes,
      );
    } catch (_) {
      return const ReminderSettings();
    }
  }

  Future<void> save() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setBool(_kEnabled, enabled);
      await p.setInt(_kStart, _toMinutes(start));
      await p.setInt(_kEnd, _toMinutes(end));
      await p.setInt(_kInterval, intervalMinutes);
    } catch (_) {
      // Gagal menyimpan tidak boleh membuat layar crash.
    }
  }
}