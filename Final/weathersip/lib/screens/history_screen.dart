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

  // ==========================================
  // DATE FORMATTING
  // ==========================================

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

  String _monthName(int month) {
    const months = [
      'January', 'February', 'March', 'April',
      'May', 'June', 'July', 'August',
      'September', 'October', 'November', 'December'
    ];

    return months[month - 1];
  }

  bool _isSameDay(DateTime first, DateTime second) {
    return first.year == second.year &&
        first.month == second.month &&
        first.day == second.day;
  }

  // ==========================================
  // FILTER PERIOD
  // ==========================================

  DateTime _getPeriodStart(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);

    switch (_selectedFilter) {
      case HistoryFilter.day:
        return day;

      case HistoryFilter.week:
        return day.subtract(
          Duration(days: day.weekday - 1),
        );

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

        if (_isSameDay(
          start,
          now.subtract(const Duration(days: 1)),
        )) {
          return 'Yesterday';
        }

        return _formatDate(start);

      case HistoryFilter.week:
        final lastDay = end.subtract(
          const Duration(days: 1),
        );

        return '${start.day} ${_monthName(start.month)} - '
            '${lastDay.day} ${_monthName(lastDay.month)}';

      case HistoryFilter.month:
        return '${_monthName(start.month)} ${start.year}';
    }
  }

  // ==========================================
  // FILTER RECORDS
  // ==========================================

  List<WaterIntake> _getFilteredRecords(
    List<WaterIntake> records,
  ) {
    final start = _getPeriodStart(_selectedDate);
    final end = _getPeriodEnd(_selectedDate);

    return records.where((record) {
      return !record.timestamp.isBefore(start) &&
          record.timestamp.isBefore(end);
    }).toList()
      ..sort(
        (a, b) => b.timestamp.compareTo(a.timestamp),
      );
  }

  int _getTotal(List<WaterIntake> records) {
    return records.fold(
      0,
      (total, record) => total + record.amountMl,
    );
  }

  // ==========================================
  // CHART VALUES
  // ==========================================

  List<double> _getChartValues(
    List<WaterIntake> records,
  ) {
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

  // ==========================================
  // SUMMARY ITEM
  // ==========================================

  Widget _buildSummaryItem({
    required String title,
    required int amount,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            '$amount ml',
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: AppColors.darkText,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Water consumption',
            style: TextStyle(
              fontSize: 11,
              color: AppColors.grey,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // CONSUMPTION CHART
  // ==========================================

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
          'Mon', 'Tue', 'Wed', 'Thu',
          'Fri', 'Sat', 'Sun'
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
          ),
          borderData: FlBorderData(show: false),
          barTouchData: BarTouchData(
            enabled: true,
            touchTooltipData: BarTouchTooltipData(
              getTooltipItem: (
                group,
                groupIndex,
                rod,
                rodIndex,
              ) {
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
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 30,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();

                  if (index < 0 ||
                      index >= labels.length ||
                      labels[index].isEmpty) {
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
                      top: Radius.circular(5),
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

  // ==========================================
  // BUILD SCREEN
  // ==========================================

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
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: water.isLoading && allRecords.isEmpty
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : water.error != null && allRecords.isEmpty
                ? _buildErrorState(water.error!)
                : allRecords.isEmpty
                    ? _buildEmptyState()
                    : ListView(
                        padding: const EdgeInsets.all(20),
                        children: [
                          Row(
                            children: [
                              _buildFilterButton(
                                'DAY',
                                HistoryFilter.day,
                              ),
                              const SizedBox(width: 12),
                              _buildFilterButton(
                                'WEEK',
                                HistoryFilter.week,
                              ),
                              const SizedBox(width: 12),
                              _buildFilterButton(
                                'MONTH',
                                HistoryFilter.month,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // DATE NAVIGATION
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              IconButton(
                                onPressed: () =>
                                    _changePeriod(-1),
                                icon: const Icon(
                                  Icons.arrow_left,
                                  size: 32,
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  _periodLabel,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.darkText,
                                  ),
                                ),
                              ),
                              IconButton(
                                onPressed: _isCurrentPeriod
                                    ? null
                                    : () => _changePeriod(1),
                                icon: const Icon(
                                  Icons.arrow_right,
                                  size: 32,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 22),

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
                              if (_selectedFilter ==
                                  HistoryFilter.day) ...[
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

                          // CHART
                          _buildChart(records),
                          const SizedBox(height: 28),

                          // CONSUMPTION RECORDS
                          _buildConsumptionRecords(records),
                        ],
                      ),
      ),
    );
  }

  // ==========================================
  // FILTER BUTTON
  // ==========================================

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
        child: Container(
          padding: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: isSelected
                    ? AppColors.darkText
                    : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected
                  ? AppColors.darkText
                  : AppColors.grey,
              fontWeight: isSelected
                  ? FontWeight.bold
                  : FontWeight.normal,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================
  // EMPTY STATE
  // ==========================================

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

  // ==========================================
  // ERROR STATE
  // ==========================================

  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              color: Colors.red,
              size: 55,
            ),
            const SizedBox(height: 12),
            const Text(
              'Failed to Load History',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // NO FILTERED RECORDS
  // ==========================================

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
            style: TextStyle(
              color: AppColors.grey,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // CONSUMPTION RECORDS
  // ==========================================

  Widget _buildConsumptionRecords(
    List<WaterIntake> records,
  ) {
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
        const Text(
          'Consumption Records',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.darkText,
          ),
        ),
        const SizedBox(height: 14),
        ...sortedDates.map((dateKey) {
          final dateRecords = groupedRecords[dateKey]!;
          final date = dateRecords.first.timestamp;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Text(
                  '${date.day}/${date.month}/${date.year}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkText,
                  ),
                ),
              ),
              ...dateRecords.map((record) {
                return Card(
                  color: AppColors.white,
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: Icon(
                      Icons.water_drop,
                      color: AppColors.primary,
                    ),
                    title: Text(
                      '${record.amountMl} ml',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      _formatTime(record.timestamp),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Edit record',
                          icon: const Icon(
                            Icons.edit_outlined,
                          ),
                          onPressed: () {
                            _showEditDialog(record);
                          },
                        ),
                        IconButton(
                          tooltip: 'Delete record',
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                          ),
                          onPressed: () {
                            _showDeleteConfirmation(record.id);
                          },
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          );
        }),
      ],
    );
  }

  // ==========================================
  // EDIT WATER RECORD - FIRESTORE
  // ==========================================


Future<void> _showEditDialog(
  WaterIntake record,
) async {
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
                      : () {
                          Navigator.pop(dialogContext);
                        },
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: isSaving
                      ? null
                      : () async {
                          final amount =
                              int.tryParse(controller.text);

                          if (amount == null || amount <= 0) {
                            ScaffoldMessenger.of(dialogContext)
                                .showSnackBar(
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

                          // Ambil provider sebelum proses async.
                          final waterProvider =
                              context.read<WaterProvider>();

                          try {
                            await waterProvider.updateWater(
                              record.id,
                              amount,
                            );

                            if (!mounted) return;

                            // Periksa context dialog secara terpisah.
                            if (dialogContext.mounted) {
                              Navigator.pop(dialogContext);
                            }

                            ScaffoldMessenger.of(context)
                                .showSnackBar(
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

                            ScaffoldMessenger.of(context)
                                .showSnackBar(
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

  // ==========================================
  // DELETE WATER RECORD - FIRESTORE
  // ==========================================

  Future<void> _showDeleteConfirmation(
    String recordId,
  ) async {
    final confirm = await showDialog<bool>(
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
                style: TextStyle(
                  color: Colors.red,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (confirm != true || !mounted) return;

    try {
      await context.read<WaterProvider>().removeWater(recordId);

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