// lib/feedback_list_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_campus_feedback/feedback_detail_page.dart';
import 'package:flutter_campus_feedback/model/feedback_item.dart';
import 'package:flutter_campus_feedback/utils/page_transitions.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_campus_feedback/utils/star_display.dart';

class FeedbackListPage extends StatefulWidget {
  const FeedbackListPage({super.key});

  @override
  State<FeedbackListPage> createState() => _FeedbackListPageState();
}

class _FeedbackListPageState extends State<FeedbackListPage> {
  List<FeedbackItem> _feedbackList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFeedback();
  }

  // Memuat data dari SharedPreferences
  Future<void> _loadFeedback() async {
    setState(() {
      _isLoading = true;
    });
    final prefs = await SharedPreferences.getInstance();
    final String feedbackString = prefs.getString('feedback_list') ?? '[]';

    // Simulasikan delay sedikit agar loading terlihat
    await Future.delayed(const Duration(milliseconds: 500));

    setState(() {
      _feedbackList = FeedbackItem.decode(feedbackString);
      _isLoading = false;
    });
  }

  // Fungsi untuk navigasi ke detail DAN refresh saat kembali
  void _navigateToDetail(FeedbackItem item) {
    Navigator.of(context)
        .push(
      FadeTransitionRoute(
        page: FeedbackDetailPage(
          feedbackItem: item,
          onDelete: _handleDelete, // Kirim fungsi callback
        ),
      ),
    )
        .then((_) {
      // Refresh list setelah kembali dari halaman detail
      _loadFeedback();
    });
  }

  // Callback untuk menghapus item
  Future<void> _handleDelete(String id) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _feedbackList.removeWhere((item) => item.id == id);
    });
    await prefs.setString('feedback_list', FeedbackItem.encode(_feedbackList));
  }

  // Mendapatkan ikon berdasarkan tipe feedback [cite: 54]
  Icon _getFeedbackIcon(String jenisFeedback) {
    switch (jenisFeedback) {
      case 'Apresiasi':
        return const Icon(Icons.thumb_up, color: Colors.green); // [cite: 56]
      case 'Saran':
        return const Icon(Icons.lightbulb, color: Colors.blue); // [cite: 57]
      case 'Keluhan':
        return const Icon(Icons.warning, color: Colors.red); // [cite: 58]
      default:
        return const Icon(Icons.comment);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Feedback'),
        actions: [
          // Fitur Bonus: Tombol Search
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              showSearch(
                context: context,
                delegate: FeedbackSearchDelegate(
                  feedbackList: _feedbackList,
                  onTap: _navigateToDetail,
                  getIcon: _getFeedbackIcon,
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadFeedback,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _feedbackList.isEmpty
          ? const Center(
        child: Text('Belum ada feedback.'),
      )
      // Gunakan ListView.builder
          : ListView.builder(
        itemCount: _feedbackList.length,
        itemBuilder: (context, index) {
          final item = _feedbackList[index];
          return Card(
            margin: const EdgeInsets.symmetric(
                horizontal: 8.0, vertical: 4.0),
            // Gunakan Card atau ListTile [cite: 49]
            child: ListTile(
              leading: _getFeedbackIcon(item.jenisFeedback),
              title: Text(item.nama), // [cite: 51]
              subtitle: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8.0,
                children: [
                  Text(item.fakultas),
                  StarDisplay(rating: item.nilaiKepuasan, size: 16.0), //
                ],
              ), // [cite: 52, 53]
              onTap: () {
                // Tekan item untuk membuka detail [cite: 59]
                // Mengirim objek feedback via konstruktor [cite: 60]
                _navigateToDetail(item);
              },
            ),
          );
        },
      ),
    );
  }
}

// --- Implementasi Fitur Bonus: SearchDelegate  ---

class FeedbackSearchDelegate extends SearchDelegate<FeedbackItem> {
  final List<FeedbackItem> feedbackList;
  final Function(FeedbackItem) onTap;
  final Function(String) getIcon;

  FeedbackSearchDelegate({
    required this.feedbackList,
    required this.onTap,
    required this.getIcon,
  });

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      )
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, feedbackList.first); // Hasil dummy, tidak dipakai
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildSuggestions(context);
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return _buildSuggestions(context);
  }

  Widget _buildSuggestions(BuildContext context) {
    final suggestions = feedbackList.where((item) {
      final input = query.toLowerCase();
      return item.nama.toLowerCase().contains(input) ||
          item.nim.contains(input) ||
          item.fakultas.toLowerCase().contains(input);
    }).toList();

    return ListView.builder(
      itemCount: suggestions.length,
      itemBuilder: (context, index) {
        final item = suggestions[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
          child: ListTile(
            leading: getIcon(item.jenisFeedback),
            title: Text(item.nama),
            subtitle: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8.0,
              children: [
                Text(item.fakultas),
                StarDisplay(rating: item.nilaiKepuasan, size: 16.0), //
              ],
            ),
            onTap: () {
              // Menutup search dan navigasi ke detail
              close(context, item);
              onTap(item);
            },
          ),
        );
      },
    );
  }
}