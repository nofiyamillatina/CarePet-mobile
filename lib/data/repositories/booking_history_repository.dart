import '../../core/errors/app_exception.dart';
import '../../core/network/api_client.dart';
import '../../domain/models/booking_history_item.dart';

class BookingHistoryRepository {
  BookingHistoryRepository({ApiClient? api}) : _api = api ?? ApiClient();

  final ApiClient _api;

  Future<List<BookingHistoryItem>> fetch() async {
    final response = await _api.get('/queues', authenticated: true);
    if (response is! Map || response['data'] is! List) {
      throw const AppException(
        'Format riwayat booking dari server tidak dikenali.',
      );
    }
    return (response['data'] as List)
        .whereType<Map>()
        .map(
          (item) => BookingHistoryItem.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList(growable: false);
  }

  Future<void> cancel(int id, {List<int> bookingIds = const []}) async {
    await _api.patch(
      '/queues/$id/cancel',
      {'booking_ids': {id, ...bookingIds}.toList()},
      authenticated: true,
    );
  }
}
