import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:week_9/main.dart';

void main() {
  testWidgets('hitung lalu hapus semua riwayat', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.enterText(find.byType(TextFormField).first, '4');
    await tester.enterText(find.byType(TextFormField).last, '2');
    await tester.tap(find.text('+'));
    await tester.pumpAndSettle(const Duration(seconds: 4));
    expect(find.text('1 item'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.delete_sweep));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle(const Duration(seconds: 4));
    expect(find.text('0 item'), findsOneWidget);
  });
}
