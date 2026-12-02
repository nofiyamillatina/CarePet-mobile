import 'package:flutter/foundation.dart';

class SessionEvents extends ChangeNotifier {
  SessionEvents._();

  static final SessionEvents instance = SessionEvents._();

  bool _isExpired = false;
  String _message = 'Sesi Anda telah berakhir. Silakan masuk kembali.';

  bool get isExpired => _isExpired;
  String get message => _message;

  void expire({String? message}) {
    if (_isExpired) return;
    _isExpired = true;
    _message = message ?? 'Sesi Anda telah berakhir. Silakan masuk kembali.';
    notifyListeners();
  }

  void authenticated() {
    _isExpired = false;
    _message = 'Sesi Anda telah berakhir. Silakan masuk kembali.';
  }
}
