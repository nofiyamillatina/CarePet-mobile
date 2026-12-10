import 'package:carepet_mobile/data/repositories/catalog_repository.dart';
import 'package:carepet_mobile/domain/models/service.dart';
import 'package:carepet_mobile/presentation/screens/home_screen.dart';
import 'package:carepet_mobile/presentation/state/home_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeCatalogRepository extends CatalogRepository {
  @override
  Future<List<PetService>> getServices({bool refresh = false}) async => const [];
}

void main() {
  testWidgets('service selection stays on Home until the booking button is tapped', (
    tester,
  ) async {
    final controller = HomeController(repository: _FakeCatalogRepository())
      ..services = const [
        PetService(
          id: 1,
          name: 'Grooming',
          type: 'grooming',
          description: '',
          capacity: 3,
        ),
        PetService(
          id: 2,
          name: 'Penitipan',
          type: 'boarding',
          description: '',
          capacity: 10,
        ),
        PetService(
          id: 3,
          name: 'Gabungan',
          type: 'combo',
          description: '',
          capacity: 3,
        ),
      ]
      ..isLoading = false;
    final openedBookings = <String>[];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HomeScreen(
            controller: controller,
            onBook: openedBookings.add,
          ),
        ),
      ),
    );

    await tester.ensureVisible(find.text('Cek Jadwal & Booking'));
    await tester.tap(find.text('Cek Jadwal & Booking'));
    await tester.pump();
    expect(openedBookings, isEmpty);
    expect(find.text('Pilih layanan terlebih dahulu.'), findsOneWidget);

    await tester.tap(find.text('Penitipan'));
    await tester.pump();
    expect(controller.selectedService, 'boarding');
    expect(openedBookings, isEmpty);

    await tester.ensureVisible(find.text('Cek Jadwal & Booking'));
    await tester.tap(find.text('Cek Jadwal & Booking'));
    await tester.pump();
    expect(openedBookings, ['boarding']);

    controller.dispose();
  });
}
