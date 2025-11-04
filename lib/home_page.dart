// lib/home_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_campus_feedback/about_page.dart';
import 'package:flutter_campus_feedback/feedback_form_page.dart';
import 'package:flutter_campus_feedback/feedback_list_page.dart';
import 'package:flutter_campus_feedback/utils/page_transitions.dart';
import 'package:provider/provider.dart';
import 'package:flutter_campus_feedback/utils/theme_notifier.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final themeNotifier = Provider.of<ThemeNotifier>(context);
    final isDark = themeNotifier.themeMode == ThemeMode.dark;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        // Kita buat AppBar "transparan" agar menyatu dengan body
        elevation: 0,
        backgroundColor: Colors.transparent,
        // Kita pindahkan judul ke body agar lebih fleksibel
        title: Text(
          'Beranda',
          style: TextStyle(
            color: colorScheme.onBackground,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          // Fitur Bonus: Dark Mode Toggle
          IconButton(
            icon: Icon(isDark ? Icons.brightness_7 : Icons.brightness_4),
            onPressed: () {
              themeNotifier.toggleTheme(!isDark);
            },
          )
        ],
      ),
      // Gunakan ListView agar bisa di-scroll dan lebih dinamis
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        children: [
          // 1. Header Modern
          _buildHeader(context),
          const SizedBox(height: 24),

          // 2. Menu Aksi (menggantikan ElevatedButton)
          _buildActionCard(
            context: context,
            title: 'Beri Feedback',
            subtitle: 'Sampaikan saran dan keluhan Anda',
            icon: Icons.edit_document,
            color: colorScheme.primary,
            onTap: () {
              // Navigasi menggunakan PageRouteBuilder (Bonus)
              Navigator.of(context).push(FadeTransitionRoute(
                page: const FeedbackFormPage(),
              ));
            },
          ),
          _buildActionCard(
            context: context,
            title: 'Lihat Daftar Feedback',
            subtitle: 'Tinjau semua feedback yang masuk',
            icon: Icons.list_alt,
            color: colorScheme.secondary,
            onTap: () {
              Navigator.of(context).push(FadeTransitionRoute(
                page: const FeedbackListPage(),
              ));
            },
          ),
          _buildActionCard(
            context: context,
            title: 'Profil Aplikasi',
            subtitle: 'Informasi tentang aplikasi ini',
            icon: Icons.info_outline,
            color: colorScheme.tertiary,
            onTap: () {
              Navigator.of(context).push(FadeTransitionRoute(
                page: const AboutPage(),
              ));
            },
          ),
          const SizedBox(height: 48),

          // 3. Teks motivasi
          Text(
            "\"Coding adalah seni memecahkan masalah dengan logika dan kreativitas. @DzikriAryaSahputra\"",
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: colorScheme.outline),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // --- WIDGET HELPER ---

  // Widget untuk Header
  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.5),
        borderRadius: BorderRadius.circular(20.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Image.asset(
                'assets/images/logo_depan.jpg', // Ganti dengan path logo Anda
                height: 60,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  'Flutter Campus Feedback',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Selamat datang! Sampaikan aspirasi Anda untuk kampus yang lebih baik.',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.onPrimaryContainer,
            ),
          ),
        ],
      ),
    );
  }

  // Widget untuk Kartu Aksi
  Widget _buildActionCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      // Menggunakan Material 3 Card
      elevation: 1,
      clipBehavior: Clip.antiAlias, // Untuk efek ripple
      margin: const EdgeInsets.only(bottom: 16.0),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              // Ikon
              Icon(icon, size: 40, color: color),
              const SizedBox(width: 16),
              // Teks
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              // Panah
              Icon(
                Icons.chevron_right,
                color: Theme.of(context).colorScheme.outline,
              ),
            ],
          ),
        ),
      ),
    );
  }
}