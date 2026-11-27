
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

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

  int _interval = 2;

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
                  items: [1, 2, 3, 4].map((hour) {
                    return DropdownMenuItem<int>(
                      value: hour,
                      child: Text('Every $hour hour${hour > 1 ? 's' : ''}'),
                    );
                  }).toList(),
                  onChanged: _reminderEnabled
                      ? (value) {
                          if (value != null) {
                            setState(() {
                              _interval = value;
                            });
                          }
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
