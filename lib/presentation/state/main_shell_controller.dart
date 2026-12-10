import 'package:flutter/foundation.dart';

class MainShellLocation {
  const MainShellLocation({
    required this.selectedTab,
    required this.showHistory,
    required this.bookingService,
  });

  final int selectedTab;
  final bool showHistory;
  final String bookingService;

  bool sameAs(MainShellLocation other) =>
      selectedTab == other.selectedTab &&
      showHistory == other.showHistory &&
      bookingService == other.bookingService;
}

enum MainShellBackResult { bookingDetail, previousPage, exit }

class MainShellController extends ChangeNotifier {
  int selectedTab = 0;
  bool showHistory = false;
  String bookingService = 'grooming';
  int historyRefreshSignal = 0;
  bool bookingDetailVisible = false;

  final List<MainShellLocation> _backStack = [];

  bool get canGoBack => _backStack.isNotEmpty;

  bool get isBookingFormVisible => selectedTab == 1 && !showHistory;

  void openTab(int index) {
    if (index == 1) {
      openHistory();
      return;
    }

    _navigateTo(
      MainShellLocation(
        selectedTab: index,
        showHistory: false,
        bookingService: bookingService,
      ),
    );
  }

  void openBooking(String service) {
    _navigateTo(
      MainShellLocation(
        selectedTab: 1,
        showHistory: false,
        bookingService: service,
      ),
    );
  }

  void openHistory() {
    _navigateTo(
      MainShellLocation(
        selectedTab: 1,
        showHistory: true,
        bookingService: bookingService,
      ),
    );
    historyRefreshSignal++;
    notifyListeners();
  }

  void setBookingDetailVisible(bool visible) {
    bookingDetailVisible = visible;
    notifyListeners();
  }

  bool popPrevious() {
    if (_backStack.isEmpty) return false;
    _restore(_backStack.removeLast());
    if (showHistory) historyRefreshSignal++;
    notifyListeners();
    return true;
  }

  MainShellBackResult handleBack({VoidCallback? onBookingDetailBack}) {
    if (isBookingFormVisible && bookingDetailVisible) {
      onBookingDetailBack?.call();
      return MainShellBackResult.bookingDetail;
    }
    if (popPrevious()) return MainShellBackResult.previousPage;
    return MainShellBackResult.exit;
  }

  void _navigateTo(MainShellLocation target) {
    final current = MainShellLocation(
      selectedTab: selectedTab,
      showHistory: showHistory,
      bookingService: bookingService,
    );
    if (current.sameAs(target)) return;
    _backStack.add(current);
    _restore(target);
    notifyListeners();
  }

  void _restore(MainShellLocation location) {
    selectedTab = location.selectedTab;
    showHistory = location.showHistory;
    bookingService = location.bookingService;
  }
}
