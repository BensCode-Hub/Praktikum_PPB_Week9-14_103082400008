import 'package:flutter/material.dart';
import 'package:week_9/calc_model.dart';

class DetailPage extends StatelessWidget {
  final CalculatorModel calculation;

  const DetailPage({super.key, required this.calculation});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Perhitungan'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Kartu ringkasan hasil
            Card(
              color: colorScheme.primaryContainer,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    Text(
                      calculation.operationName.toUpperCase(),
                      style: TextStyle(
                        fontSize: 14,
                        letterSpacing: 1.2,
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      calculation.summaryText,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Rincian angka dan operasi
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  _buildDetailRow(Icons.looks_one, 'Angka Pertama', '${calculation.num1}'),
                  const Divider(height: 1),
                  _buildDetailRow(Icons.calculate, 'Operasi', '${calculation.operation} (${calculation.operationName})'),
                  const Divider(height: 1),
                  _buildDetailRow(Icons.looks_two, 'Angka Kedua', '${calculation.num2}'),
                  const Divider(height: 1),
                  _buildDetailRow(Icons.check_circle, 'Hasil', '${calculation.result}'),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Keterangan
            const Text(
              'Keterangan',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              calculation.description,
              style: const TextStyle(fontSize: 15),
            ),
            const Spacer(),

            // Tombol kembali
            FilledButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Kembali'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      trailing: Text(
        value,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    );
  }
}