import 'package:flutter/material.dart';

import '../../data/repositories/booking_repository.dart';
import '../../data/repositories/catalog_repository.dart';
import '../../data/repositories/pet_repository.dart';
import '../../domain/models/availability.dart';
import '../../domain/models/booking.dart';
import '../../domain/models/pet.dart';
import '../../domain/models/service.dart';
import '../../core/errors/app_exception.dart';

class BookingController extends ChangeNotifier {
  BookingController({
    PetRepository? petsRepository,
    CatalogRepository? catalogRepository,
    BookingRepository? bookingRepository,
  }) : _petsRepository = petsRepository ?? PetRepository(),
       _catalogRepository = catalogRepository ?? CatalogRepository(),
       _bookingRepository = bookingRepository ?? BookingRepository();

  final PetRepository _petsRepository;
  final CatalogRepository _catalogRepository;
  final BookingRepository _bookingRepository;

  List<Pet> pets = [];
  List<PetService> services = [];
  Pet? selectedPet;
  String mode = 'grooming';
  String? selectedTime;
  DateTime groomingDate = DateUtils.dateOnly(DateTime.now());
  DateTime boardingStart = DateUtils.dateOnly(DateTime.now());
  DateTime boardingEnd = DateUtils.dateOnly(
    DateTime.now().add(const Duration(days: 1)),
  );
  bool isLoading = true;
  bool isSubmitting = false;
  String? error;
  Map<String, String> fieldErrors = {};
  BookingReceipt? receipt;
  Future<Availability>? groomingAvailability;
  Future<List<NightAvailability>>? boardingAvailability;

  bool get needsGrooming => mode == 'grooming' || mode == 'combo';
  bool get needsBoarding => mode == 'boarding' || mode == 'combo';
  PetService? get groomingService => _findService('grooming');
  PetService? get boardingService => _findService('boarding');

  PetService? _findService(String type) {
    for (final service in services) {
      if (service.type == type) return service;
    }
    return null;
  }

  Future<void> load({bool refresh = false, String? selectedMode}) async {
    if (selectedMode != null) mode = selectedMode;
    isLoading = true;
    error = null;
    if (refresh) notifyListeners();
    try {
      final result = await Future.wait([
        _petsRepository.list(refresh: refresh),
        _catalogRepository.getServices(refresh: refresh),
      ]);
      pets = result[0] as List<Pet>;
      services = result[1] as List<PetService>;
      selectedPet ??= pets.isEmpty ? null : pets.first;
      _scheduleAvailability(refresh: refresh);
    } catch (exception) {
      error = exception is AppException
          ? exception.message
          : 'Data booking gagal dimuat. Periksa koneksi lalu coba lagi.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void setMode(String value) {
    mode = value;
    selectedTime = null;
    fieldErrors.remove('schedule');
    _scheduleAvailability();
    notifyListeners();
  }

  void selectPet(Pet pet) {
    final index = pets.indexWhere((item) => item.id == pet.id);
    if (index < 0) {
      pets = [...pets, pet];
    } else {
      pets[index] = pet;
    }
    selectedPet = pet;
    _scheduleAvailability();
    notifyListeners();
  }

  void selectTime(String? time) {
    selectedTime = time;
    fieldErrors.remove('schedule');
    fieldErrors.removeWhere((key, _) => key.contains('time_slot'));
    notifyListeners();
  }

  void setGroomingDate(DateTime value) {
    groomingDate = DateUtils.dateOnly(value);
    selectedTime = null;
    fieldErrors.remove('schedule');
    fieldErrors.removeWhere((key, _) => key.contains('start_date'));
    _scheduleAvailability();
    fieldErrors.remove('schedule');
    notifyListeners();
  }

  void setBoardingDates({DateTime? start, DateTime? end}) {
    if (start != null) {
      boardingStart = DateUtils.dateOnly(start);
      if (boardingEnd.isBefore(boardingStart)) boardingEnd = boardingStart;
    }
    if (end != null) boardingEnd = DateUtils.dateOnly(end);
    fieldErrors.remove('schedule');
    fieldErrors.removeWhere(
      (key, _) => key.contains('start_date') || key.contains('end_date'),
    );
    _scheduleAvailability();
    notifyListeners();
  }

  Future<BookingReceipt?> submit({required String condition}) async {
    error = null;
    fieldErrors = {};
    final pet = selectedPet;
    if (pet == null) {
      error = 'Pilih atau simpan data hewan terlebih dahulu.';
      notifyListeners();
      return null;
    }
    isSubmitting = true;
    notifyListeners();
    try {
      receipt = await _bookingRepository.submit(
        mode: mode,
        pet: pet,
        groomingService: groomingService,
        boardingService: boardingService,
        groomingDate: groomingDate,
        groomingTime: selectedTime,
        boardingStart: boardingStart,
        boardingEnd: boardingEnd,
        condition: condition.trim(),
      );
      return receipt;
    } on AppException catch (exception) {
      error = exception.message;
      fieldErrors = Map<String, String>.from(exception.fieldErrors);
      if (exception.statusCode == 409 && fieldErrors.isEmpty) {
        fieldErrors['schedule'] = exception.message;
      }
    } catch (_) {
      error = 'Booking gagal dikirim. Periksa koneksi lalu coba lagi.';
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
    return null;
  }

  Future<void> refreshBookingDetails() async {
    if (receipt == null) return;
    error = null;
    try {
      receipt = await _bookingRepository.refreshDetails(receipt!);
    } on AppException catch (exception) {
      error = exception.message;
    } catch (_) {
      error = 'Gagal memperbarui status booking.';
    }
    notifyListeners();
  }

  Future<bool> cancelBooking() async {
    if (receipt == null) return false;
    error = null;
    isSubmitting = true;
    notifyListeners();
    try {
      receipt = await _bookingRepository.cancel(receipt!);
      return true;
    } on AppException catch (exception) {
      error = exception.message;
      return false;
    } catch (_) {
      error = 'Pembatalan gagal diproses. Coba lagi.';
      return false;
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
  }

  void returnToForm() {
    receipt = null;
    selectedTime = null;
    _scheduleAvailability(refresh: true);
    notifyListeners();
  }

  void clearMessage() {
    error = null;
    notifyListeners();
  }

  void _scheduleAvailability({bool refresh = false}) {
    groomingAvailability = needsGrooming && groomingService != null
        ? _bookingRepository.checkAvailability(
            service: groomingService!,
            date: groomingDate,
            refresh: refresh,
          )
        : null;
    boardingAvailability = needsBoarding && boardingService != null
        ? _bookingRepository.checkBoardingNights(
            service: boardingService!,
            start: boardingStart,
            end: boardingEnd,
            refresh: refresh,
          )
        : null;
  }
}
