import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:modul_12/api_service.dart';

/// `http.runWithClient` membuat semua pemanggilan `http.get/post/...` di dalam
/// blok tersebut memakai [MockClient], jadi test tidak butuh internet dan
/// ApiService tidak perlu diubah.
Future<T> withMock<T>(
  Future<http.Response> Function(http.Request req) handler,
  Future<T> Function() body,
) {
  return http.runWithClient(body, () => MockClient(handler));
}

void main() {
  const base = ApiService.baseUrl;

  test('fetchItems: GET baseUrl dan decode JSON list', () async {
    final items = await withMock((req) async {
      expect(req.method, 'GET');
      expect(req.url.toString(), base);
      return http.Response(
        jsonEncode([
          {'id': '1', 'title': 'A', 'description': 'a'},
        ]),
        200,
      );
    }, ApiService.fetchItems);

    expect(items, hasLength(1));
    expect(items.first['title'], 'A');
  });

  test('fetchItems: lempar Exception kalau status bukan 200', () async {
    await expectLater(
      withMock((_) async => http.Response('Not found', 404),
          ApiService.fetchItems),
      throwsA(isA<Exception>()),
    );
  });

  test('createItem: POST JSON dengan header Content-Type, sukses di 201',
      () async {
    await withMock((req) async {
      expect(req.method, 'POST');
      expect(req.url.toString(), base);
      expect(req.headers['Content-Type'], startsWith('application/json'));
      expect(jsonDecode(req.body), {'title': 'T', 'description': 'D'});
      return http.Response(req.body, 201);
    }, () => ApiService.createItem('T', 'D'));
  });

  test('createItem: status 200 dianggap gagal (harus 201)', () async {
    await expectLater(
      withMock((_) async => http.Response('{}', 200),
          () => ApiService.createItem('T', 'D')),
      throwsA(isA<Exception>()),
    );
  });

  test('updateItem: PUT ke baseUrl/id', () async {
    await withMock((req) async {
      expect(req.method, 'PUT');
      expect(req.url.toString(), '$base/7');
      expect(jsonDecode(req.body), {'title': 'Baru', 'description': 'Desk'});
      return http.Response(req.body, 200);
    }, () => ApiService.updateItem('7', 'Baru', 'Desk'));
  });

  test('deleteItem: DELETE ke baseUrl/id, gagal kalau 404', () async {
    await withMock((req) async {
      expect(req.method, 'DELETE');
      expect(req.url.toString(), '$base/7');
      return http.Response('{}', 200);
    }, () => ApiService.deleteItem('7'));

    await expectLater(
      withMock((_) async => http.Response('Not found', 404),
          () => ApiService.deleteItem('99')),
      throwsA(isA<Exception>()),
    );
  });
}
