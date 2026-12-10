import 'package:flutter/foundation.dart';

import '../../core/errors/app_exception.dart';
import '../../data/repositories/booking_history_repository.dart';
import '../../data/repositories/catalog_repository.dart';
import '../../domain/models/booking_history_item.dart';

class BookingHistoryController extends ChangeNotifier {
  BookingHistoryController({BookingHistoryRepository? repository})
    : _repository = repository ?? BookingHistoryRepository();

  final BookingHistoryRepository _repository;
  List<BookingHistoryItem> items = const [];
  BookingHistoryItem? selectedItem;
  bool isLoading = false;
  bool isCancelling = false;
  bool hasLoaded = false;
  String? error;

  void selectItem(BookingHistoryItem? item) {
    selectedItem = item;
    notifyListeners();
  }

  Future<void> load() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      items = await _repository.fetch();
      if (selectedItem != null) {
        final match = items.where((i) => i.id == selectedItem!.id);
        selectedItem = match.isNotEmpty ? match.first : items.firstOrNull;
      } else {
        selectedItem = items.firstOrNull;
      }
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

  Future<bool> cancelBooking(int id, {List<int> bookingIds = const []}) async {
    isCancelling = true;
    error = null;
    notifyListeners();
    try {
      await _repository.cancel(id, bookingIds: bookingIds);
      CatalogRepository.invalidateAvailability();
      await load();
      return true;
    } on AppException catch (exception) {
      error = exception.message;
      return false;
    } catch (_) {
      error = 'Gagal membatalkan booking. Coba lagi.';
      return false;
    } finally {
      isCancelling = false;
      notifyListeners();
    }
  }
}
