import 'api_client.dart';
import 'token_storage.dart';

class AuthService {
  AuthService({ApiClient? api, TokenStorage? storage})
    : _api = api ?? ApiClient(tokenStorage: storage),
      _storage = storage ?? TokenStorage();
  final ApiClient _api;
  final TokenStorage _storage;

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
      throw const ApiException('Server tidak mengirim token akses.');
    }
    await _storage.saveToken(token);
    final profile = result['data'];
    if (profile is Map<String, dynamic>) await _storage.saveProfile(profile);
  }

  Future<void> login({required String email, required String password}) async {
    final result = await _api.post('/login', {
      'email': email,
      'password': password,
    });
    if (result['role'] != 'pet_owner') {
      throw const ApiException('Akun ini bukan akun pemilik hewan.');
    }
    final token = result['access_token'];
    if (token is! String || token.isEmpty) {
      throw const ApiException('Server tidak mengirim token akses.');
    }
    await _storage.saveToken(token);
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
