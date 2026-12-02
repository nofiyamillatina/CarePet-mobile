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
    this.animalConditionReason = '',
    this.rejectionReason = '',
  });

  final int? id;
  final String status;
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
}
