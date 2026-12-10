import 'package:carepet_mobile/presentation/screens/main_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('root Back asks before exit and Batal keeps the shell open', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: MainShell()));
    await tester.pump();

    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Yakin ingin keluar dari aplikasi?'), findsOneWidget);
    expect(find.text('Batal'), findsOneWidget);
    expect(find.text('Keluar'), findsOneWidget);

    await tester.tap(find.text('Batal'));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Yakin ingin keluar dari aplikasi?'), findsNothing);
    expect(find.text('Beranda'), findsOneWidget);
  });

  testWidgets('Keluar requests normal Android activity exit', (tester) async {
    var exitRequested = false;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'SystemNavigator.pop') exitRequested = true;
        return null;
      },
    );
    await tester.pumpWidget(const MaterialApp(home: MainShell()));
    await tester.pump();

    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Keluar'));
    await tester.pump(const Duration(milliseconds: 400));

    expect(exitRequested, isTrue);
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    );
  });

  testWidgets('A route above the shell does not trigger the root exit dialog', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: MainShell()));
    await tester.pump();
    final context = tester.element(find.byType(MainShell));
    Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: Text('Halaman tambahan')),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Halaman tambahan'), findsOneWidget);
    expect(find.byType(PopScope<Object?>), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Halaman tambahan'), findsOneWidget);
    expect(find.text('Yakin ingin keluar dari aplikasi?'), findsNothing);
  });
}
