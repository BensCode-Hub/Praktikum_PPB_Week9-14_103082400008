import 'dart:convert';

import 'package:http/http.dart' as http;

/// Semua operasi CRUD ke REST API dikumpulkan di satu class ini
/// supaya UI (main.dart) tidak perlu tahu detail HTTP-nya.
class ApiService {
  // URL dari modul: https://68bb0a3384055bce63f0f8da.mockapi.io/api/v1/modul11
  // (per Desember 2026 endpoint itu sudah 404), jadi diganti dengan
  // project MockAPI sendiri: resource `modul12` (field: title, description).
  //
  // [tambahan] Nilainya bisa diganti tanpa mengubah kode, contoh:
  //   flutter run --dart-define=BASE_URL=http://localhost:3000/modul12
  // Kalau tidak di-set, dipakai defaultValue di bawah.
  static const String baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: "https://6b0e77619c7de9cee40641b5.mockapi.io/api/v1/modul12",
  );

  // READ -> GET /modul11
  static Future<List<dynamic>> fetchItems() async {
    final response = await http.get(Uri.parse(baseUrl));
    if (response.statusCode == 200) {
      // body berupa string JSON "[{...}, {...}]" -> diubah jadi List<dynamic>
      return jsonDecode(response.body);
    } else {
      throw Exception("Gagal mengambil data");
    }
  }

  // CREATE -> POST /modul11  (server membalas 201 Created)
  static Future<void> createItem(String title, String description) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"title": title, "description": description}),
    );
    if (response.statusCode != 201) {
      throw Exception("Gagal membuat data");
    }
  }

  // UPDATE -> PUT /modul11/{id}
  static Future<void> updateItem(
    String id,
    String title,
    String description,
  ) async {
    final response = await http.put(
      Uri.parse("$baseUrl/$id"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"title": title, "description": description}),
    );
    if (response.statusCode != 200) {
      throw Exception("Gagal mengupdate data");
    }
  }

  // DELETE -> DELETE /modul11/{id}
  static Future<void> deleteItem(String id) async {
    final response = await http.delete(Uri.parse("$baseUrl/$id"));
    if (response.statusCode != 200) {
      throw Exception("Gagal menghapus data");
    }
  }
}
