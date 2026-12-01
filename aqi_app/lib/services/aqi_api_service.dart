import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/air_quality.dart';

/// Error yang sudah diterjemahkan menjadi pesan siap tampil di UI.
class AqiException implements Exception {
  const AqiException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Pembungkus REST API World Air Quality Index (https://api.waqi.info).
class AqiApiService {
  AqiApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const String _host = 'api.waqi.info';
  static const Duration _timeout = Duration(seconds: 15);

  /// GET https://api.waqi.info/feed/{kota}/?token={token}
  Future<AirQuality> fetchByCity(String city) async {
    final keyword = city.trim();

    if (keyword.isEmpty) {
      throw const AqiException('Nama kota tidak boleh kosong.');
    }
    if (ApiConfig.waqiToken.isEmpty ||
        ApiConfig.waqiToken == 'GANTI_DENGAN_TOKEN_ANDA') {
      throw const AqiException(
        'Token WAQI belum diisi. Buka lib/config/api_config.dart lalu tempel token Anda.',
      );
    }

    final uri = Uri.https(_host, '/feed/$keyword/', {
      'token': ApiConfig.waqiToken,
    });

    try {
      final response = await _client.get(uri).timeout(_timeout);

      if (response.statusCode != 200) {
        throw AqiException(
          'Server menolak permintaan (HTTP ${response.statusCode}).',
        );
      }

      final body = jsonDecode(response.body) as Map<String, dynamic>;

      if (body['status'] != 'ok') {
        throw AqiException(_describeApiError(body['data'], keyword));
      }

      final data = body['data'];
      if (data is! Map<String, dynamic>) {
        throw const AqiException('Struktur data dari server tidak dikenali.');
      }

      return AirQuality.fromJson(data);
    } on AqiException {
      rethrow;
    } on SocketException {
      throw const AqiException(
        'Tidak ada koneksi internet. Periksa jaringan lalu coba lagi.',
      );
    } on TimeoutException {
      throw const AqiException(
        'Permintaan melebihi batas waktu. Server terlalu lama merespons.',
      );
    } on FormatException catch (error) {
      throw AqiException(
        error.message.isEmpty
            ? 'Respons server bukan JSON yang valid.'
            : error.message,
      );
    }
  }

  String _describeApiError(Object? detail, String keyword) {
    final text = detail is String ? detail.toLowerCase() : '';
    if (text.contains('unknown station')) {
      return 'Kota "$keyword" tidak ditemukan. Coba nama lain, misalnya "makassar" atau "jakarta".';
    }
    if (text.contains('invalid key') || text.contains('token')) {
      return 'Token API tidak valid. Periksa kembali token WAQI Anda.';
    }
    if (text.contains('over quota')) {
      return 'Kuota permintaan API habis. Coba lagi beberapa saat lagi.';
    }
    return 'Permintaan gagal diproses server${detail is String ? ' ($detail)' : ''}.';
  }

  void dispose() => _client.close();
}
