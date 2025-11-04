// lib/about_page.dart
import 'package:flutter/material.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Aplikasi'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: Column(
            children: [
              Image.asset(
                'assets/images/Logo_UIN_STS_Jambi.jpg', // Ganti dengan path logo Anda
                height: 120,
              ),
              const SizedBox(height: 24),

              _buildInfoCard(
                context,
                title: 'Mata Kuliah',
                // [cite: 2]
                content: 'Pemrograman Mobile 5A',
                icon: Icons.book,
              ),
              _buildInfoCard(
                context,
                title: 'Dosen Pengampu',
                content: 'Ahmad Nasukha, S.Hum., M.S.I', // [cite: 7]
                icon: Icons.person,
              ),
              _buildInfoCard(
                context,
                title: 'Pengembang',
                // Ganti dengan nama dan NIM Anda!
                content: 'Dzikri Arya Sahputra - 701230035',
                icon: Icons.code,
              ),
              _buildInfoCard(
                context,
                title: 'Tahun Akademik',
                // Ganti dengan tahun akademik Anda! [cite: 72]
                content: '2025/2026',
                icon: Icons.calendar_today,
              ),

              const Spacer(),

              // Tombol kembali ke beranda [cite: 73]
              ElevatedButton(
                child: const Text('Kembali ke Beranda'),
                onPressed: () {
                  // Kembali ke root (halaman pertama)
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard(
      BuildContext context, {
        required String title,
        required String content,
        required IconData icon,
      }) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(title),
        subtitle: Text(content),
      ),
    );
  }
}