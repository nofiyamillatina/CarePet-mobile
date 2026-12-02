class GroomingSlot {
  const GroomingSlot({
    required this.time,
    required this.remaining,
    required this.capacity,
    required this.available,
  });

  final String time;
  final int remaining;
  final int capacity;
  final bool available;
}

class Availability {
  const Availability({
    this.groomingSlots = const [],
    this.remaining = 0,
    this.capacity = 0,
    this.isBoarding = false,
  });

  final List<GroomingSlot> groomingSlots;
  final int remaining;
  final int capacity;
  final bool isBoarding;
}
