import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:modul_11/db.helper.dart';

void main() {
  test('tambah, baca, ubah, hapus', () async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    await deleteDatabase('app.db');

    final id = await DbHelper.createItem('Judul', 'Isi');
    expect(await DbHelper.getItems(), hasLength(1));

    await DbHelper.updateItem(id, 'Judul baru', 'Isi');
    expect((await DbHelper.getItem(id)).first['title'], 'Judul baru');

    await DbHelper.deleteItem(id);
    expect(await DbHelper.getItems(), isEmpty);
  });
}
