// lib/widgets/hydration_tip_card.dart
import 'package:flutter/material.dart';

import '../data/hydration_tips.dart';
import '../theme/app_theme.dart';

/// Kartu Hydration Tip di Home. Tip berganti setiap hari, dan pengguna
/// bisa mengetuk kartu untuk melihat tip berikutnya.
class HydrationTipCard extends StatefulWidget {
  const HydrationTipCard({super.key});

  @override
  State<HydrationTipCard> createState() => _HydrationTipCardState();
}

class _HydrationTipCardState extends State<HydrationTipCard> {
  late int _index = tipIndexForToday();

  void _next() {
    setState(() => _index = (_index + 1) % hydrationTips.length);
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFD8F1EC),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: _next,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.lightbulb_outline_rounded,
                  color: AppColors.primary,
                  size: 25,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            '💧 Hydration Tip',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: AppColors.darkText,
                            ),
                          ),
                        ),
                        Text(
                          '${_index + 1}/${hydrationTips.length}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.grey,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: Text(
                        hydrationTips[_index],
                        key: ValueKey(_index),
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.darkText,
                          height: 1.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Ketuk untuk tip berikutnya',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.grey,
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
}