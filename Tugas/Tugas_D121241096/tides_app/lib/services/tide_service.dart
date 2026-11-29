import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/tide_forecast.dart';

class TideException implements Exception {
  final String message;

  const TideException(this.message);

  @override
  String toString() => message;
}

class TideService {
  static const String _baseUrl = 'https://marine-api.open-meteo.com/v1/marine';

  Future<TideForecast> fetchTideForecast({
    required double latitude,
    required double longitude,
  }) async {
    final uri = Uri.parse(_baseUrl).replace(queryParameters: {
      'latitude': latitude.toString(),
      'longitude': longitude.toString(),
      'hourly': 'sea_level_height_msl,wave_height,sea_surface_temperature',
      'timezone': 'Asia/Makassar',
      'forecast_days': '2',
    });

    try {
      final response = await http.get(uri).timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        throw TideException(
            'Server mengembalikan kesalahan (kode ${response.statusCode}). Coba lagi nanti.');
      }

      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return TideForecast.fromJson(json);
    } on TideException {
      rethrow;
    } on TimeoutException {
      throw const TideException(
          'Koneksi terlalu lama. Periksa internet kamu lalu coba lagi.');
    } on FormatException {
      throw const TideException('Data dari server tidak bisa dibaca.');
    } on TypeError {
      throw const TideException('Format data dari server tidak sesuai.');
    } catch (_) {
      throw const TideException(
          'Tidak dapat terhubung ke server. Periksa koneksi internet kamu.');
    }
  }
}