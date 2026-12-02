import 'package:flutter/foundation.dart';

class MainShellController extends ChangeNotifier {
  int selectedTab = 0;
  String bookingService = 'grooming';

  void openTab(int index) {
    selectedTab = index;
    notifyListeners();
  }

  void openBooking(String service) {
    bookingService = service;
    selectedTab = 1;
    notifyListeners();
  }
}
