import 'package:intl/intl.dart';

import '../../core/errors/app_exception.dart';
import '../../core/network/api_client.dart';
import '../../domain/models/availability.dart';
import '../../domain/models/service.dart';

class CatalogRepository {
  CatalogRepository({ApiClient? api}) : _api = api ?? ApiClient();
  final ApiClient _api;
  static List<PetService>? _catalogCache;
  static final Map<String, Availability> _availabilityCache = {};
  static final Map<String, Future<Availability>> _availabilityRequests = {};

  static void invalidateAvailability() {
    _availabilityCache.clear();
    _availabilityRequests.clear();
  }

  Future<List<PetService>> getServices({bool refresh = false}) async {
    if (!refresh && _catalogCache != null) return _catalogCache!;
    if (refresh) invalidateAvailability();
    final response = await _api.get('/services');
    final raw = response is Map ? response['data'] : response;
    if (raw is! List) {
      throw const AppException(
        'Format katalog layanan dari server tidak dikenali.',
      );
    }
    _catalogCache = raw
        .whereType<Map>()
        .map((item) => _mapService(Map<String, dynamic>.from(item)))
        .where((service) => service.id > 0)
        .toList(growable: false);
    return _catalogCache!;
  }

  Future<Availability> checkAvailability({
    required PetService service,
    required DateTime date,
    DateTime? endDate,
    bool refresh = false,
  }) async {
    final day = DateFormat('yyyy-MM-dd').format(date);
    final lastDay = endDate == null
        ? day
        : DateFormat('yyyy-MM-dd').format(endDate);
    final key = '${service.id}:$day:$lastDay';
    if (!refresh && _availabilityCache.containsKey(key)) {
      return _availabilityCache[key]!;
    }
    if (!refresh && _availabilityRequests.containsKey(key)) {
      return _availabilityRequests[key]!;
    }
    final request = _fetchAvailability(
      service: service,
      date: date,
      endDate: endDate,
      key: key,
    );
    _availabilityRequests[key] = request;
    return request;
  }

  Future<Availability> _fetchAvailability({
    required PetService service,
    required DateTime date,
    required DateTime? endDate,
    required String key,
  }) async {
    // Backend saat ini mengekspos /queues/availability, bukan /services/{id}/slots.
    try {
      final day = DateFormat('yyyy-MM-dd').format(date);
      final lastDay = endDate == null
          ? day
          : DateFormat('yyyy-MM-dd').format(endDate);
      final response = await _api.get(
        '/queues/availability',
        queryParameters: {
          'service_id': '${service.id}',
          'date': day,
          if (endDate != null) 'end_date': lastDay,
        },
      );
      if (response is! Map) {
        throw const AppException(
          'Format data kuota dari server tidak dikenali.',
        );
      }
      Availability result;
      if (service.isGrooming) {
        final slots = response['slots'];
        if (slots is! List) {
          throw const AppException(
            'Data sesi grooming dari server tidak lengkap.',
          );
        }
        result = Availability(
          groomingSlots: slots
              .whereType<Map>()
              .map((slot) => _mapGroomingSlot(Map<String, dynamic>.from(slot)))
              .toList(growable: false),
        );
      } else {
        result = Availability(
          remaining: int.tryParse('${response['remaining_quota']}') ?? 0,
          capacity:
              int.tryParse('${response['max_capacity']}') ?? service.capacity,
          isBoarding: true,
        );
      }
      _availabilityCache[key] = result;
      return result;
    } finally {
      _availabilityRequests.remove(key);
    }
  }

  PetService _mapService(Map<String, dynamic> json) => PetService(
    id: int.tryParse('${json['id']}') ?? 0,
    name: json['name']?.toString() ?? 'Layanan CarePet',
    type: json['type']?.toString() ?? '',
    description: json['description']?.toString() ?? '',
    capacity: int.tryParse('${json['max_capacity']}') ?? 0,
  );

  GroomingSlot _mapGroomingSlot(Map<String, dynamic> json) {
    final remaining = int.tryParse('${json['remaining_quota']}') ?? 0;
    return GroomingSlot(
      time: json['time_slot']?.toString() ?? '--:--',
      remaining: remaining,
      capacity: int.tryParse('${json['max_capacity']}') ?? 0,
      available: json['is_available'] is bool
          ? json['is_available'] as bool
          : remaining > 0,
    );
  }
}
