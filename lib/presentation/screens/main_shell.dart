import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/main_shell_controller.dart';
import '../widgets/carepet_bottom_nav.dart';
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
  final _scaffoldKey = GlobalKey();
  VoidCallback? _bookingDetailBackAction;
  bool _exitDialogVisible = false;

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  void _onBookingDetailChanged(bool visible, VoidCallback? onBack) {
    _bookingDetailBackAction = onBack;
    _state.setBookingDetailVisible(visible);
  }

  void _handleSystemBack() {
    final result = _state.handleBack(
      onBookingDetailBack: _bookingDetailBackAction,
    );
    if (result == MainShellBackResult.exit) _confirmExit();
  }

  Future<void> _confirmExit() async {
    if (_exitDialogVisible) return;
    _exitDialogVisible = true;
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Yakin ingin keluar dari aplikasi?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    _exitDialogVisible = false;
    if (shouldExit == true) await SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _state,
    builder: (context, _) {
      final isCurrentRoute = ModalRoute.of(context)?.isCurrent ?? true;
      final pages = [
        HomeScreen(onBook: _state.openBooking),
        BookingScreen(
          selection: _state.bookingService,
          onViewHistory: _state.openHistory,
          onDetailStateChanged: _onBookingDetailChanged,
        ),
        const AccountScreen(),
        HistoryScreen(refreshSignal: _state.historyRefreshSignal),
      ];
      final scaffold = Scaffold(
        key: _scaffoldKey,
        body: IndexedStack(
          index: _state.showHistory ? 3 : _state.selectedTab,
          children: pages,
        ),
        bottomNavigationBar: CarePetBottomNav(
          selectedIndex: _state.selectedTab,
          onSelect: _state.openTab,
        ),
      );
      if (!isCurrentRoute) return scaffold;
      return PopScope<Object?>(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop) _handleSystemBack();
        },
        child: scaffold,
      );
    },
  );
}
