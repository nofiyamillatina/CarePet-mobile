class BookingHistoryItem {
  const BookingHistoryItem({
    required this.id,
    required this.petName,
    required this.serviceName,
    required this.startDate,
    required this.status,
    this.bookingCode = '',
    this.petSpecies = '',
    this.petBreed = '',
    this.serviceType = '',
    this.endDate,
    this.timeSlot,
    this.animalConditionReason = '',
    this.rejectionReason = '',
    this.bookingGroupIds = const [],
  });

  final int id;
  final String bookingCode;
  final String petName;
  final String petSpecies;
  final String petBreed;
  final String serviceName;
  final String serviceType;
  final DateTime? startDate;
  final DateTime? endDate;
  final String? timeSlot;
  final String status;
  final String animalConditionReason;
  final String rejectionReason;
  final List<int> bookingGroupIds;

  List<int> get cancellationIds => {id, ...bookingGroupIds}.toList();

  String get displayCode {
    if (bookingCode.isNotEmpty) return bookingCode;
    final date = startDate ?? DateTime.now();
    final yy = (date.year % 100).toString().padLeft(2, '0');
    final mm = date.month.toString().padLeft(2, '0');
    final dd = date.day.toString().padLeft(2, '0');
    return 'CP-$yy$mm$dd-${id.toString().padLeft(3, '0')}';
  }

  String get petSubtitle => [
        petSpecies,
        petBreed,
      ].where((part) => part.isNotEmpty).join(' · ');

  factory BookingHistoryItem.fromJson(Map<String, dynamic> json) {
    final pet = json['pet'];
    final service = json['service'];
    return BookingHistoryItem(
      id: int.tryParse('${json['id']}') ?? 0,
      bookingCode: json['booking_code']?.toString() ?? '',
      petName: pet is Map ? pet['name']?.toString() ?? 'Hewan' : 'Hewan',
      petSpecies: pet is Map ? pet['species']?.toString() ?? '' : '',
      petBreed: pet is Map ? pet['breed']?.toString() ?? '' : '',
      serviceName: service is Map
          ? service['name']?.toString() ?? 'Layanan'
          : 'Layanan',
      serviceType: service is Map ? service['type']?.toString() ?? '' : '',
      startDate: DateTime.tryParse(json['start_date']?.toString() ?? ''),
      endDate: DateTime.tryParse(json['end_date']?.toString() ?? ''),
      timeSlot: _readTime(json['time_slot']),
      status: json['status']?.toString() ?? 'In Progress',
      animalConditionReason:
          json['animal_condition_reason']?.toString() ?? '',
      rejectionReason: json['rejection_reason']?.toString() ?? '',
      bookingGroupIds: json['booking_group_ids'] is List
          ? (json['booking_group_ids'] as List)
                .map((value) => int.tryParse('$value'))
                .whereType<int>()
                .toList(growable: false)
          : const [],
    );
  }

  static String? _readTime(dynamic raw) {
    if (raw == null || raw.toString().isEmpty) return null;
    final value = raw.toString();
    return value.length >= 5 ? value.substring(0, 5) : value;
  }
}
