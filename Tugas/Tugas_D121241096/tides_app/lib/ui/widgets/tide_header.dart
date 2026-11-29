import 'package:flutter/material.dart';

class TideHeader extends StatelessWidget {
  final String location;
  final DateTime date;
  final DateTime updatedAt;
  final double? currentLevel;
  final bool? isRising;

  const TideHeader({
    super.key,
    required this.location,
    required this.date,
    required this.updatedAt,
    required this.currentLevel,
    required this.isRising,
  });

  static const _bulan = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
  ];
  static const _hari = [
    'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'
  ];

  String _two(int n) => n.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final rising = isRising;
    final tanggal =
        '${_hari[date.weekday - 1]}, ${date.day} ${_bulan[date.month - 1]} ${date.year}';
    final status = rising == null
        ? 'Arah air tidak diketahui'
        : (rising ? 'Air sedang naik' : 'Air sedang turun');
    final icon = rising == null
        ? Icons.remove
        : (rising ? Icons.arrow_upward : Icons.arrow_downward);
    final level = currentLevel;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1B2A47), Color(0xFF2A4A7F)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.location_on_outlined,
                  color: Colors.white70, size: 18),
              const SizedBox(width: 6),
              Text(location, style: const TextStyle(color: Colors.white70)),
              const Spacer(),
              Text(
                'Diperbarui ${_two(updatedAt.hour)}:${_two(updatedAt.minute)}',
                style: const TextStyle(color: Colors.white60, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: level != null ? level.toStringAsFixed(2) : '-',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 56,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const TextSpan(
                  text: ' m',
                  style: TextStyle(color: Colors.white70, fontSize: 22),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(icon, color: Colors.lightBlueAccent, size: 20),
              const SizedBox(width: 6),
              Text(status, style: const TextStyle(color: Colors.white)),
            ],
          ),
          const SizedBox(height: 4),
          Text(tanggal,
              style: const TextStyle(color: Colors.white60, fontSize: 13)),
        ],
      ),
    );
  }
}