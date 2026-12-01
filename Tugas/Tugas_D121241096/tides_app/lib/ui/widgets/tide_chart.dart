import 'dart:math';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../models/tide_forecast.dart';

class TideChart extends StatelessWidget {
  final List<TidePoint> points;

  const TideChart({super.key, required this.points});

  @override
  Widget build(BuildContext context) {
    final spots = points
        .where((p) => p.seaLevel != null)
        .map((p) => FlSpot(p.time.hour + p.time.minute / 60, p.seaLevel!))
        .toList();

    return Container(
      padding: const EdgeInsets.fromLTRB(8, 16, 20, 8),
      decoration: BoxDecoration(
        color: const Color(0xFF141C2F),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 12, bottom: 16),
            child: Text(
              'Grafik pasang surut hari ini',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
          SizedBox(
            height: 240,
            child: spots.isEmpty
                ? const Center(
                    child: Text('Data grafik tidak tersedia',
                        style: TextStyle(color: Colors.white70)),
                  )
                : _buildChart(spots),
          ),
        ],
      ),
    );
  }

  Widget _buildChart(List<FlSpot> spots) {
    final levels = spots.map((s) => s.y);
    final minY = (levels.reduce(min) * 2).floor() / 2; // bulatkan ke 0.5
    final maxY = (levels.reduce(max) * 2).ceil() / 2;

    final now = DateTime.now();
    final nowX = now.hour + now.minute / 60;

    const labelStyle = TextStyle(color: Colors.white70, fontSize: 12);

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: 23,
        minY: minY,
        maxY: maxY,
        borderData: FlBorderData(show: false),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 0.5,
          getDrawingHorizontalLine: (value) =>
              const FlLine(color: Colors.white24, strokeWidth: 1),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 3,
              reservedSize: 28,
              getTitlesWidget: (value, meta) => Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(value.toInt().toString(), style: labelStyle),
              ),
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 0.5,
              reservedSize: 48,
              getTitlesWidget: (value, meta) =>
                  Text('${value.toStringAsFixed(1)} m', style: labelStyle),
            ),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            preventCurveOverShooting: true,
            color: const Color(0xFF8FB0F5),
            barWidth: 3,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: Colors.blueAccent.withAlpha(40),
            ),
          ),
        ],
        extraLinesData: ExtraLinesData(
          verticalLines: [
            VerticalLine(x: nowX, color: Colors.redAccent, strokeWidth: 2),
          ],
        ),
      ),
    );
  }
}