import 'dart:convert';

import 'package:http/http.dart' as http;

import 'token_storage.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;
  @override
  String toString() => message;
}

class ApiClient {
  ApiClient({
    http.Client? client,
    TokenStorage? tokenStorage,
    this.baseUrl = 'http://127.0.0.1:8000/api/v1',
  }) : _client = client ?? http.Client(),
       _tokenStorage = tokenStorage ?? TokenStorage();

  // Ganti host 10.0.2.2 dengan IP LAN komputer backend untuk perangkat fisik.
  final String baseUrl;
  final http.Client _client;
  final TokenStorage _tokenStorage;

  Future<dynamic> get(
    String path, {
    Map<String, String>? queryParameters,
    bool authenticated = false,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl$path')
          .replace(queryParameters: queryParameters);
      final headers = <String, String>{'Accept': 'application/json'};
      if (authenticated) {
        final token = await _tokenStorage.readToken();
        if (token == null || token.isEmpty) {
          throw const ApiException('Sesi berakhir. Silakan masuk kembali.');
        }
        headers['Authorization'] = 'Bearer $token';
      }
      final response = await _client
          .get(uri, headers: headers)
          .timeout(const Duration(seconds: 20));
      return _decodeAny(response, authenticated: authenticated);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException(
        'Tidak dapat terhubung ke server. Periksa koneksi dan alamat server.',
      );
    }
  }

  Future<Map<String, dynamic>> patch(
    String path,
    Map<String, dynamic> body, {
    bool authenticated = false,
  }) async {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
    if (authenticated) {
      final token = await _tokenStorage.readToken();
      if (token == null || token.isEmpty) {
        throw const ApiException('Sesi berakhir. Silakan masuk kembali.');
      }
      headers['Authorization'] = 'Bearer $token';
    }
    try {
      final response = await _client
          .patch(
            Uri.parse('$baseUrl$path'),
            headers: headers,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 20));
      return _decode(response, authenticated: authenticated);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException(
        'Tidak dapat terhubung ke server. Periksa koneksi dan alamat server.',
      );
    }
  }

  Future<Map<String, dynamic>> post(
    String path,
    Map<String, dynamic> body, {
    bool authenticated = false,
  }) async {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
    if (authenticated) {
      final token = await _tokenStorage.readToken();
      if (token == null || token.isEmpty) {
        throw const ApiException('Sesi berakhir. Silakan masuk kembali.');
      }
      headers['Authorization'] = 'Bearer $token';
    }
    try {
      final response = await _client
          .post(
            Uri.parse('$baseUrl$path'),
            headers: headers,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 20));
      return _decode(response, authenticated: authenticated);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException(
        'Tidak dapat terhubung ke server. Periksa koneksi dan alamat server.',
      );
    }
  }

  Map<String, dynamic> _decode(
    http.Response response, {
    bool authenticated = false,
  }) {
    Map<String, dynamic> body;
    try {
      body = Map<String, dynamic>.from(jsonDecode(response.body) as Map);
    } catch (_) {
      body = {};
    }
    if (response.statusCode >= 200 && response.statusCode < 300) return body;
    if (response.statusCode == 422) {
      final errors = body['errors'];
      final detail = errors is Map
          ? errors.values.expand((v) => v is List ? v : [v]).join('\n')
          : null;
      throw ApiException(
        detail?.isNotEmpty == true
            ? detail!
            : (body['message'] ?? 'Data yang dimasukkan belum valid.'),
        statusCode: 422,
      );
    }
    if (response.statusCode == 401) {
      throw ApiException(
        authenticated
            ? 'Sesi berakhir. Silakan masuk kembali.'
            : 'Email atau kata sandi salah.',
        statusCode: 401,
      );
    }
    if (response.statusCode == 429) {
      throw const ApiException(
        'Terlalu banyak percobaan. Tunggu sebentar lalu coba lagi.',
        statusCode: 429,
      );
    }
    if (response.statusCode == 409) {
      throw ApiException(
        body['message']?.toString() ?? 'Kuota jadwal tersebut sudah penuh.',
        statusCode: 409,
      );
    }
    throw ApiException(
      body['message']?.toString() ??
          'Terjadi kesalahan pada server (${response.statusCode}).',
      statusCode: response.statusCode,
    );
  }

  dynamic _decodeAny(http.Response response, {bool authenticated = false}) {
    dynamic body;
    try {
      body = jsonDecode(response.body);
    } catch (_) {
      body = null;
    }
    if (response.statusCode >= 200 && response.statusCode < 300) return body;
    final message = body is Map ? body['message']?.toString() : null;
    if (response.statusCode == 429) {
      throw const ApiException(
        'Terlalu banyak permintaan. Tunggu sebentar lalu coba lagi.',
        statusCode: 429,
      );
    }
    if (response.statusCode == 401 && authenticated) {
      throw const ApiException(
        'Sesi berakhir. Silakan masuk kembali.',
        statusCode: 401,
      );
    }
    throw ApiException(
      message ?? 'Terjadi kesalahan saat memuat data (${response.statusCode}).',
      statusCode: response.statusCode,
    );
  }
}
