import 'package:flutter/foundation.dart';

import '../../core/errors/app_exception.dart';
import '../../data/repositories/booking_history_repository.dart';
import '../../domain/models/booking_history_item.dart';

class BookingHistoryController extends ChangeNotifier {
  BookingHistoryController({BookingHistoryRepository? repository})
    : _repository = repository ?? BookingHistoryRepository();

  final BookingHistoryRepository _repository;
  List<BookingHistoryItem> items = const [];
  bool isLoading = false;
  bool hasLoaded = false;
  String? error;

  Future<void> load() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      items = await _repository.fetch();
      error = null;
    } catch (exception) {
      error = exception is AppException
          ? exception.message
          : 'Riwayat booking gagal dimuat. Coba lagi.';
    } finally {
      isLoading = false;
      hasLoaded = true;
      notifyListeners();
    }
  }
}
