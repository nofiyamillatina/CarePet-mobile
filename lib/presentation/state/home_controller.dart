import 'package:flutter/material.dart';

import '../../data/repositories/catalog_repository.dart';
import '../../domain/models/service.dart';

class HomeController extends ChangeNotifier {
  HomeController({CatalogRepository? repository})
    : _repository = repository ?? CatalogRepository();

  final CatalogRepository _repository;
  List<PetService> services = [];
  String? selectedService;
  bool isLoading = true;
  String? error;

  PetService? serviceOfType(String type) {
    for (final service in services) {
      if (service.type == type) return service;
    }
    return null;
  }

  Future<void> load({bool refresh = false}) async {
    isLoading = true;
    error = null;
    if (refresh) notifyListeners();
    try {
      services = await _repository.getServices(refresh: refresh);
    } catch (exception) {
      error = exception.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void selectService(String value) {
    selectedService = value;
    notifyListeners();
  }
}
