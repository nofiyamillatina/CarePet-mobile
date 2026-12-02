import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  TokenStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const _tokenKey = 'sanctum_access_token';
  static const _profileKey = 'carepet_profile';
  final FlutterSecureStorage _storage;

  Future<String?> readToken() async {
    try {
      final token = await _storage.read(key: _tokenKey);
      return token?.trim().isNotEmpty == true ? token : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> saveToken(String token) async {
    if (token.trim().isEmpty) {
      throw ArgumentError.value(token, 'token', 'Token tidak boleh kosong.');
    }
    await _storage.write(key: _tokenKey, value: token.trim());
  }

  Future<void> saveProfile(Map<String, dynamic> profile) =>
      _storage.write(key: _profileKey, value: jsonEncode(profile));
  Future<Map<String, dynamic>> readProfile() async {
    final value = await _storage.read(key: _profileKey);
    if (value == null) return {};
    try {
      return Map<String, dynamic>.from(jsonDecode(value) as Map);
    } catch (_) {
      return {};
    }
  }

  Future<void> clear() async {
    try {
      await _storage.delete(key: _tokenKey);
    } finally {
      await _storage.delete(key: _profileKey);
    }
  }
}
