class BookingHistoryItem {
  const BookingHistoryItem({
    required this.id,
    required this.petName,
    required this.serviceName,
    required this.startDate,
    required this.status,
    this.endDate,
    this.timeSlot,
  });

  final int id;
  final String petName;
  final String serviceName;
  final DateTime? startDate;
  final DateTime? endDate;
  final String? timeSlot;
  final String status;

  factory BookingHistoryItem.fromJson(Map<String, dynamic> json) {
    final pet = json['pet'];
    final service = json['service'];
    return BookingHistoryItem(
      id: int.tryParse('${json['id']}') ?? 0,
      petName: pet is Map ? pet['name']?.toString() ?? 'Hewan' : 'Hewan',
      serviceName: service is Map
          ? service['name']?.toString() ?? 'Layanan'
          : 'Layanan',
      startDate: DateTime.tryParse(json['start_date']?.toString() ?? ''),
      endDate: DateTime.tryParse(json['end_date']?.toString() ?? ''),
      timeSlot: _readTime(json['time_slot']),
      status: json['status']?.toString() ?? 'Tidak diketahui',
    );
  }

  static String? _readTime(dynamic raw) {
    if (raw == null || raw.toString().isEmpty) return null;
    final value = raw.toString();
    return value.length >= 5 ? value.substring(0, 5) : value;
  }
}
