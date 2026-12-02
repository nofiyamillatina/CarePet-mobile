import '../../core/errors/app_exception.dart';
import '../../core/storage/token_storage.dart';
import '../../domain/models/pet_owner_profile.dart';
import 'auth_repository.dart';

class AccountRepository {
  AccountRepository({TokenStorage? storage, AuthRepository? auth})
    : _storage = storage ?? TokenStorage(),
      _auth = auth ?? AuthRepository(storage: storage);

  final TokenStorage _storage;
  final AuthRepository _auth;

  Future<PetOwnerProfile> loadProfile() async {
    final profile = await _storage.readProfile();
    return PetOwnerProfile(
      name: profile['name']?.toString() ?? '',
      email: profile['email']?.toString() ?? '',
      whatsappNumber: profile['whatsapp_number']?.toString() ?? '',
      address: profile['address']?.toString() ?? '',
    );
  }

  Future<void> saveProfile(PetOwnerProfile profile) async {
    final existing = await _storage.readProfile();
    await _storage.saveProfile({...existing, ...profile.toMap()});
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    throw const AppException(
      'Backend belum menyediakan endpoint ubah kata sandi.',
    );
  }

  Future<void> logout() => _auth.logout();
}
