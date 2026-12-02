import 'package:flutter/foundation.dart';

@immutable
class Pet {
  const Pet({
    required this.id,
    required this.name,
    required this.species,
    this.breed = '',
    this.age,
    this.specialNotes = '',
  });

  final int id;
  final String name;
  final String species;
  final String breed;
  final int? age;
  final String specialNotes;

  String get subtitle =>
      [species, breed].where((part) => part.isNotEmpty).join(' · ');
}
