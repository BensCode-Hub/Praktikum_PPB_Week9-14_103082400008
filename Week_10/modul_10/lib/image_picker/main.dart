import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

void main() {
  runApp(const MaterialApp(home: ImagePickerExample()));
}

class ImagePickerExample extends StatefulWidget {
  const ImagePickerExample({super.key});

  @override
  State<ImagePickerExample> createState() => _ImagePickerExampleState();
}

class _ImagePickerExampleState extends State<ImagePickerExample> {
  File? _imageFile;
  final ImagePicker _picker = ImagePicker();

  // dari galeri
  Future<void> _pickImageFromGallery() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
    );
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  // dari kamera
  Future<void> _pickImageFromCamera() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.camera,
    );
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Image Picker Example')),
      body: Center(
        child: _imageFile == null
            ? const Text('Belum ada gambar')
            : kIsWeb
            ? Image.network(_imageFile!.path) // khusus Chrome
            : Image.file(_imageFile!),
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: 'gallery',
            onPressed: _pickImageFromGallery,
            tooltip: 'Pilih dari Galeri',
            child: const Icon(Icons.photo),
          ),
          const SizedBox(height: 10),
          FloatingActionButton(
            heroTag: 'camera',
            onPressed: _pickImageFromCamera,
            tooltip: 'Ambil dari Kamera',
            child: const Icon(Icons.camera_alt),
          ),
        ],
      ),
    );
  }
}
