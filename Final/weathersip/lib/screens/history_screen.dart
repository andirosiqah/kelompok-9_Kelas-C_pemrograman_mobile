import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/water_intake.dart';
import '../providers/water_provider.dart';
import '../theme/app_theme.dart';

enum HistoryFilter { day, week, month }

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  HistoryFilter _selectedFilter = HistoryFilter.day;
  DateTime _selectedDate = DateTime.now();

  String _formatDate(DateTime date) {
    const months = [
      'January', 'February', 'March', 'April',
      'May', 'June', 'July', 'August',
      'September', 'October', 'November', 'December'
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _formatTime(DateTime date) {
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');

    return '$hour:$minute';
  }

  bool _isSameDay(DateTime first, DateTime second) {
    return first.year == second.year &&
        first.month == second.month &&
        first.day == second.day;
  }

  List<WaterIntake> _getFilteredRecords(
    List<WaterIntake> records,
  ) {
    final start = _getPeriodStart(_selectedDate);

    final end = _getPeriodEnd(_selectedDate);

    return records.where((record) {
      return !record.timestamp.isBefore(start) &&
          record.timestamp.isBefore(end);
    }).toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }


  int _getTotal(List<WaterIntake> records) {
    return records.fold(
      0,
      (total, record) => total + record.amountMl,
    );
  }


  DateTime _getPeriodStart(DateTime date) {
  final day = DateTime(date.year, date.month, date.day);

  switch (_selectedFilter) {
    case HistoryFilter.day:
      return day;

    case HistoryFilter.week:
      return day.subtract(Duration(days: day.weekday - 1));

    case HistoryFilter.month:
      return DateTime(date.year, date.month, 1);
  }
}

DateTime _getPeriodEnd(DateTime date) {
  final start = _getPeriodStart(date);

  switch (_selectedFilter) {
    case HistoryFilter.day:
      return start.add(const Duration(days: 1));

    case HistoryFilter.week:
      return start.add(const Duration(days: 7));

    case HistoryFilter.month:
      return DateTime(start.year, start.month + 1, 1);
  }
}

bool get _isCurrentPeriod {
  final now = DateTime.now();

  return _getPeriodStart(_selectedDate) ==
      _getPeriodStart(now);
}

void _changePeriod(int direction) {
  setState(() {
    switch (_selectedFilter) {
      case HistoryFilter.day:
        _selectedDate = _selectedDate.add(
          Duration(days: direction),
        );
        break;

      case HistoryFilter.week:
        _selectedDate = _selectedDate.add(
          Duration(days: 7 * direction),
        );
        break;

      case HistoryFilter.month:
        _selectedDate = DateTime(
          _selectedDate.year,
          _selectedDate.month + direction,
          1,
        );
        break;
    }
  });
}

String get _periodLabel {
  final start = _getPeriodStart(_selectedDate);
  final end = _getPeriodEnd(_selectedDate);

  switch (_selectedFilter) {
    case HistoryFilter.day:
      final now = DateTime.now();

      if (_isSameDay(start, now)) {
        return 'Today';
      }

      if (_isSameDay(start, now.subtract(const Duration(days: 1)))) {
        return 'Yesterday';
      }

      return _formatDate(start);

    case HistoryFilter.week:
      final lastDay = end.subtract(const Duration(days: 1));

      return '${start.day} ${_monthName(start.month)} - '
          '${lastDay.day} ${_monthName(lastDay.month)}';

    case HistoryFilter.month:
      return '${_monthName(start.month)} ${start.year}';
  }
}

String _monthName(int month) {
  const months = [
    'January', 'February', 'March', 'April',
    'May', 'June', 'July', 'August',
    'September', 'October', 'November', 'December'
  ];

  return months[month - 1];
}
List<double> _getChartValues(List<WaterIntake> records) {
  late int intervalCount;

  switch (_selectedFilter) {
    case HistoryFilter.day:
      intervalCount = 24;
      break;

    case HistoryFilter.week:
      intervalCount = 7;
      break;

    case HistoryFilter.month:
      intervalCount = DateTime(
        _selectedDate.year,
        _selectedDate.month + 1,
        0,
      ).day;
      break;
  }

  final values = List<double>.filled(intervalCount, 0);

  for (final record in records) {
    int index;

    switch (_selectedFilter) {
      case HistoryFilter.day:
        index = record.timestamp.hour;
        break;

      case HistoryFilter.week:
        index = record.timestamp.weekday - 1;
        break;

      case HistoryFilter.month:
        index = record.timestamp.day - 1;
        break;
    }

    if (index >= 0 && index < intervalCount) {
      values[index] += record.amountMl.toDouble();
    }
  }

  return values;
}


Widget _buildSummaryItem({
  required String title,
  required int amount,
  required IconData icon,
}) {
  return Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(
        color: AppColors.primary.withValues(alpha: 0.06),
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(
                icon,
                color: AppColors.primary,
                size: 20,
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 18),

        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            '$amount ml',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        const SizedBox(height: 5),

        Text(
          'Water consumption',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    ),
  );
}


Widget _buildChart(List<WaterIntake> records) {
  final values = _getChartValues(records);

if (values.every((value) => value == 0)) {
  return Container(
    height: 250,
    width: double.infinity,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: Colors.grey.shade100,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.bar_chart,
          size: 48,
          color: Colors.grey.shade400,
        ),
        const SizedBox(height: 12),
        const Text(
          'No Data Available',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'No water consumption recorded in this period.',
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade500,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}

  final highest = values.fold<double>(
    0,
    (previous, value) =>
        value > previous ? value : previous,
  );

  final maxY = highest == 0
      ? 500.0
      : ((highest / 500).ceil() * 500).toDouble();

  final labels = switch (_selectedFilter) {
    HistoryFilter.day => List.generate(
        24,
        (index) => index % 3 == 0
            ? index.toString().padLeft(2, '0')
            : '',
      ),
    HistoryFilter.week => [
        'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'
      ],
    HistoryFilter.month => List.generate(
        values.length,
        (index) => (index == 0 ||
                (index + 1) % 5 == 0 ||
                index == values.length - 1)
            ? '${index + 1}'
            : '',
      ),
  };

  return SizedBox(
    height: 250,
    child: BarChart(
      BarChartData(
        maxY: maxY,
        minY: 0,
        alignment: BarChartAlignment.spaceAround,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 500,
          getDrawingHorizontalLine: (value) {
            return FlLine(
              color: AppColors.primary.withValues(alpha: 0.08),
              strokeWidth: 1,
            );
          },
        ),
        borderData: FlBorderData(show: false),
        barTouchData: BarTouchData(
          enabled: true,
          touchTooltipData: BarTouchTooltipData(
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              return BarTooltipItem(
                '${rod.toY.toInt()} ml',
                const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  ),
                  );
            },
          ),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 42,
              getTitlesWidget: (value, meta) {
                return Text(
                  value.toInt().toString(),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 10,
                  ),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();

                if (index < 0 || index >= labels.length) {
                  return const SizedBox.shrink();
                }

                if (labels[index].isEmpty) {
                  return const SizedBox.shrink();
                }

                return SideTitleWidget(
                  meta: meta,
                  child: Text(
                    labels[index],
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.grey,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        barGroups: List.generate(
          values.length,
          (index) {
            return BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(
                  toY: values[index],
                  width: _selectedFilter == HistoryFilter.day
                    ? 8
                    : 14,
                  color: AppColors.primary,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(8),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    final water = context.watch<WaterProvider>();

    final allRecords = water.intakes.toList();
    final records = _getFilteredRecords(allRecords);

    final totalConsumption = _getTotal(records);


    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Water History',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: allRecords.isEmpty
            ? _buildEmptyState()
            : ListView(
                padding: const EdgeInsets.all(20),
                children: [
                 // PERIOD SELECTOR
// PERIOD SELECTOR
Container(
  padding: const EdgeInsets.all(5),
  decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(18),
    border: Border.all(
      color: AppColors.primary.withValues(alpha: 0.06),
    ),
  ),
  child: Row(
    children: [
      _buildFilterButton('DAY', HistoryFilter.day),
      _buildFilterButton('WEEK', HistoryFilter.week),
      _buildFilterButton('MONTH', HistoryFilter.month),
    ],
  ),
),

const SizedBox(height: 12),


 // DATE NAVIGATION
Container(
  padding: const EdgeInsets.symmetric(
    horizontal: 10,
    vertical: 8,
  ),
  decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(18),
    border: Border.all(
      color: AppColors.primary.withValues(alpha: 0.06),
    ),
  ),
  child: Row(
    children: [
      IconButton(
        onPressed: () => _changePeriod(-1),
        style: IconButton.styleFrom(
          backgroundColor: AppColors.background,
          foregroundColor: AppColors.primary,
          shape: const CircleBorder(),
        ),
        icon: const Icon(Icons.chevron_left_rounded),
      ),

      Expanded(
        child: Column(
          children: [
            Text(
              _periodLabel,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 3),
            Text(
              switch (_selectedFilter) {
                HistoryFilter.day => 'Daily Overview',
                HistoryFilter.week => 'Weekly Overview',
                HistoryFilter.month => 'Monthly Overview',
              },
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),

      IconButton(
        onPressed: _isCurrentPeriod
            ? null
            : () => _changePeriod(1),
        style: IconButton.styleFrom(
          backgroundColor: AppColors.background,
          foregroundColor: AppColors.primary,
          disabledBackgroundColor: Colors.grey.shade100,
          disabledForegroundColor: AppColors.grey,
          shape: const CircleBorder(),
        ),
        icon: const Icon(Icons.chevron_right_rounded),
      ),
    ],
  ),
),


const SizedBox(height: 22),

                  // SUMMARY CARD

// SUMMARY CARD
Row(
  children: [
    Expanded(
      child: _buildSummaryItem(
        title: 'Total',
        amount: totalConsumption,
        icon: Icons.water_drop,
      ),
    ),

    if (_selectedFilter == HistoryFilter.day &&
      records.isNotEmpty) ...[
      const SizedBox(width: 14),
      Expanded(
        child: _buildSummaryItem(
          title: 'Goal',
          amount: water.dailyGoalMl,
          icon: Icons.flag_outlined,
        ),
      ),
    ],
  ],
),

const SizedBox(height: 22),


_buildChart(records),

const SizedBox(height:28),

_buildConsumptionRecords(records),
                ],
            ),
      ),
    );
  }

  Widget _buildFilterButton(
  String label,
  HistoryFilter filter,
) {
  final isSelected = _selectedFilter == filter;

  return Expanded(
    child: GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = filter;
          _selectedDate = DateTime.now();
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary
              : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isSelected
                ? Colors.white
                : AppColors.grey,
            fontWeight: isSelected
                ? FontWeight.bold
                : FontWeight.w500,
            fontSize: 13,
          ),
        ),
      ),
    ),
  );
}

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.water_drop_outlined,
              size: 75,
              color: AppColors.primary.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 18),
            const Text(
              'No Water Records Yet',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: AppColors.darkText,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Start tracking your water intake '
              'to see your history here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.grey,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoFilteredRecords() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 35),
      child: Column(
        children: [
          Icon(
            Icons.history,
            size: 55,
            color: AppColors.primary.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 12),
          const Text(
            'No Records in This Period',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.darkText,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Try selecting another filter.',
            style: TextStyle(color: AppColors.grey),
          ),
        ],
      ),
    );
  }


Widget _buildConsumptionRecords(List<WaterIntake> records) {
  if (records.isEmpty) {
    return _buildNoFilteredRecords();
  }

  final groupedRecords = <String, List<WaterIntake>>{};

  for (final record in records) {
    final date = DateTime(
      record.timestamp.year,
      record.timestamp.month,
      record.timestamp.day,
    );

    final key = '${date.year}-${date.month}-${date.day}';

    groupedRecords.putIfAbsent(key, () => []);
    groupedRecords[key]!.add(record);
  }

  final sortedDates = groupedRecords.keys.toList()
    ..sort((a, b) => b.compareTo(a));

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Expanded(
            child: Text(
              'Consumption Records',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 11,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: AppColors.secondary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${records.length} records',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),

      ...sortedDates.map((dateKey) {
        final dateRecords = groupedRecords[dateKey]!;
        final date = dateRecords.first.timestamp;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(
                top: 14,
                bottom: 10,
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.calendar_today_rounded,
                    size: 15,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _formatDate(date),
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            ...dateRecords.map((record) {
              
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.06),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.water_drop_rounded,
                      color: AppColors.primary,
                      size: 23,
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${record.amountMl} ml',
                            style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _formatTime(record.timestamp),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),

                  IconButton(
                    tooltip: 'Edit record',
                    icon: const Icon(
                      Icons.edit_outlined,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    onPressed: () {
                      _showEditDialog(record);
                    },
                  ),

                  IconButton(
                    tooltip: 'Delete record',
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: Colors.redAccent,
                      size: 20,
                    ),
                    onPressed: () {
                      _showDeleteConfirmation(record.id);
                    },
                  
                ),
              ],
            ),
          );

            }),
          ],
        );
      }),
    ],
  );
}


  
Future<void> _showEditDialog(WaterIntake record) async {
  final controller = TextEditingController(
    text: record.amountMl.toString(),
  );

  try {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        bool isSaving = false;

        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: const Text('Edit Water Record'),
              content: TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Water amount',
                  suffixText: 'ml',
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: isSaving
                      ? null
                      : () async {
                          final amount =
                              int.tryParse(controller.text);

                          if (amount == null || amount <= 0) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Please enter a valid amount.',
                                ),
                              ),
                            );
                            return;
                          }

                          setDialogState(() {
                            isSaving = true;
                          });

                          final waterProvider =
                              context.read<WaterProvider>();

                          try {
                            await waterProvider.updateWater(
                              record.id,
                              amount,
                            );

                            if (!mounted) return;

                            if (dialogContext.mounted) {
                              Navigator.pop(dialogContext);
                            }

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Record updated successfully!',
                                ),
                              ),
                            );
                          } catch (e) {
                            if (!mounted) return;

                            if (dialogContext.mounted) {
                              setDialogState(() {
                                isSaving = false;
                              });
                            }

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Failed to update record: $e',
                                ),
                              ),
                            );
                          }
                        },
                  child: isSaving
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  } finally {
    controller.dispose();
  }
}


  Future<void> _showDeleteConfirmation(String recordId) async {
    final waterProvider = context.read<WaterProvider>();
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Record?'),
          content: const Text(
            'Are you sure you want to delete this water record?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true) return;

    try {
      await waterProvider.removeWater(recordId);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Record deleted successfully!'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to delete record: $e'),
        ),
        );
    }
  }
}
