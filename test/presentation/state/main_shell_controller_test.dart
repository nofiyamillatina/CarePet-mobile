import 'package:flutter_test/flutter_test.dart';

import 'package:carepet_mobile/presentation/state/main_shell_controller.dart';

void main() {
  group('MainShellController', () {
    test('Booking navigation opens history while other tabs show their pages', () {
      final controller = MainShellController();

      controller.openTab(1);
      expect(controller.selectedTab, 1);
      expect(controller.showHistory, isTrue);
      expect(controller.historyRefreshSignal, 1);

      controller.openTab(2);
      expect(controller.selectedTab, 2);
      expect(controller.showHistory, isFalse);
      expect(controller.popPrevious(), isTrue);
      expect(controller.showHistory, isTrue);
      expect(controller.popPrevious(), isTrue);
      expect(controller.selectedTab, 0);
      expect(controller.showHistory, isFalse);
    });

    test('Back from history restores the previous booking form and service', () {
      final controller = MainShellController();

      controller.openBooking('combo');
      controller.openHistory();
      expect(controller.selectedTab, 1);
      expect(controller.showHistory, isTrue);
      expect(controller.bookingService, 'combo');

      expect(controller.popPrevious(), isTrue);
      expect(controller.selectedTab, 1);
      expect(controller.showHistory, isFalse);
      expect(controller.bookingService, 'combo');
      expect(controller.popPrevious(), isTrue);
      expect(controller.selectedTab, 0);
    });

    test('Back closes booking detail before returning from the booking form', () {
      final controller = MainShellController()..openBooking('grooming');
      controller.setBookingDetailVisible(true);

      final detailBack = controller.handleBack(
        onBookingDetailBack: () => controller.setBookingDetailVisible(false),
      );
      expect(detailBack, MainShellBackResult.bookingDetail);
      expect(controller.isBookingFormVisible, isTrue);
      expect(controller.bookingDetailVisible, isFalse);

      expect(controller.handleBack(), MainShellBackResult.previousPage);
      expect(controller.selectedTab, 0);
      expect(controller.showHistory, isFalse);
    });

    test('only a root destination asks the shell to confirm exit', () {
      final controller = MainShellController();
      expect(controller.handleBack(), MainShellBackResult.exit);

      controller.openTab(2);
      expect(controller.handleBack(), MainShellBackResult.previousPage);
      expect(controller.selectedTab, 0);
    });
  });
}
