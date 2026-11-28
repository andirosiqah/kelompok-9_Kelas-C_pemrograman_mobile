
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/notification_service.dart';
import '../services/reminder_settings_store.dart';

class ReminderSettingsScreen extends StatefulWidget {
  const ReminderSettingsScreen({super.key});

  @override
  State<ReminderSettingsScreen> createState() =>
      _ReminderSettingsScreenState();
}

class _ReminderSettingsScreenState
    extends State<ReminderSettingsScreen> {
  bool _reminderEnabled = false;

  TimeOfDay _startTime = const TimeOfDay(
    hour: 8,
    minute: 0,
  );

  TimeOfDay _endTime = const TimeOfDay(
    hour: 22,
    minute: 0,
  );

  int _interval = 120; // dalam menit

  static const List<int> _presetIntervals = [30, 60, 90, 120, 180, 240];
  
  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final s = await ReminderSettings.load();
    if (!mounted) return;
    setState(() {
      _reminderEnabled = s.enabled;
      _startTime = s.start;
      _endTime = s.end;
      _interval = s.intervalMinutes;
    });
  }

  /// Simpan pengaturan lalu jadwalkan ulang (atau batalkan) pengingat.
  Future<void> _applySettings() async {
    await ReminderSettings(
      enabled: _reminderEnabled,
      start: _startTime,
      end: _endTime,
      intervalMinutes: _interval,
    ).save();

    final notif = NotificationService.instance;
    if (!_reminderEnabled) {
      await notif.cancelReminders();
      return;
    }

    final count = await notif.scheduleDailyReminders(
      start: _startTime,
      end: _endTime,
      intervalMinutes: _interval,
    );
    if (!mounted) return;

        final String message = count < 0
        ? 'Pengingat terjadwal hanya berjalan di Android/iOS.'
        : count == 0
            ? 'Jam selesai harus setelah jam mulai.'
            : '$count pengingat dijadwalkan setiap hari.';
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
    String _intervalLabel(int minutes) {
    if (minutes < 60) return 'Every $minutes minutes';
    final h = minutes ~/ 60;
    final m = minutes % 60;
    if (m == 0) return 'Every $h hour${h > 1 ? 's' : ''}';
    return 'Every $h hr $m min';
  }

  Future<void> _pickCustomInterval() async {
    final controller = TextEditingController(text: '$_interval');
    final result = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Custom interval'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(
            suffixText: 'minutes',
            helperText: 'Between 30 and 720 minutes',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final v = int.tryParse(controller.text.trim());
              if (v != null && v >= 30 && v <= 720) Navigator.pop(ctx, v);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (result == null || !mounted) return;
    setState(() => _interval = result);
    await _applySettings();
  }
  Future<void> _selectTime(bool isStartTime) async {
    final selectedTime = await showTimePicker(
      context: context,
      initialTime: isStartTime ? _startTime : _endTime,
    );

    if (selectedTime != null) {
      setState(() {
        if (isStartTime) {
          _startTime = selectedTime;
        } else {
          _endTime = selectedTime;
        }
      });
      await _applySettings();
    }
  }

  String _formatTime(TimeOfDay time) {
    return time.format(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Water Reminders',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Reminder Toggle
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.notifications_active_outlined,
                    size: 32,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Drink Water Reminder',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkText,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Get reminded to stay hydrated.',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: _reminderEnabled,
                    activeThumbColor: AppColors.primary,
                    onChanged: (value) {
                      setState(() {
                        _reminderEnabled = value;
                      });
                      _applySettings();
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // Schedule
            const Text(
              'Reminder Schedule',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.darkText,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Choose when you want to receive reminders.',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.grey,
              ),
            ),

            const SizedBox(height: 16),

            _buildTimeItem(
              title: 'Start Time',
              time: _formatTime(_startTime),
              onTap: _reminderEnabled
                  ? () => _selectTime(true)
                  : null,
            ),

            _buildTimeItem(
              title: 'End Time',
              time: _formatTime(_endTime),
              onTap: _reminderEnabled
                  ? () => _selectTime(false)
                  : null,
            ),

            const SizedBox(height: 20),

            // Interval
            const Text(
              'Reminder Interval',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.darkText,
              ),
            ),

            const SizedBox(height: 8),

            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: AppColors.grey.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(14),
              ),
              child: DropdownButtonHideUnderline(
                                child: DropdownButton<int>(
                  value: _interval,
                  isExpanded: true,
                  items: [
                    for (final m in ({..._presetIntervals, _interval}.toList()
                      ..sort()))
                      DropdownMenuItem<int>(
                        value: m,
                        child: Text(_intervalLabel(m)),
                      ),
                    const DropdownMenuItem<int>(
                      value: -1,
                      child: Text('Custom...'),
                    ),
                  ],
                  onChanged: _reminderEnabled
                      ? (value) {
                          if (value == null) return;
                          if (value == -1) {
                            _pickCustomInterval();
                            return;
                          }
                          setState(() => _interval = value);
                          _applySettings();
                        }
                      : null,
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Information
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.grey.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline,
                    color: AppColors.primary,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Set a reminder schedule that fits your daily routine. '
                      'Remember to drink water regularly throughout the day.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.grey,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeItem({
    required String title,
    required String time,
    required VoidCallback? onTap,
  }) {
    return Opacity(
      opacity: onTap == null ? 0.5 : 1,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: AppColors.grey.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(14),
        ),
        child: ListTile(
          onTap: onTap,
          leading: const Icon(
            Icons.access_time,
            color: AppColors.primary,
          ),
          title: Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.darkText,
            ),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                time,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right,
                color: AppColors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
