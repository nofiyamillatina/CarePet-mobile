import 'package:flutter/foundation.dart';

class MainShellController extends ChangeNotifier {
  int selectedTab = 0;

  void openTab(int index) {
    selectedTab = index;
    notifyListeners();
  }
}
