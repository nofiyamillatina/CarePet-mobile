import 'package:flutter/foundation.dart';

import '../../data/repositories/auth_repository.dart';

class SessionController extends ChangeNotifier {
  SessionController({AuthRepository? repository})
    : _repository = repository ?? AuthRepository();

  final AuthRepository _repository;
  bool isChecking = true;
  bool hasSession = false;
  bool sessionExpired = false;

  Future<void> check() async {
    isChecking = true;
    notifyListeners();
    try {
      final result = await _repository.restoreSession();
      hasSession = result.isAuthenticated;
      sessionExpired = result.sessionExpired;
    } catch (_) {
      hasSession = false;
      sessionExpired = false;
    }
    isChecking = false;
    notifyListeners();
  }
}
