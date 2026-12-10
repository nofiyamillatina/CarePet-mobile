import 'package:carepet_mobile/core/carepet_design.dart';
import 'package:carepet_mobile/presentation/widgets/carepet_bottom_nav.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows three labeled destinations and updates active indicator', (
    tester,
  ) async {
    var selectedIndex = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) => Scaffold(
            bottomNavigationBar: CarePetBottomNav(
              selectedIndex: selectedIndex,
              onSelect: (index) => setState(() => selectedIndex = index),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Booking'), findsOneWidget);
    expect(find.text('Akun'), findsOneWidget);
    expect(find.byIcon(Icons.home_rounded), findsOneWidget);
    expect(find.byIcon(Icons.calendar_today_outlined), findsOneWidget);
    expect(find.byIcon(Icons.person_outline_rounded), findsOneWidget);
    expect(find.text('Riwayat'), findsNothing);

    await tester.tap(find.text('Akun'));
    await tester.pumpAndSettle();

    expect(selectedIndex, 2);
    expect(find.byIcon(Icons.person_rounded), findsOneWidget);
    expect(
      tester.widget<Icon>(find.byIcon(Icons.person_rounded)).color,
      CarePetColors.white,
    );
  });
}
