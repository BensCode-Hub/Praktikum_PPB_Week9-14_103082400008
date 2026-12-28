import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:modul_12/api_service.dart';
import 'package:modul_12/main.dart';

/// Server palsu di memori yang meniru perilaku MockAPI.
MockClient fakeApi(List<Map<String, dynamic>> db) {
  var nextId = db.length + 1;
  return MockClient((req) async {
    final baseLen = Uri.parse(ApiService.baseUrl).pathSegments.length;
    final segs = req.url.pathSegments;
    final id = segs.length > baseLen ? segs.last : null;
    switch (req.method) {
      case 'GET':
        return http.Response(jsonEncode(db), 200);
      case 'POST':
        final item = <String, dynamic>{
          'id': '${nextId++}',
          ...jsonDecode(req.body) as Map<String, dynamic>,
        };
        db.add(item);
        return http.Response(jsonEncode(item), 201);
      case 'PUT':
        final item = db.firstWhere((e) => e['id'] == id);
        item.addAll(jsonDecode(req.body));
        return http.Response(jsonEncode(item), 200);
      case 'DELETE':
        db.removeWhere((e) => e['id'] == id);
        return http.Response('{}', 200);
    }
    return http.Response('Not found', 404);
  });
}

void main() {
  testWidgets('Read, Create, Update, Delete lewat UI', (tester) async {
    final db = <Map<String, dynamic>>[
      {'id': '1', 'title': 'Item Awal', 'description': 'dari server'},
    ];

    await http.runWithClient(() async {
      await tester.pumpWidget(const MaterialApp(home: HomePage()));
      await tester.pumpAndSettle();

      // READ
      expect(find.text('Item Awal'), findsOneWidget);
      expect(find.text('dari server'), findsOneWidget);

      // CREATE: tombol + -> isi form -> Simpan
      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
      expect(find.text('Tambah Item'), findsOneWidget);
      await tester.enterText(find.widgetWithText(TextField, 'Title'), 'Baru');
      await tester.enterText(
          find.widgetWithText(TextField, 'Description'), 'Desk baru');
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();
      expect(find.text('Baru'), findsOneWidget);
      expect(db, hasLength(2));

      // UPDATE: ikon edit pada item pertama, form terisi data lama
      await tester.tap(find.byIcon(Icons.edit).first);
      await tester.pumpAndSettle();
      expect(find.text('Edit Item'), findsOneWidget);
      expect(find.widgetWithText(TextField, 'Item Awal'), findsOneWidget);
      await tester.enterText(
          find.widgetWithText(TextField, 'Item Awal'), 'Item Diubah');
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();
      expect(find.text('Item Diubah'), findsOneWidget);
      expect(find.text('Item Awal'), findsNothing);

      // DELETE: hapus semua -> list kosong
      while (find.byIcon(Icons.delete).evaluate().isNotEmpty) {
        await tester.tap(find.byIcon(Icons.delete).first);
        await tester.pumpAndSettle();
      }
      expect(find.byType(ListTile), findsNothing);
      expect(db, isEmpty);
    }, () => fakeApi(db));
  });

  testWidgets('Error dari API ditampilkan di SnackBar', (tester) async {
    await http.runWithClient(() async {
      await tester.pumpWidget(const MaterialApp(home: HomePage()));
      await tester.pumpAndSettle();
      expect(find.text('Gagal mengambil data'), findsOneWidget);
    }, () => MockClient((_) async => http.Response('Not found', 404)));
  });
}
