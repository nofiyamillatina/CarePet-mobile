class PetService {
  const PetService({
    required this.id,
    required this.name,
    required this.type,
    required this.description,
    required this.capacity,
  });

  final int id;
  final String name;
  final String type;
  final String description;
  final int capacity;

  bool get isGrooming => type == 'grooming';
}
