import 'package:flutter/material.dart';

import '../../core/carepet_design.dart';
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
        BookingScreen(
          selection: _state.bookingService,
          onViewHistory: _state.openHistory,
        ),
        HistoryScreen(refreshSignal: _state.historyRefreshSignal),
        const AccountScreen(),
      ];
      return Scaffold(
        body: IndexedStack(index: _state.selectedTab, children: pages),
        bottomNavigationBar: _CarePetBottomNav(
          selectedIndex: _state.selectedTab,
          onSelect: _state.openTab,
        ),
      );
    },
  );
}

class _CarePetBottomNav extends StatelessWidget {
  const _CarePetBottomNav({
    required this.selectedIndex,
    required this.onSelect,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;

  static const _items = [
    (
      label: 'Beranda',
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
    ),
    (
      label: 'Booking',
      icon: Icons.calendar_today_outlined,
      activeIcon: Icons.calendar_month_rounded,
    ),
    (
      label: 'Riwayat',
      icon: Icons.history_rounded,
      activeIcon: Icons.history_rounded,
    ),
    (
      label: 'Akun',
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: CarePetColors.ink,
        border: Border(
          top: BorderSide(color: CarePetColors.prussian, width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.15,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final narrow = constraints.maxWidth < 360;
              final iconSize = narrow ? 20.0 : 22.0;
              final fontSize = narrow ? 11.0 : 12.0;
              return Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: narrow ? 4 : 8,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    for (var i = 0; i < _items.length; i++)
                      Expanded(
                        child: _NavTabItem(
                          label: _items[i].label,
                          icon: selectedIndex == i
                              ? _items[i].activeIcon
                              : _items[i].icon,
                          active: selectedIndex == i,
                          iconSize: iconSize,
                          fontSize: fontSize,
                          onTap: () => onSelect(i),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _NavTabItem extends StatelessWidget {
  const _NavTabItem({
    required this.label,
    required this.icon,
    required this.active,
    required this.iconSize,
    required this.fontSize,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool active;
  final double iconSize;
  final double fontSize;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
              decoration: BoxDecoration(
                color: active ? CarePetColors.dusk : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                icon,
                size: iconSize,
                color: active ? CarePetColors.white : CarePetColors.denim,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                color: active ? CarePetColors.white : CarePetColors.denim,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
