import '../widgets/animated_water_glass.dart';
import 'goal_screen.dart';
import 'package:provider/provider.dart';
import '../providers/water_provider.dart';

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/weather_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  static const int _maxWaterAmount = 2000;
  bool _showWaterFeedback = false;
  String _waterFeedbackText = '';
  int _waterFeedbackId = 0;

  void _showWaterAddedFeedback(int amount) {
    final feedbackId = ++_waterFeedbackId;

    setState(() {
      _waterFeedbackText = '+$amount ml';
      _showWaterFeedback = true;
    });

    Future.delayed(const Duration(milliseconds: 1000), () {
      if (!mounted || feedbackId != _waterFeedbackId) return;

      setState(() {
      _showWaterFeedback = false;
      });
    });
  }

  void _addWater(int amount) {
    if (amount <= 0 || amount > _maxWaterAmount) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Water amount must be between 1 and 2000 ml.'),
          ),
      );
      return;
    }
  context.read<WaterProvider>().addWater(amount);

  _showWaterAddedFeedback(amount);
}

Future<void> _showCustomAmountDialog(BuildContext context) async {
  final controller = TextEditingController();

  final amount = await showDialog<int>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Add Water Intake'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Water amount',
            hintText: 'Example: 300',
            suffixText: 'ml',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final value = int.tryParse(controller.text);

              if (value == null || value <= 0 || value > _maxWaterAmount) {
                ScaffoldMessenger.of(dialogContext).showSnackBar(
                  const SnackBar(
                    content: Text('Please enter an amount between 1 and 2000 ml.'),
                  ),
                );
                return;
              }

              Navigator.pop(dialogContext, value);
            },
            child: const Text('Add'),
          ),
        ],
      );
    },
  );

  controller.dispose();

  if (amount != null && context.mounted) {
    context.read<WaterProvider>().addWater(amount);

    _showWaterAddedFeedback(amount);
  }
}


  String _getGreeting() {
    final hour = DateTime.now().hour;

    if (hour < 11) {
      return 'Good morning!';
    } else if (hour < 15) {
      return 'Good afternoon!';
    } else if (hour < 18) {
      return 'Good evening!';
    } else {
      return 'Good evening!';
    }
  }

  String _getDate() {
    const months = [
      'January', 'February', 'March', 'April',
      'May', 'June', 'July', 'August',
      'September', 'October', 'November', 'December'
    ];

    final now = DateTime.now();

    return '${months[now.month - 1]} ${now.day}, ${now.year}';
  }

  @override
  Widget build(BuildContext context) {
    final water = context.watch<WaterProvider>();

    final int consumedMl = water.consumedMl;
    final int dailyGoalMl = water.dailyGoalMl;
    final double progress = water.progress;
    final int remaining = water.remainingMl;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // HEADER
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _getDate(),
                        style: const TextStyle(
                          color: AppColors.grey,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _getGreeting(),
                        style: const TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkText,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Stay hydrated and healthy!',
                        style: TextStyle(
                          color: AppColors.grey,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),

                 
                ],
              ),

              const SizedBox(height: 28),


              // COMBINED WATER INTAKE CARD
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // HEADER
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Daily Water Intake',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Icon(
                          Icons.water_drop_outlined,
                          color: Colors.white.withValues(alpha: 0.8),
                          size: 24,
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    // CONSUMPTION TOTAL
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '$consumedMl',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.only(bottom: 7),
                          child: Text(
                            ' ml',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 7),
                          child: Text(
                            'Goal: $dailyGoalMl ml',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    // ANIMATED WATER GLASS
                    Center(
                      child: Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.center,
                        children: [
                          AnimatedWaterGlass(
                            progress: progress,
                            ),

                            if (_showWaterFeedback)
                            Positioned(
                              top: -28,
                              child: TweenAnimationBuilder<double>(
                                key: ValueKey(_waterFeedbackId),
                                tween: Tween<double>(
                                  begin: 20,
                                  end: -35,
                                ),
                                duration: const Duration(milliseconds: 1000),
                                curve: Curves.easeOut,
                                builder: (context, value, child) {
                                  return Transform.translate(
                                    offset: Offset(0, value),
                                    child: AnimatedOpacity(
                                      opacity: _showWaterFeedback ? 1 : 0,
                                      duration: const Duration(milliseconds: 700),
                                      child: child,
                                    ),
                                  );
                                },
                                  child: Text(
                                  _waterFeedbackText,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),
                    

                    // PROGRESS INFORMATION
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${(progress * 100).toStringAsFixed(1)}% completed',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          '$remaining ml to go',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),

                    // EDIT GOAL
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const GoalScreen(),
                            ),
                          );
                        },
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.zero,
                        ),
                        icon: const Icon(Icons.edit, size: 16),
                        label: const Text(
                          'Edit Goal',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ),

                    const Divider(color: Colors.white38),

                    const SizedBox(height: 12),

                    // ADD WATER SECTION
                    const Text(
                      'Add Your Water Intake',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 5),

                    const Text(
                      'How much water did you drink?',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // PRESET BUTTONS
                    Row(
                      children: [
                        _waterButton(150),
                        const SizedBox(width: 10),
                        _waterButton(250),
                        const SizedBox(width: 10),
                        _waterButton(500),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // CUSTOM AMOUNT BUTTON
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          _showCustomAmountDialog(context);
                        },
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Custom Amount'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          backgroundColor: Colors.white,
                          side: BorderSide.none,
                          padding: const EdgeInsets.symmetric(
                            vertical: 13,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),

            ],
          ),
        ),

              const SizedBox(height: 28),


              // WEATHER INFORMATION PLACEHOLDER
              const WeatherCard(),
              
              const SizedBox(height: 20),

              // MOTIVATION CARD
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFFD8F1EC),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child:const Icon(
                        Icons.lightbulb_outline_rounded,
                        color: AppColors.primary,
                        size: 25,
                      ),
                    ),

                    const SizedBox(width: 14),

                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '💧 Hydration Tip',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: AppColors.darkText,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Keep drinking water regularly throughout '
                            'the day to help maintain your hydration.',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.darkText,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // WATER INTAKE BUTTON
  Widget _waterButton(int amount) {
    return Expanded(
      child: ElevatedButton(
        onPressed: () => _addWater(amount),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: AppColors.primary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.water_drop_rounded, 
              size: 25,
            ),
            const SizedBox(height: 8),
            Text(
              '$amount ml',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
