import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'cat_ears_card.dart';
import 'cat_palette.dart';

class FactCard extends StatelessWidget {
  final String fact;
  final int length;

  const FactCard({super.key, required this.fact, required this.length});

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: fact));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Fakta disalin, meow! 🐾'),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CatEarsCard(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF5B3A9E), Color(0xFF3B2470)],
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x40FFB84D),
              blurRadius: 28,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.pets, size: 18, color: CatPalette.amber),
                const SizedBox(width: 8),
                const Text(
                  'FAKTA MEONG',
                  style: TextStyle(
                    fontSize: 12,
                    letterSpacing: 1.6,
                    color: CatPalette.amber,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Salin fakta',
                  onPressed: () => _copy(context),
                  icon: const Icon(Icons.copy_rounded, size: 20),
                  color: Colors.white70,
                ),
              ],
            ),
            const SizedBox(height: 8),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Text(
                fact,
                key: ValueKey(fact),
                style: const TextStyle(fontSize: 20, height: 1.45),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0x26FFFFFF),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$length karakter',
                    style: const TextStyle(fontSize: 12, color: Colors.white70),
                  ),
                ),
                const Spacer(),
                const Text(
                  '=^..^=',
                  style: TextStyle(
                    fontSize: 16,
                    color: CatPalette.amber,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}