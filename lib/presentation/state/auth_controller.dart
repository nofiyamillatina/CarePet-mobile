import 'package:flutter/foundation.dart';

import '../../core/errors/app_exception.dart';
import '../../data/repositories/auth_repository.dart';

class AuthController extends ChangeNotifier {
  AuthController({AuthRepository? repository})
    : _repository = repository ?? AuthRepository();

  final AuthRepository _repository;
  bool isLoading = false;
  String? error;

  Future<bool> login({required String email, required String password}) =>
      _run(() => _repository.login(email: email, password: password));

  Future<bool> register({
    required String name,
    required String email,
    required String whatsappNumber,
    required String password,
    required String passwordConfirmation,
  }) => _run(
    () => _repository.register(
      name: name,
      email: email,
      whatsappNumber: whatsappNumber,
      password: password,
      passwordConfirmation: passwordConfirmation,
    ),
  );

  Future<bool> _run(Future<void> Function() action) async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on AppException catch (exception) {
      error = exception.message;
    } catch (_) {
      error = 'Terjadi kesalahan. Coba lagi.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
    return false;
  }
}
