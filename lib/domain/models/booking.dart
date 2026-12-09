import 'pet.dart';
import 'availability.dart';

class NightAvailability {
  const NightAvailability(this.date, this.availability);
  final DateTime date;
  final Availability availability;
}

class BookingRecord {
  const BookingRecord({
    required this.id,
    required this.status,
    this.bookingCode = '',
    this.animalConditionReason = '',
    this.rejectionReason = '',
  });

  final int? id;
  final String status;
  final String bookingCode;
  final String animalConditionReason;
  final String rejectionReason;
}

class BookingReceipt {
  const BookingReceipt({
    required this.pet,
    required this.mode,
    required this.bookings,
    required this.groomingDate,
    required this.groomingTime,
    required this.boardingStart,
    required this.boardingEnd,
    required this.condition,
  });

  final Pet pet;
  final String mode;
  final List<BookingRecord> bookings;
  final DateTime groomingDate;
  final String? groomingTime;
  final DateTime boardingStart;
  final DateTime boardingEnd;
  final String condition;

  String get displayCode {
    final first = bookings.firstOrNull;
    if (first != null && first.bookingCode.isNotEmpty) {
      return first.bookingCode;
    }
    final id = first?.id;
    if (id == null) return 'Belum tersedia';
    final date = mode == 'boarding' ? boardingStart : groomingDate;
    final yy = (date.year % 100).toString().padLeft(2, '0');
    final mm = date.month.toString().padLeft(2, '0');
    final dd = date.day.toString().padLeft(2, '0');
    return 'CP-$yy$mm$dd-${id.toString().padLeft(3, '0')}';
  }
}
