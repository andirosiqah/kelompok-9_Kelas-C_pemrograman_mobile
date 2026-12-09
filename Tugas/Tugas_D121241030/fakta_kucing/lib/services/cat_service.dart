import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/breed_page.dart';
import '../models/cat_fact.dart';

/// Error khusus dengan pesan yang siap ditampilkan ke pengguna.
class CatServiceException implements Exception {
  final String message;

  const CatServiceException(this.message);

  @override
  String toString() => message;
}

class CatService {
  static const String _baseUrl = 'https://catfact.ninja';
  static const Duration _timeout = Duration(seconds: 10);

  Future<CatFact> fetchRandomFact() {
    return _get<CatFact>(
      '/fact',
      (json) => CatFact.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<BreedPage> fetchBreeds({int page = 1, int limit = 5}) {
    return _get<BreedPage>(
      '/breeds',
      (json) => BreedPage.fromJson(json as Map<String, dynamic>),
      query: {'page': '$page', 'limit': '$limit'},
    );
  }

  Future<T> _get<T>(
    String path,
    T Function(dynamic json) parse, {
    Map<String, String>? query,
  }) async {
    final uri = Uri.parse('$_baseUrl$path').replace(queryParameters: query);

    try {
      final response = await http.get(uri).timeout(_timeout);

      if (response.statusCode != 200) {
        throw CatServiceException(
          'Server sedang bermasalah (kode ${response.statusCode}). '
          'Coba lagi nanti.',
        );
      }

      return parse(jsonDecode(response.body));
    } on CatServiceException {
      rethrow;
    } on TimeoutException {
      throw const CatServiceException(
        'Koneksi terlalu lama. Periksa internetmu lalu coba lagi.',
      );
    } on SocketException {
      throw const CatServiceException(
        'Tidak ada koneksi internet. Periksa jaringanmu.',
      );
    } on http.ClientException {
      throw const CatServiceException(
        'Gagal terhubung ke server. Coba lagi.',
      );
    } on FormatException {
      throw const CatServiceException('Data dari server tidak bisa dibaca.');
    } on TypeError {
      throw const CatServiceException(
        'Format data dari server tidak sesuai harapan.',
      );
    }
  }
}