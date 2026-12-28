import 'package:flutter/material.dart';
import 'package:week_9/calc_controller.dart';
import 'package:get/get.dart';
import 'package:week_9/detail_page.dart';

class HomePage extends StatelessWidget {
  HomePage({super.key});
  final CalculatorController controller = Get.put(CalculatorController());
  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kalkulator GetX'),
        actions: [
          IconButton(
            tooltip: 'Hapus Seluruh Riwayat',
            icon: const Icon(Icons.delete_sweep),
            onPressed: () {
              if (controller.historyList.isNotEmpty) {
                Get.closeAllSnackbars();
                Get.defaultDialog(
                  title: 'Konfirmasi',
                  middleText: 'Hapus seluruh riwayat perhitungan?',
                  textConfirm: 'Hapus',
                  textCancel: 'Batal',
                  confirmTextColor: Colors.white,
                  buttonColor: Colors.red,
                  onConfirm: () {
                    Navigator.of(context).pop();
                    controller.clearAllHistory();
                  },
                );
              } else {
                controller.clearAllHistory();
              }
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Form Input
            Form(
              key: controller.formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: controller.num1Controller,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Angka Pertama',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.pin),
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Angka pertama wajib diisi';
                      }
                      if (double.tryParse(val.trim()) == null) {
                        return 'Masukkan format angka yang valid';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: controller.num2Controller,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Angka Kedua',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.pin),
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Angka kedua wajib diisi';
                      }
                      if (double.tryParse(val.trim()) == null) {
                        return 'Masukkan format angka yang valid';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Tombol Pilihan Operasi
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildOpButton(context, controller, '+', 'Tambah'),
                _buildOpButton(context, controller, '-', 'Kurang'),
                _buildOpButton(context, controller, '*', 'Kali'),
                _buildOpButton(context, controller, '/', 'Bagi'),
              ],
            ),
            const Divider(height: 32, thickness: 1.5),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Riwayat Perhitungan',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Obx(
                      () => Text(
                    '${controller.historyList.length} item',
                    style: const TextStyle(color: Colors.grey),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Reactive State Management: Daftar Riwayat dengan Obx()
            Expanded(
              child: Obx(() {
                if (controller.historyList.isEmpty) {
                  return const Center(
                    child: Text(
                      'Belum ada riwayat perhitungan.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: controller.historyList.length,
                  itemBuilder: (context, index) {
                    final item = controller.historyList[index];
                    return Card(
                      elevation: 1.5,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                          child: Text(
                            item.operation,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        title: Text(
                          item.summaryText,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                        subtitle: Text(
                          item.description,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.red),
                          tooltip: 'Hapus item ini',
                          onPressed: () => controller.deleteHistory(index),
                        ),
                        onTap: () {
                          Get.to(() => DetailPage(calculation: item));
                        },
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOpButton(
      BuildContext context,
      CalculatorController controller,
      String symbol,
      String tooltip,
      ) {
    return Tooltip(
      message: tooltip,
      child: FilledButton.tonal(
        style: FilledButton.styleFrom(
          minimumSize: const Size(60, 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        onPressed: () => controller.calculate(symbol),
        child: Text(
          symbol,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}