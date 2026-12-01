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
    return TweenAnimationBuilder<double>(
      key: ValueKey(_index),
      tween: Tween<double>(begin: 0.97, end: 1.0),
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) {
        return Transform.scale(
          scale: scale,
          child: child,
        );
      },
      child: Material(
        color: AppColors.secondary,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
        borderRadius: BorderRadius.circular(22),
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
                        Expanded(
                          child: Text(
                            '💧 Hydration Tip',
                            style: Theme.of(context).textTheme.titleMedium,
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
                      duration: const Duration(milliseconds: 450),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder: (child, animation) {
                        final slideAnimation = Tween<Offset>(
                          begin: const Offset(0, 0.2),
                          end: Offset.zero,
                        ).animate(animation);

                        final scaleAnimation = Tween<double>(
                          begin: 0.96,
                          end: 1.0,
                        ).animate(animation);

                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: slideAnimation,
                            child: ScaleTransition(
                              scale: scaleAnimation,
                              child: child,
                            ),
                          ),
                        );
                      },
                      child: Text(
                        hydrationTips[_index],
                        key: ValueKey(_index),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.darkText,
                          height: 1.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Ketuk untuk tip berikutnya',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}