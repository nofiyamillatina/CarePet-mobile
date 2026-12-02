import 'package:flutter/foundation.dart';

import '../../data/repositories/account_repository.dart';
import '../../domain/models/pet_owner_profile.dart';

class AccountController extends ChangeNotifier {
  AccountController({AccountRepository? repository})
    : _repository = repository ?? AccountRepository();

  final AccountRepository _repository;
  PetOwnerProfile profile = const PetOwnerProfile();
  bool isLoading = true;
  bool isSaving = false;
  bool isLoggingOut = false;
  String? message;
  bool isError = false;

  Future<void> load() async {
    isLoading = true;
    notifyListeners();
    try {
      profile = await _repository.loadProfile();
    } catch (_) {
      message = 'Profil lokal tidak dapat dibaca.';
      isError = true;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> save(PetOwnerProfile value) async {
    isSaving = true;
    message = null;
    notifyListeners();
    try {
      await _repository.saveProfile(value);
      profile = value;
      message = 'Profil tersimpan di perangkat. Backend belum menyediakan API pembaruan profil.';
      isError = false;
      return true;
    } catch (_) {
      message = 'Profil gagal disimpan di perangkat.';
      isError = true;
      return false;
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await _repository.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      message = 'Kata sandi berhasil diubah.';
      isError = false;
      notifyListeners();
      return true;
    } catch (exception) {
      message = exception.toString();
      isError = true;
      notifyListeners();
      return false;
    }
  }

  Future<bool> logout() async {
    isLoggingOut = true;
    message = null;
    notifyListeners();
    try {
      await _repository.logout();
      return true;
    } catch (exception) {
      // Repository tetap menghapus token lokal ketika request logout gagal.
      message = exception.toString();
      isError = true;
      return true;
    } finally {
      isLoggingOut = false;
      notifyListeners();
    }
  }
}
