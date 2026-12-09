import 'package:flutter/material.dart';

import '../state/main_shell_controller.dart';
import 'account_screen.dart';
import 'booking_screen.dart';
import 'history_screen.dart';
import 'home_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final _state = MainShellController();
  int _historyRefreshKey = 0;

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  Future<void> _openBookingFlow(String mode) async {
    final goToHistory = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => BookingScreen(selection: mode)),
    );
    if (!mounted) return;
    setState(() => _historyRefreshKey++);
    if (goToHistory == true) {
      _state.openTab(1);
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _state,
    builder: (context, _) {
      final pages = [
        HomeScreen(
          selectedTab: _state.selectedTab,
          onSelectTab: _state.openTab,
          onBook: _openBookingFlow,
        ),
        HistoryScreen(
          selectedTab: _state.selectedTab,
          onSelectTab: _state.openTab,
          refreshSignal: _historyRefreshKey,
        ),
        AccountScreen(
          selectedTab: _state.selectedTab,
          onSelectTab: _state.openTab,
        ),
      ];
      return Scaffold(
        body: IndexedStack(index: _state.selectedTab, children: pages),
      );
    },
  );
}
