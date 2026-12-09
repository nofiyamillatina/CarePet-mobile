import 'package:flutter/material.dart';

import 'account_screen.dart';
import 'booking_screen.dart';
import 'history_screen.dart';
import 'home_screen.dart';
import '../state/main_shell_controller.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final _state = MainShellController();

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _state,
    builder: (context, _) {
      final pages = [
        HomeScreen(onBook: _state.openBooking),
        BookingScreen(selection: _state.bookingService),
        const HistoryScreen(),
        const AccountScreen(),
      ];
      return Scaffold(
        body: IndexedStack(index: _state.selectedTab, children: pages),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _state.selectedTab,
          onDestinationSelected: _state.openTab,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Beranda',
            ),
            NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined),
              selectedIcon: Icon(Icons.calendar_month),
              label: 'Booking',
            ),
            NavigationDestination(
              icon: Icon(Icons.history_outlined),
              selectedIcon: Icon(Icons.history),
              label: 'Riwayat',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Akun',
            ),
          ],
        ),
      );
    },
  );
}
