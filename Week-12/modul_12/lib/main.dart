import 'package:flutter/material.dart';
import 'package:modul_12/api_service.dart';

void main() {
  runApp(const MaterialApp(home: HomePage()));
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<dynamic> _items = [];
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  // READ: ambil ulang semua data dari server lalu gambar ulang list-nya.
  void _refreshItems() async {
    // [tambahan] try/catch supaya error jaringan / API tidak bikin app diam
    // saja, tapi muncul pesan di SnackBar.
    try {
      final data = await ApiService.fetchItems();
      if (!mounted) return;
      setState(() => _items = data);
    } catch (e) {
      _showError(e);
    }
  }

  @override
  void initState() {
    super.initState();
    _refreshItems();
  }

  // [tambahan] controller wajib di-dispose supaya tidak memory leak.
  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  // Satu dialog dipakai untuk 2 keperluan:
  // id == null -> Tambah (CREATE), id != null -> Edit (UPDATE).
  void _showForm({String? id}) {
    if (id != null) {
      final existingItem = _items.firstWhere((item) => item['id'] == id);
      titleController.text = existingItem['title'] ?? '';
      descriptionController.text = existingItem['description'] ?? '';
    } else {
      titleController.clear();
      descriptionController.clear();
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(id == null ? "Tambah Item" : "Edit Item"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () async {
              try {
                if (id == null) {
                  await ApiService.createItem(
                    titleController.text,
                    descriptionController.text,
                  );
                } else {
                  await ApiService.updateItem(
                    id,
                    titleController.text,
                    descriptionController.text,
                  );
                }
              } catch (e) {
                _showError(e);
              }
              // [tambahan] setelah `await`, widget bisa saja sudah ditutup.
              // Cek dulu sebelum memakai context (lint:
              // use_build_context_synchronously).
              if (!mounted) return;
              Navigator.of(context).pop();
              _refreshItems();
            },
            child: const Text("Simpan"),
          ),
        ],
      ),
    );
  }

  // DELETE: hapus di server, lalu ambil ulang datanya.
  void _deleteItem(String id) async {
    try {
      await ApiService.deleteItem(id);
    } catch (e) {
      _showError(e);
    }
    _refreshItems();
  }

  // [tambahan] tampilkan pesan error di bawah layar.
  void _showError(Object e) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text("CRUD MockAPI Modul 12")),
      body: ListView.builder(
        itemCount: _items.length,
        itemBuilder: (context, index) => ListTile(
          // [tambahan] `?? ''` -> kalau field-nya null di server, app tidak crash.
          title: Text(_items[index]['title'] ?? ''),
          subtitle: Text(_items[index]['description'] ?? ''),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.blue),
                onPressed: () => _showForm(id: _items[index]['id']),
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () => _deleteItem(_items[index]['id']),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
