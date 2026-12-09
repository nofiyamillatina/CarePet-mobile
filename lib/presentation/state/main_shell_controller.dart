import 'package:flutter/foundation.dart';

class MainShellController extends ChangeNotifier {
  int selectedTab = 0;
  String bookingService = 'grooming';
  int historyRefreshSignal = 0;

  void openTab(int index) {
    selectedTab = index;
    if (index == 2) historyRefreshSignal++;
    notifyListeners();
  }

  void openBooking(String service) {
    bookingService = service;
    selectedTab = 1;
    notifyListeners();
  }

  void openHistory() {
    selectedTab = 2;
    historyRefreshSignal++;
    notifyListeners();
  }
}
