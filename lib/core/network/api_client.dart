import 'dart:convert';

import 'package:http/http.dart' as http;

import '../storage/token_storage.dart';
import '../errors/app_exception.dart';
import '../session/session_events.dart';

class ApiClient {
  ApiClient({
    http.Client? client,
    TokenStorage? tokenStorage,
    SessionEvents? sessionEvents,
    this.baseUrl = 'https://carepet.ethiodeploy.app/api/v1/services',
  }) : _client = client ?? http.Client(),
       _tokenStorage = tokenStorage ?? TokenStorage(),
       _sessionEvents = sessionEvents ?? SessionEvents.instance;

  // Ganti host 10.0.2.2 dengan IP LAN komputer backend untuk perangkat fisik.
  final String baseUrl;
  final http.Client _client;
  final TokenStorage _tokenStorage;
  final SessionEvents _sessionEvents;

  Future<dynamic> get(
    String path, {
    Map<String, String>? queryParameters,
    bool authenticated = false,
    bool redirectOnUnauthorized = true,
    bool preserveSessionOnUnauthorized = false,
    Duration timeout = const Duration(seconds: 20),
  }) async {
    try {
      final uri = Uri.parse('$baseUrl$path')
          .replace(queryParameters: queryParameters);
      final headers = <String, String>{'Accept': 'application/json'};
      if (authenticated) {
        final token = await _tokenStorage.readToken();
        if (token == null || token.isEmpty) {
          await _expireSession(redirect: redirectOnUnauthorized);
          throw const AppException('Sesi berakhir. Silakan masuk kembali.');
        }
        headers['Authorization'] = 'Bearer $token';
      }
      final response = await _client
          .get(uri, headers: headers)
          .timeout(timeout);
      return await _decodeAny(
        response,
        redirectOnUnauthorized: redirectOnUnauthorized,
        preserveSessionOnUnauthorized: preserveSessionOnUnauthorized,
      );
    } on AppException {
      rethrow;
    } catch (_) {
      throw AppException(
        'Tidak dapat terhubung ke server. Periksa koneksi dan alamat server.',
      );
    }
  }

  Future<Map<String, dynamic>> patch(
    String path,
    Map<String, dynamic> body, {
    bool authenticated = false,
    bool redirectOnUnauthorized = true,
    bool preserveSessionOnUnauthorized = false,
  }) async {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
    if (authenticated) {
      final token = await _tokenStorage.readToken();
      if (token == null || token.isEmpty) {
        await _expireSession(redirect: redirectOnUnauthorized);
        throw const AppException('Sesi berakhir. Silakan masuk kembali.');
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
      return await _decode(
        response,
        redirectOnUnauthorized: redirectOnUnauthorized,
        preserveSessionOnUnauthorized: preserveSessionOnUnauthorized,
      );
    } on AppException {
      rethrow;
    } catch (_) {
      throw const AppException(
        'Tidak dapat terhubung ke server. Periksa koneksi dan alamat server.',
      );
    }
  }

  Future<Map<String, dynamic>> post(
    String path,
    Map<String, dynamic> body, {
    bool authenticated = false,
    bool redirectOnUnauthorized = true,
    bool preserveSessionOnUnauthorized = false,
  }) async {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
    if (authenticated) {
      final token = await _tokenStorage.readToken();
      if (token == null || token.isEmpty) {
        await _expireSession(redirect: redirectOnUnauthorized);
        throw const AppException('Sesi berakhir. Silakan masuk kembali.');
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
      return await _decode(
        response,
        redirectOnUnauthorized: redirectOnUnauthorized,
        preserveSessionOnUnauthorized: preserveSessionOnUnauthorized,
      );
    } on AppException {
      rethrow;
    } catch (_) {
      throw const AppException(
        'Tidak dapat terhubung ke server. Periksa koneksi dan alamat server.',
      );
    }
  }

  Future<Map<String, dynamic>> _decode(
    http.Response response, {
    bool redirectOnUnauthorized = true,
    bool preserveSessionOnUnauthorized = false,
  }) async {
    Map<String, dynamic> body;
    try {
      body = Map<String, dynamic>.from(jsonDecode(response.body) as Map);
    } catch (_) {
      body = {};
    }
    if (response.statusCode >= 200 && response.statusCode < 300) return body;
    if (response.statusCode == 401) {
      if (!preserveSessionOnUnauthorized) {
        await _expireSession(redirect: redirectOnUnauthorized);
      }
      throw AppException(
        preserveSessionOnUnauthorized
            ? 'Email atau kata sandi salah.'
            : 'Sesi Anda telah berakhir. Silakan masuk kembali.',
        statusCode: 401,
      );
    }
    if (response.statusCode == 422) {
      final errors = body['errors'];
      final fieldErrors = _fieldErrors(errors);
      final detail = fieldErrors.values.join('\n');
      throw AppException(
        detail.isNotEmpty
            ? detail
            : (body['message'] ?? 'Data yang dimasukkan belum valid.'),
        statusCode: 422,
        fieldErrors: fieldErrors,
      );
    }
    if (response.statusCode == 429) {
      throw const AppException(
        'Terlalu banyak percobaan. Tunggu sebentar lalu coba lagi.',
        statusCode: 429,
      );
    }
    if (response.statusCode == 409) {
      throw AppException(
        body['message']?.toString() ?? 'Kuota jadwal tersebut sudah penuh.',
        statusCode: 409,
        fieldErrors: _fieldErrors(body['errors']),
      );
    }
    throw AppException(
      body['message']?.toString() ??
          'Terjadi kesalahan pada server (${response.statusCode}).',
      statusCode: response.statusCode,
    );
  }

  Map<String, String> _fieldErrors(dynamic errors) {
    if (errors is! Map) return const {};
    return errors.map((key, value) {
      final messages = value is List ? value : [value];
      return MapEntry(
        key.toString(),
        messages.map((message) => message.toString()).join(' '),
      );
    });
  }

  Future<dynamic> _decodeAny(
    http.Response response, {
    bool redirectOnUnauthorized = true,
    bool preserveSessionOnUnauthorized = false,
  }) async {
    dynamic body;
    try {
      body = jsonDecode(response.body);
    } catch (_) {
      body = null;
    }
    if (response.statusCode >= 200 && response.statusCode < 300) return body;
    if (response.statusCode == 401) {
      if (!preserveSessionOnUnauthorized) {
        await _expireSession(redirect: redirectOnUnauthorized);
      }
      throw AppException(
        preserveSessionOnUnauthorized
            ? 'Email atau kata sandi salah.'
            : 'Sesi Anda telah berakhir. Silakan masuk kembali.',
        statusCode: 401,
      );
    }
    final message = body is Map ? body['message']?.toString() : null;
    if (response.statusCode == 429) {
      throw const AppException(
        'Terlalu banyak permintaan. Tunggu sebentar lalu coba lagi.',
        statusCode: 429,
      );
    }
    throw AppException(
      message ?? 'Terjadi kesalahan saat memuat data (${response.statusCode}).',
      statusCode: response.statusCode,
    );
  }

  Future<void> _expireSession({required bool redirect}) async {
    try {
      await _tokenStorage.clear();
    } catch (_) {
      // Tetap keluarkan pengguna dari area terproteksi bila secure storage gagal.
    } finally {
      if (redirect) _sessionEvents.expire();
    }
  }
}
