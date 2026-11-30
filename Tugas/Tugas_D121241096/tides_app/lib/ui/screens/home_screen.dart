import 'package:flutter/material.dart';
import '../../models/tide_forecast.dart';
import '../../services/tide_service.dart';
import '../widgets/error_view.dart';
import '../widgets/info_card.dart';
import '../widgets/tide_chart.dart';
import '../widgets/tide_header.dart';
import '../widgets/tide_summary.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Titik di perairan dekat Makassar
  static const double _lat = -5.14;
  static const double _lon = 119.35;

  final TideService _service = TideService();

  bool _isLoading = true;
  String? _error;
  TideForecast? _forecast;
  DateTime? _updatedAt;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final result = await _service.fetchTideForecast(
        latitude: _lat,
        longitude: _lon,
      );
      if (!mounted) return;
      setState(() {
        _forecast = result;
        _updatedAt = DateTime.now();
        _isLoading = false;
      });
    } on TideException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _isLoading = false;
      });
    }
  }

  String _fmt(double? value) => value == null ? '-' : value.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B1220),
      appBar: AppBar(
        title: const Text('Pasang Surut Hari Ini'),
        backgroundColor: const Color(0xFF0B1220),
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(child: _buildContent()),
            if (_error == null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton.icon(
                    onPressed: _isLoading ? null : _load,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Perbarui Data'),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    // Kondisi 1: loading
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Memuat data pasang surut...',
                style: TextStyle(color: Colors.white70)),
          ],
        ),
      );
    }

    // Kondisi 2: error
    final error = _error;
    if (error != null) {
      return ErrorView(message: error, onRetry: _load);
    }

    // Kondisi 3: sukses
    final forecast = _forecast;
    if (forecast == null) {
      return ErrorView(message: 'Data belum tersedia.', onRetry: _load);
    }

    final current = forecast.currentPoint;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      children: [
        TideHeader(
          location: 'Makassar',
          date: forecast.date,
          updatedAt: _updatedAt ?? DateTime.now(),
          currentLevel: current?.seaLevel,
          isRising: forecast.isRising,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: InfoCard(
                icon: Icons.waves,
                label: 'TINGGI GELOMBANG',
                value: _fmt(current?.waveHeight),
                unit: 'm',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: InfoCard(
                icon: Icons.thermostat,
                label: 'SUHU LAUT',
                value: _fmt(current?.seaTemp),
                unit: '°C',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TideChart(points: forecast.todayPoints),
        const SizedBox(height: 12),
        TideSummary(extremes: forecast.todayExtremes),
        const SizedBox(height: 12),
        const Row(
          children: [
            Icon(Icons.info_outline, color: Colors.white54, size: 18),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Data bersumber dari Open-Meteo Marine API (model ±8 km, bukan untuk navigasi).',
                style: TextStyle(color: Colors.white54, fontSize: 12),
              ),
            ),
          ],
        ),
      ],
    );
  }
}