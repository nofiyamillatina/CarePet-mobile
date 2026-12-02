import 'package:flutter/foundation.dart';

import '../../core/errors/app_exception.dart';
import '../../data/repositories/pet_repository.dart';
import '../../domain/models/pet.dart';

class PetFormController extends ChangeNotifier {
  PetFormController({PetRepository? repository})
    : _repository = repository ?? PetRepository();

  final PetRepository _repository;
  bool isSaving = false;
  String? error;
  Map<String, String> fieldErrors = {};

  void clearFieldError(String field) {
    if (fieldErrors.remove(field) != null) notifyListeners();
  }

  void clearFieldErrors() {
    fieldErrors = {};
    error = null;
  }

  Future<Pet?> save({
    required Pet? existing,
    required String name,
    required String species,
    required String breed,
    required String age,
    required String specialNotes,
  }) async {
    isSaving = true;
    error = null;
    fieldErrors = {};
    notifyListeners();
    final fields = <String, dynamic>{
      'name': name.trim(),
      'species': species.trim(),
      'breed': breed.trim().isEmpty ? null : breed.trim(),
      'age': age.trim().isEmpty ? null : int.tryParse(age.trim()),
    };
    if (existing == null) {
      fields['special_notes'] = specialNotes.trim().isEmpty
          ? null
          : specialNotes.trim();
    } else if (specialNotes.trim().isNotEmpty) {
      fields['special_notes'] = specialNotes.trim();
    }
    try {
      return await _repository.save(existing: existing, fields: fields);
    } on AppException catch (exception) {
      error = exception.message;
      fieldErrors = exception.fieldErrors;
    } catch (_) {
      error = 'Data hewan gagal disimpan. Periksa koneksi lalu coba lagi.';
    } finally {
      isSaving = false;
      notifyListeners();
    }
    return null;
  }
}
