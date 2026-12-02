import '../../core/errors/app_exception.dart';
import '../../core/network/api_client.dart';
import '../../core/storage/token_storage.dart';
import '../../domain/models/session.dart';
import '../../core/session/session_events.dart';

class AuthRepository {
  AuthRepository({ApiClient? api, TokenStorage? storage})
    : _api = api ?? ApiClient(tokenStorage: storage),
      _storage = storage ?? TokenStorage();
  final ApiClient _api;
  final TokenStorage _storage;

  Future<SessionRestoreResult> restoreSession() async {
    final token = await _storage.readToken();
    if (token == null || token.isEmpty) {
      return const SessionRestoreResult(isAuthenticated: false);
    }
    try {
      // GET pets adalah endpoint terlindungi yang tersedia untuk memvalidasi token Sanctum.
      await _api.get(
        '/pets',
        authenticated: true,
        redirectOnUnauthorized: false,
        timeout: const Duration(seconds: 6),
      );
      SessionEvents.instance.authenticated();
      return const SessionRestoreResult(isAuthenticated: true);
    } on AppException catch (exception) {
      if (exception.statusCode == 401) {
        return const SessionRestoreResult(
          isAuthenticated: false,
          sessionExpired: true,
        );
      }
      // Gangguan jaringan tidak menghapus token yang masih mungkin valid.
      SessionEvents.instance.authenticated();
      return const SessionRestoreResult(isAuthenticated: true);
    } catch (_) {
      SessionEvents.instance.authenticated();
      return const SessionRestoreResult(isAuthenticated: true);
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String whatsappNumber,
    required String password,
    required String passwordConfirmation,
  }) async {
    // API Laravel saat ini tidak memvalidasi password_confirmation; field ini dikirim sesuai alur form.
    final result = await _api.post('/register', {
      'name': name,
      'email': email,
      'whatsapp_number': whatsappNumber,
      'password': password,
      'password_confirmation': passwordConfirmation,
    });
    final token = result['access_token'];
    if (token is! String || token.isEmpty) {
      throw const AppException('Server tidak mengirim token akses.');
    }
    await _storage.saveToken(token);
    SessionEvents.instance.authenticated();
    final profile = result['data'];
    if (profile is Map<String, dynamic>) await _storage.saveProfile(profile);
  }

  Future<void> login({required String email, required String password}) async {
    final result = await _api.post('/login', {
      'email': email,
      'password': password,
    }, preserveSessionOnUnauthorized: true);
    if (result['role'] != 'pet_owner') {
      throw const AppException('Akun ini bukan akun pemilik hewan.');
    }
    final token = result['access_token'];
    if (token is! String || token.isEmpty) {
      throw const AppException('Server tidak mengirim token akses.');
    }
    await _storage.saveToken(token);
    SessionEvents.instance.authenticated();
    // Endpoint login hanya mengirim role dan token; profil akan dilengkapi dari respons register jika tersedia.
    await _storage.saveProfile({
      ...await _storage.readProfile(),
      'email': email,
      'role': result['role'],
    });
  }

  Future<void> logout() async {
    try {
      await _api.post('/logout', const {}, authenticated: true);
    } finally {
      await _storage.clear();
    }
  }
}
