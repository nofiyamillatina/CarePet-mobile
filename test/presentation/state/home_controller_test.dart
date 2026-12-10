import 'package:carepet_mobile/data/repositories/catalog_repository.dart';
import 'package:carepet_mobile/domain/models/service.dart';
import 'package:carepet_mobile/presentation/state/home_controller.dart';
import 'package:flutter_test/flutter_test.dart';

class _EmptyCatalogRepository extends CatalogRepository {
  @override
  Future<List<PetService>> getServices({bool refresh = false}) async => [];
}

void main() {
  test('requires an explicit service selection and replaces the selection', () {
    final controller = HomeController(repository: _EmptyCatalogRepository());

    expect(controller.selectedService, isNull);

    controller.selectService('grooming');
    expect(controller.selectedService, 'grooming');

    controller.selectService('combo');
    expect(controller.selectedService, 'combo');

    controller.dispose();
  });
}
