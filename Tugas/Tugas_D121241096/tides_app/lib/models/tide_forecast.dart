class TidePoint {
  final DateTime time;
  final double? seaLevel; // tinggi air laut (m)
  final double? waveHeight; // tinggi gelombang (m)
  final double? seaTemp; // suhu permukaan laut (°C)

  const TidePoint({
    required this.time,
    this.seaLevel,
    this.waveHeight,
    this.seaTemp,
  });
}

class TideExtreme {
  final DateTime time;
  final double level;
  final bool isHigh; // true = air pasang, false = air surut

  const TideExtreme({
    required this.time,
    required this.level,
    required this.isHigh,
  });
}

class TideForecast {
  final List<TidePoint> points;

  const TideForecast({required this.points});

  factory TideForecast.fromJson(Map<String, dynamic> json) {
    final hourly = json['hourly'] as Map<String, dynamic>;
    final times = hourly['time'] as List<dynamic>;
    final levels = hourly['sea_level_height_msl'] as List<dynamic>;
    final waves = hourly['wave_height'] as List<dynamic>;
    final temps = hourly['sea_surface_temperature'] as List<dynamic>;

    final points = List<TidePoint>.generate(times.length, (i) {
      return TidePoint(
        time: DateTime.parse(times[i] as String),
        seaLevel: (levels[i] as num?)?.toDouble(),
        waveHeight: (waves[i] as num?)?.toDouble(),
        seaTemp: (temps[i] as num?)?.toDouble(),
      );
    });

    return TideForecast(points: List.unmodifiable(points));
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// Tanggal hari ini menurut data API
  DateTime get date => points.isEmpty ? DateTime.now() : points.first.time;

  /// Data 24 jam untuk hari ini
  List<TidePoint> get todayPoints =>
      points.where((p) => _sameDay(p.time, date)).toList();

  /// Data pada jam sekarang
  TidePoint? get currentPoint {
    final now = DateTime.now();
    for (final p in points) {
      if (_sameDay(p.time, now) && p.time.hour == now.hour) return p;
    }
    return null;
  }

  /// true = air sedang naik, false = turun, null = tidak diketahui
  bool? get isRising {
    final now = DateTime.now();
    final i = points
        .indexWhere((p) => _sameDay(p.time, now) && p.time.hour == now.hour);
    if (i == -1 || i + 1 >= points.length) return null;
    final a = points[i].seaLevel;
    final b = points[i + 1].seaLevel;
    if (a == null || b == null) return null;
    return b > a;
  }

  /// Titik air pasang dan air surut pada hari ini
  List<TideExtreme> get todayExtremes {
    final valid = points.where((p) => p.seaLevel != null).toList();
    final result = <TideExtreme>[];

    for (int i = 1; i < valid.length - 1; i++) {
      final prev = valid[i - 1].seaLevel!;
      final cur = valid[i].seaLevel!;
      final next = valid[i + 1].seaLevel!;

      if (cur > prev && cur >= next) {
        result.add(TideExtreme(time: valid[i].time, level: cur, isHigh: true));
      } else if (cur < prev && cur <= next) {
        result.add(TideExtreme(time: valid[i].time, level: cur, isHigh: false));
      }
    }

    return result.where((e) => _sameDay(e.time, date)).toList();
  }
}