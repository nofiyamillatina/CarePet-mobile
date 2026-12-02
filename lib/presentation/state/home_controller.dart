import 'package:flutter/material.dart';

import '../../data/repositories/catalog_repository.dart';
import '../../domain/models/availability.dart';
import '../../domain/models/service.dart';

class HomeController extends ChangeNotifier {
  HomeController({CatalogRepository? repository})
    : _repository = repository ?? CatalogRepository();

  final CatalogRepository _repository;
  List<PetService> services = [];
  final Map<String, Future<Availability>> _availability = {};
  DateTime selectedDate = DateUtils.dateOnly(DateTime.now());
  String selectedService = 'grooming';
  bool isLoading = true;
  String? error;

  PetService? serviceOfType(String type) {
    for (final service in services) {
      if (service.type == type) return service;
    }
    return null;
  }

  Future<Availability>? availabilityFor(String type) => _availability[type];

  Future<void> load({bool refresh = false}) async {
    isLoading = true;
    error = null;
    if (refresh) notifyListeners();
    try {
      services = await _repository.getServices(refresh: refresh);
      _scheduleAvailability();
    } catch (exception) {
      error = exception.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void selectService(String value) {
    selectedService = value;
    _scheduleAvailability();
    notifyListeners();
  }

  void selectDate(DateTime value) {
    selectedDate = DateUtils.dateOnly(value);
    _scheduleAvailability();
    notifyListeners();
  }

  void _scheduleAvailability() {
    _availability.clear();
    if (selectedService == 'grooming' || selectedService == 'combo') {
      final service = serviceOfType('grooming');
      if (service != null) {
        _availability['grooming'] = _repository.checkAvailability(
          service: service,
          date: selectedDate,
        );
      }
    }
    if (selectedService == 'boarding' || selectedService == 'combo') {
      final service = serviceOfType('boarding');
      if (service != null) {
        _availability['boarding'] = _repository.checkAvailability(
          service: service,
          date: selectedDate,
          endDate: selectedDate.add(const Duration(days: 1)),
        );
      }
    }
  }
}
