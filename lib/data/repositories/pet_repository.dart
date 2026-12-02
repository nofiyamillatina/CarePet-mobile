import '../../core/errors/app_exception.dart';
import '../../core/network/api_client.dart';
import '../../domain/models/pet.dart';

class PetRepository {
  PetRepository({ApiClient? api}) : _api = api ?? ApiClient();
  final ApiClient _api;
  static List<Pet>? _cache;

  Future<List<Pet>> list({bool refresh = false}) async {
    if (!refresh && _cache != null) return _cache!;
    final response = await _api.get('/pets', authenticated: true);
    final raw = response is Map ? response['data'] : null;
    if (raw is! List) {
      throw const AppException(
        'Format daftar hewan dari server tidak dikenali.',
      );
    }
    _cache = raw
        .whereType<Map>()
        .map((item) => _mapPet(Map<String, dynamic>.from(item)))
        .where((pet) => pet.id > 0)
        .toList(growable: false);
    return _cache!;
  }

  Future<Pet> save({
    Pet? existing,
    required Map<String, dynamic> fields,
  }) async {
    final result = existing == null
        ? await _api.post('/pets', fields, authenticated: true)
        : await _api.patch('/pets/${existing.id}', fields, authenticated: true);
    final raw = result['data'];
    if (raw is! Map) {
      throw const AppException(
        'Server tidak mengirim data hewan yang tersimpan.',
      );
    }
    final pet = _mapPet(Map<String, dynamic>.from(raw));
    _cache = null;
    return pet;
  }

  Pet _mapPet(Map<String, dynamic> json) => Pet(
    id: int.tryParse('${json['id']}') ?? 0,
    name: json['name']?.toString() ?? '',
    species: json['species']?.toString() ?? '',
    breed: json['breed']?.toString() ?? '',
    age: int.tryParse('${json['age']}'),
    specialNotes: json['special_notes']?.toString() ?? '',
  );
}
