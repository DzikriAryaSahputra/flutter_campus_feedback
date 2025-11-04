// lib/feedback_detail_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_campus_feedback/model/feedback_item.dart';
import 'package:flutter_campus_feedback/utils/star_display.dart';

class FeedbackDetailPage extends StatelessWidget {
  final FeedbackItem feedbackItem;
  final Future<void> Function(String id) onDelete; // Callback untuk hapus

  const FeedbackDetailPage({
    super.key,
    required this.feedbackItem,
    required this.onDelete,

  });

  // Fungsi untuk menampilkan dialog konfirmasi hapus [cite: 66, 92]
  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: const Text('Apakah Anda yakin ingin menghapus feedback ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () async {
              // Panggil fungsi hapus dari halaman list
              await onDelete(feedbackItem.id);
              if (context.mounted) {
                Navigator.pop(ctx); // Tutup dialog
                Navigator.pop(context); // Kembali ke list page [cite: 65]
              }
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Detail Feedback - ${feedbackItem.nama}'),
      ),
      // Tampilkan seluruh isi data [cite: 62, 63]
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildDetailRow(context, 'Nama', feedbackItem.nama),
          _buildDetailRow(context, 'NIM', feedbackItem.nim),
          _buildDetailRow(context, 'Fakultas', feedbackItem.fakultas),
          _buildDetailRowWidget(
            context,
            'Nilai Kepuasan',
            StarDisplay(
              rating: feedbackItem.nilaiKepuasan,
              color: Theme.of(context).colorScheme.primary, // Biar warnanya bagus
              size: 24.0,
            ),
          ),
          _buildDetailRow(
              context, 'Jenis Feedback', feedbackItem.jenisFeedback),
          _buildDetailRow(context, 'Fasilitas Dinilai',
              feedbackItem.fasilitas.join(', ')),
          _buildDetailRow(context, 'Setuju S&K',
              feedbackItem.setujuSyarat ? 'Ya' : 'Tidak'),

          const Divider(height: 32),

          // Tombol Kembali dan Hapus [cite: 64]
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton.icon(
                icon: const Icon(Icons.arrow_back),
                label: const Text('Kembali'),
                onPressed: () {
                  // Kembali ke daftar [cite: 65]
                  Navigator.pop(context);
                },
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.delete),
                label: const Text('Hapus'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[700],
                  foregroundColor: Colors.white,
                ),
                onPressed: () => _confirmDelete(context), // Tampilkan dialog [cite: 66]
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildDetailRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          Text(
            value.isEmpty ? '-' : value,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRowWidget(BuildContext context, String label,Widget valueWidget) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          valueWidget,
        ],
      ),
    );
  }
}