import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:modul_10/image_picker/main.dart';

void main() {
  testWidgets('tampilan awal image picker', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ImagePickerExample()));

    expect(find.text('Belum ada gambar'), findsOneWidget);
    expect(find.byIcon(Icons.photo), findsOneWidget);
    expect(find.byIcon(Icons.camera_alt), findsOneWidget);
  });
}
