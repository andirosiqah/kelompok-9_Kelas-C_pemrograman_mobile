import 'package:flutter/material.dart';
import '../../models/tide_forecast.dart';

class TideSummary extends StatelessWidget {
  final List<TideExtreme> extremes;

  const TideSummary({super.key, required this.extremes});

  String _jam(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Widget _column(String title, List<TideExtreme> items) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          if (items.isEmpty)
            const Text('-', style: TextStyle(color: Colors.white70)),
          for (final e in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                '${e.level.toStringAsFixed(2)} m @ ${_jam(e.time)}',
                style: const TextStyle(color: Colors.white, fontSize: 15),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final surut = extremes.where((e) => !e.isHigh).toList();
    final pasang = extremes.where((e) => e.isHigh).toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF141C2F),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _column('Air Surut', surut),
          _column('Air Pasang', pasang),
        ],
      ),
    );
  }
}