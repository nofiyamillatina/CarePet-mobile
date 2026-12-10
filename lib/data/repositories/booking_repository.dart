import 'package:intl/intl.dart';

import '../../core/errors/app_exception.dart';
import '../../core/network/api_client.dart';
import '../../domain/models/availability.dart';
import '../../domain/models/booking.dart';
import '../../domain/models/pet.dart';
import '../../domain/models/service.dart';
import 'catalog_repository.dart';

class BookingRepository {
  BookingRepository({ApiClient? api, CatalogRepository? catalog})
    : _api = api ?? ApiClient(),
      _catalog = catalog ?? CatalogRepository();

  final ApiClient _api;
  final CatalogRepository _catalog;

  Future<Availability> checkAvailability({
    required PetService service,
    required DateTime date,
    bool refresh = false,
  }) => _catalog.checkAvailability(
    service: service,
    date: date,
    refresh: refresh,
  );

  Future<List<NightAvailability>> checkBoardingNights({
    required PetService service,
    required DateTime start,
    required DateTime end,
    bool refresh = false,
  }) async {
    final dates = <DateTime>[];
    var date = DateTime(start.year, start.month, start.day);
    final checkout = DateTime(end.year, end.month, end.day);
    if (!checkout.isAfter(date)) {
      dates.add(date);
    } else {
      while (date.isBefore(checkout)) {
        dates.add(date);
        date = date.add(const Duration(days: 1));
      }
    }
    return Future.wait(
      dates.map(
        (night) => _catalog
            .checkAvailability(service: service, date: night, refresh: refresh)
            .then((availability) => NightAvailability(night, availability)),
      ),
    );
  }

  Future<BookingReceipt> submit({
    required String mode,
    required Pet pet,
    required PetService? groomingService,
    required PetService? boardingService,
    required DateTime groomingDate,
    required String? groomingTime,
    required DateTime boardingStart,
    required DateTime boardingEnd,
    required String condition,
  }) async {
    final needsGrooming = mode == 'grooming' || mode == 'combo';
    final needsBoarding = mode == 'boarding' || mode == 'combo';
    if (needsGrooming && groomingService == null) {
      throw const AppException('Layanan grooming belum tersedia di server.');
    }
    if (needsBoarding && boardingService == null) {
      throw const AppException('Layanan penitipan belum tersedia di server.');
    }
    if (needsGrooming && groomingTime == null) {
      throw const AppException('Pilih jadwal grooming yang masih tersedia.');
    }
    if (needsBoarding && boardingEnd.isBefore(boardingStart)) {
      throw const AppException(
        'Tanggal keluar tidak boleh lebih awal dari tanggal masuk.',
      );
    }

    if (needsGrooming) {
      final fresh = await _catalog.checkAvailability(
        service: groomingService!,
        date: groomingDate,
        refresh: true,
      );
      final slot = fresh.groomingSlots.where(
        (item) => item.time == groomingTime,
      );
      if (slot.isEmpty || !slot.first.available) {
        throw const AppException(
          'Sesi grooming baru saja penuh. Silakan pilih waktu lain.',
          statusCode: 409,
        );
      }
    }

    if (needsBoarding) {
      final freshNights = await checkBoardingNights(
        service: boardingService!,
        start: boardingStart,
        end: boardingEnd,
        refresh: true,
      );
      if (freshNights.any((night) => night.availability.remaining <= 0)) {
        throw const AppException(
          'Kandang penuh pada salah satu malam yang dipilih.',
          statusCode: 409,
        );
      }
    }

    final items = <Map<String, dynamic>>[];
    if (needsGrooming) {
      items.add({
        'service_id': groomingService!.id,
        'start_date': DateFormat('yyyy-MM-dd').format(groomingDate),
        'time_slot': groomingTime,
        'animal_condition_reason': condition.isEmpty ? null : condition,
      });
    }
    if (needsBoarding) {
      items.add({
        'service_id': boardingService!.id,
        'start_date': DateFormat('yyyy-MM-dd').format(boardingStart),
        'end_date': DateFormat('yyyy-MM-dd').format(boardingEnd),
        'animal_condition_reason': condition.isEmpty ? null : condition,
      });
    }

    final result = await _api.post('/queues', {
      'pet_id': pet.id,
      'items': items,
    }, authenticated: true);
    final rawBookings = result['data'];
    if (rawBookings is! List || rawBookings.isEmpty) {
      throw const AppException(
        'Booking terkirim, tetapi detail respons server tidak lengkap.',
      );
    }
    final bookings = rawBookings
        .whereType<Map>()
        .map((item) => _mapBooking(Map<String, dynamic>.from(item)))
        .toList(growable: false);
    if (bookings.isEmpty) {
      throw const AppException('Respons booking dari server tidak dikenali.');
    }
    CatalogRepository.invalidateAvailability();
    return BookingReceipt(
      pet: pet,
      mode: mode,
      bookings: bookings,
      groomingDate: groomingDate,
      groomingTime: groomingTime,
      boardingStart: boardingStart,
      boardingEnd: boardingEnd,
      condition: condition,
    );
  }

  BookingRecord _mapBooking(Map<String, dynamic> json) => BookingRecord(
    id: int.tryParse('${json['id']}'),
    status: json['status']?.toString() ?? 'In Progress',
    bookingCode: json['booking_code']?.toString() ?? '',
    animalConditionReason: json['animal_condition_reason']?.toString() ?? '',
    rejectionReason: json['rejection_reason']?.toString() ?? '',
  );

  Future<BookingReceipt> refreshDetails(BookingReceipt receipt) async {
    final response = await _api.get('/queues', authenticated: true);
    final raw = response is Map ? response['data'] : null;
    if (raw is! List) {
      throw const AppException(
        'Format status booking dari server tidak dikenali.',
      );
    }
    final byId = <int, BookingRecord>{};
    for (final item in raw.whereType<Map>()) {
      final mapped = _mapBooking(Map<String, dynamic>.from(item));
      if (mapped.id != null) byId[mapped.id!] = mapped;
    }
    final updatedBookings = receipt.bookings
        .map((booking) => booking.id != null && byId.containsKey(booking.id)
            ? byId[booking.id!]!
            : booking)
        .toList(growable: false);
    return BookingReceipt(
      pet: receipt.pet,
      mode: receipt.mode,
      bookings: updatedBookings,
      groomingDate: receipt.groomingDate,
      groomingTime: receipt.groomingTime,
      boardingStart: receipt.boardingStart,
      boardingEnd: receipt.boardingEnd,
      condition: receipt.condition,
    );
  }

  Future<BookingReceipt> cancel(BookingReceipt receipt) async {
    final bookingIds = receipt.bookings
        .map((booking) => booking.id)
        .whereType<int>()
        .toSet()
        .toList(growable: false);
    if (bookingIds.isNotEmpty) {
      await _api.patch(
        '/queues/${bookingIds.first}/cancel',
        {'booking_ids': bookingIds},
        authenticated: true,
      );
    }
    CatalogRepository.invalidateAvailability();
    return refreshDetails(receipt);
  }
}
