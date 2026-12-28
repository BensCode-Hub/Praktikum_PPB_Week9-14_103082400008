# Modul 12: Data Storage (Bagian II), CRUD pakai package `http`

Aplikasi Flutter yang menampilkan, menambah, mengedit, dan menghapus data dari REST API
(MockAPI) memakai package [`http`](https://pub.dev/packages/http).

## Struktur file

| File | Isi |
|---|---|
| `lib/api_service.dart` | Class `ApiService`: 4 method CRUD (`fetchItems`, `createItem`, `updateItem`, `deleteItem`) |
| `lib/main.dart` | UI: `ListView` + dialog form + tombol edit/hapus |
| `test/api_service_test.dart` | Unit test `ApiService` pakai `MockClient` (tanpa internet) |
| `test/widget_test.dart` | Widget test alur Create → Read → Update → Delete lewat UI |
| `tool/mock_server.py` | Server tiruan MockAPI lokal (cadangan kalau endpoint modul mati) |
| `android/.../AndroidManifest.xml` | + izin `INTERNET` |
| `macos/Runner/*.entitlements` | + `com.apple.security.network.client` |

## Cara menjalankan

> **Penting:** URL di modul (`https://68bb0a3384055bce63f0f8da.mockapi.io/api/v1/modul11`)
> per 1 Des 2026 membalas **404 Not found**, jadi app akan menampilkan SnackBar
> "Gagal mengambil data" kalau dijalankan apa adanya. Pakai salah satu opsi di bawah.

Di laptop ini belum ada Xcode dan emulator Android, jadi target yang bisa dipakai adalah **Chrome**.

### Opsi A: buat MockAPI sendiri (paling mirip modul)
1. Buka <https://mockapi.io>, login, lalu **New Project** (isi API prefix `/api/v1`).
2. **New Resource** bernama `modul12`, schema: `title` (String) dan `description` (String).
3. Salin endpoint-nya, contoh `https://xxxxxxxx.mockapi.io/api/v1/modul12`.
4. Jalankan:
   ```bash
   flutter run -d chrome --dart-define=BASE_URL=https://xxxxxxxx.mockapi.io/api/v1/modul12
   ```
   (atau ganti `defaultValue` di `lib/api_service.dart` supaya cukup `flutter run`).

### Opsi B: server lokal (tanpa akun, tanpa internet)
```bash
# terminal 1
python3 tool/mock_server.py

# terminal 2
flutter run -d chrome --dart-define=BASE_URL=http://localhost:3000/modul12
```
Untuk emulator Android, ganti `localhost` dengan `10.0.2.2`.

### Menjalankan test
```bash
flutter test      # 8 test: 6 unit test ApiService + 2 widget test
flutter analyze   # harus "No issues found!"
```

## Perbedaan dengan kode di modul (dan alasannya)

| Di modul | Di sini | Kenapa |
|---|---|---|
| File disebut `sql_helper.dart`, lalu di-import `package:modul_app/http_service.dart` | `lib/api_service.dart`, import `package:modul_12/api_service.dart` | Nama di modul tidak konsisten (sisa salinan Modul 11). Nama package = `name` di `pubspec.yaml`. |
| `const HomePage({Key? key}) : super(key: key)` | `const HomePage({super.key})` | Sintaks Dart 3 (super parameter), hasilnya sama. |
| Langsung `Navigator.of(context).pop()` setelah `await` | Cek `if (!mounted) return;` dulu | Setelah `await`, widget bisa sudah ditutup. Lint `use_build_context_synchronously`. |
| Tanpa `try/catch` | Error ditampilkan di `SnackBar` | Kalau API mati (seperti sekarang), user tahu ada masalah. |
| `Text(_items[index]['title'])` | `Text(_items[index]['title'] ?? '')` | Kalau field kosong (`null`) di server, `Text(null)` bikin crash. |
| Controller tidak di-`dispose` | Ada `dispose()` | Mencegah memory leak. |
| `baseUrl` ditulis langsung | `String.fromEnvironment('BASE_URL', defaultValue: ...)` | URL bisa diganti lewat `--dart-define` tanpa edit kode. |
| AppBar "CRUD MockAPI Modul 11" | "Modul 12" | Salah ketik di modul. |

Semua tambahan ditandai komentar `// [tambahan]` di kode.

---

## Catatan belajar

### 1. CRUD ↔ HTTP method ↔ status code

| Operasi | Method | URL | Body | Status sukses (MockAPI) | Method di `ApiService` |
|---|---|---|---|---|---|
| **R**ead | `GET` | `/modul12` | – | `200 OK` | `fetchItems()` |
| **C**reate | `POST` | `/modul12` | JSON data baru | `201 Created` | `createItem()` |
| **U**pdate | `PUT` | `/modul12/{id}` | JSON data baru | `200 OK` | `updateItem()` |
| **D**elete | `DELETE` | `/modul12/{id}` | – | `200 OK` | `deleteItem()` |

Create dan Read pakai URL koleksi (tanpa id). Update dan Delete butuh `/{id}` karena
harus jelas data mana yang diubah/dihapus. `id` dibuat oleh **server**, bukan oleh app.

Status code lain yang sering ketemu: `400` (request salah), `404` (resource/id tidak ada),
`500` (server error). Makanya tiap method mengecek `statusCode` dan melempar `Exception`
kalau tidak sesuai.

### 2. JSON: `jsonEncode` vs `jsonDecode`
HTTP hanya mengirim **teks**. Jadi:
- **Mengirim** (POST/PUT): `Map` Dart → `jsonEncode` → String `'{"title":"A","description":"B"}'`
- **Menerima** (GET): String `'[{"id":"1",...}]'` → `jsonDecode` → `List<dynamic>` berisi `Map`

Header `"Content-Type": "application/json"` memberi tahu server bahwa body-nya JSON.
Tanpa header ini, sebagian server tidak bisa membaca data yang dikirim.

### 3. `async` / `await` / `Future`
Request ke internet butuh waktu, jadi hasilnya berupa `Future` (janji nilai di masa depan).
- `await http.get(...)` menunggu respons **tanpa membekukan UI**.
- Fungsi yang memakai `await` harus ditandai `async`.
- `Future<List<dynamic>>` = "nanti akan menghasilkan List". `Future<void>` = "nanti selesai, tanpa nilai".

### 4. Alur di UI (`main.dart`)
```
initState ──► _refreshItems() ──► GET ──► setState(_items = data) ──► ListView digambar ulang
FAB (+) ────► _showForm()        ──► Simpan ──► POST ──┐
Ikon edit ──► _showForm(id: ..)  ──► Simpan ──► PUT  ──┼──► _refreshItems() (GET ulang)
Ikon hapus ─► _deleteItem(id)    ──────────────► DELETE ┘
```
Setelah Create/Update/Delete, app **tidak** mengubah `_items` secara manual, melainkan
mengambil ulang data dari server (`_refreshItems`). Cara ini sederhana dan tampilan
selalu sama dengan isi server, tapi butuh 1 request tambahan setiap kali.

### 5. Kenapa `ApiService` dipisah dari UI?
- UI cukup memanggil `ApiService.createItem(...)` tanpa tahu URL, header, atau JSON.
- Kalau API pindah alamat, cukup ganti `baseUrl` di satu tempat.
- Bisa di-test terpisah (lihat `test/api_service_test.dart`: `http.runWithClient` +
  `MockClient` mengganti server asli dengan server palsu).

### 6. Bandingkan dengan Modul 11 (sqflite)
| | Modul 11: sqflite | Modul 12: http |
|---|---|---|
| Data disimpan di | HP (database lokal) | Server (internet) |
| Butuh internet | Tidak | Ya (izin `INTERNET` di Android) |
| Bahasa query | SQL (`INSERT`, `SELECT`, ...) | HTTP method (`POST`, `GET`, ...) |
| `id` dibuat oleh | SQLite (`AUTOINCREMENT`) | Server API |
| Data bisa dilihat device lain | Tidak | Ya |

### Latihan cek pemahaman
1. Kenapa `createItem` mengecek `!= 201`, bukan `!= 200`?
2. Apa yang terjadi kalau `headers: {"Content-Type": "application/json"}` dihapus?
3. Kenapa `updateItem` dan `deleteItem` butuh parameter `id`, sedangkan `createItem` tidak?
4. Apa bedanya `jsonEncode` dan `jsonDecode`, dan di method mana masing-masing dipakai?
5. Coba matikan `tool/mock_server.py` saat app jalan, lalu tekan hapus. Apa yang muncul, dan baris kode mana yang menangani itu?
