// lib/feedback_form_page.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_campus_feedback/model/feedback_item.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Bonus
import 'package:flutter_campus_feedback/utils/star_display.dart';

class FeedbackFormPage extends StatefulWidget {
  const FeedbackFormPage({super.key});

  @override
  State<FeedbackFormPage> createState() => _FeedbackFormPageState();
}

class _FeedbackFormPageState extends State<FeedbackFormPage> {
  // Menggunakan StatefulWidget + setState()
  final _formKey = GlobalKey<FormState>();

  // Controllers untuk TextField
  final _namaController = TextEditingController();
  final _nimController = TextEditingController();

  // State untuk widget lain
  String? _selectedFakultas;
  double _nilaiKepuasan = 3;
  String _jenisFeedback = 'Saran';
  bool _setujuSyarat = false;

  final Map<String, bool> _fasilitas = {
    'Perpustakaan': false,
    'Kantin': false,
    'Laboratorium': false,
    'Area Parkir': false,
    'Wi-Fi Kampus': false,
  };

  final List<String> _listFakultas = [
    'Sains dan Teknologi',
    'Syariah',
    'Tarbiyah dan Keguruan',
    'Ushuluddin dan Studi Agama',
    'Ekonomi dan Bisnis Islam',
  ];

  @override
  void dispose() {
    _namaController.dispose();
    _nimController.dispose();
    super.dispose();
  }

  // Fungsi untuk menyimpan data (Fitur Bonus: SharedPreferences )
  Future<void> _saveFeedback(FeedbackItem item) async {
    final prefs = await SharedPreferences.getInstance();
    final String existingFeedbackString =
        prefs.getString('feedback_list') ?? '[]';
    final List<FeedbackItem> feedbackList =
    FeedbackItem.decode(existingFeedbackString);

    feedbackList.add(item);

    await prefs.setString('feedback_list', FeedbackItem.encode(feedbackList));
  }

  void _submitForm() async {
    // 1. Validasi Form [cite: 39]
    if (_formKey.currentState!.validate()) {

      // 2. Validasi Switch [cite: 40]
      if (!_setujuSyarat) {
        // Tampilkan AlertDialog [cite: 40, 92]
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Syarat & Ketentuan'),
            content: const Text(
                'Anda harus menyetujui syarat dan ketentuan untuk menyimpan feedback.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('OK'),
              ),
            ],
          ),
        );
        return; // Hentikan submit
      }

      // 3. Kumpulkan data fasilitas yang dicheck
      final List<String> selectedFasilitas = [];
      _fasilitas.forEach((key, value) {
        if (value) {
          selectedFasilitas.add(key);
        }
      });

      // 4. Buat objek FeedbackItem
      final newFeedback = FeedbackItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        nama: _namaController.text,
        nim: _nimController.text,
        fakultas: _selectedFakultas!,
        fasilitas: selectedFasilitas,
        nilaiKepuasan: _nilaiKepuasan,
        jenisFeedback: _jenisFeedback,
        setujuSyarat: _setujuSyarat,
      );

      // 5. Simpan data (Bonus SharedPreferences)
      await _saveFeedback(newFeedback);

      // 6. Tampilkan SnackBar
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Feedback berhasil disimpan!'),
            backgroundColor: Colors.green,
          ),
        );
        // 7. Kembali ke halaman sebelumnya (pop)
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Form Feedback Mahasiswa'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            // Sesuai tabel di PDF
            _buildSectionTitle('Informasi Mahasiswa'),
            _buildNamaField(),
            _buildNimField(),
            _buildFakultasDropdown(),

            const Divider(height: 32),
            _buildSectionTitle('Penilaian Fasilitas'),
            _buildFasilitasCheckbox(),

            const Divider(height: 32),
            _buildSectionTitle('Detail Feedback'),
            _buildNilaiKepuasanSlider(),
            _buildJenisFeedbackRadio(),

            const Divider(height: 32),
            _buildSyaratKetentuanSwitch(),

            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _submitForm,
              child: const Text('Simpan Feedback'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }

  // TextField (Nama)
  Widget _buildNamaField() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: _namaController,
        decoration: const InputDecoration(
          labelText: 'Nama Mahasiswa',
          border: OutlineInputBorder(),
        ),
        validator: (value) => (value == null || value.isEmpty)
            ? 'Nama wajib diisi'
        : null,
      ),
    );
  }

  // TextField (NIM)
  Widget _buildNimField() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: _nimController,
        decoration: const InputDecoration(
          labelText: 'NIM',
          border: OutlineInputBorder(),
        ),
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        validator: (value) => (value == null || value.isEmpty)
            ? 'NIM wajib diisi'
        : null,
      ),
    );
  }

  // Dropdown Button FormField (Fakultas)
  Widget _buildFakultasDropdown() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: DropdownButtonFormField<String>(
        value: _selectedFakultas,
        decoration: const InputDecoration(
          labelText: 'Fakultas',
          border: OutlineInputBorder(),
        ),
        hint: const Text('Pilih Fakultas'),
        items: _listFakultas
            .map((fakultas) => DropdownMenuItem(
          value: fakultas,
          child: Text(fakultas),
        ))
            .toList(),
        onChanged: (value) {
          setState(() { //
            _selectedFakultas = value;
          });
        },
        validator: (value) =>
        (value == null) ? 'Fakultas wajib dipilih' : null,
      ),
    );
  }

  // CheckboxListTile (Fasilitas)
  Widget _buildFasilitasCheckbox() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: _fasilitas.keys.map((fasilitas) {
        return CheckboxListTile(
          title: Text(fasilitas),
          value: _fasilitas[fasilitas],
          onChanged: (bool? value) {
            setState(() { //
              _fasilitas[fasilitas] = value!;
            });
          },
        );
      }).toList(),
    );
  }

  // Slider (Nilai Kepuasan)
  Widget _buildNilaiKepuasanSlider() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Nilai Kepuasan:'),
          // Gunakan widget StarDisplay di sini
          StarDisplay(
            rating: _nilaiKepuasan,
            color: Theme.of(context).colorScheme.primary,
            size: 28.0,
          ),
          Slider(
            value: _nilaiKepuasan,
            min: 1,
            max: 5,
            divisions: 4,
            label: _nilaiKepuasan.round().toString(),
            onChanged: (double value) {
              setState(() { //
                _nilaiKepuasan = value;
              });
            },
          ),
        ],
      ),
    );
  }

  // RadioListTile (Jenis Feedback)
  Widget _buildJenisFeedbackRadio() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RadioListTile<String>(
          title: const Text('Saran'),
          value: 'Saran',
          groupValue: _jenisFeedback,
          onChanged: (value) {
            setState(() { //
              _jenisFeedback = value!;
            });
          },
        ),
        RadioListTile<String>(
          title: const Text('Keluhan'),
          value: 'Keluhan',
          groupValue: _jenisFeedback,
          onChanged: (value) {
            setState(() { //
              _jenisFeedback = value!;
            });
          },
        ),
        RadioListTile<String>(
          title: const Text('Apresiasi'),
          value: 'Apresiasi',
          groupValue: _jenisFeedback,
          onChanged: (value) {
            setState(() { //
              _jenisFeedback = value!;
            });
          },
        ),
      ],
    );
  }

  // Switch (Syarat & Ketentuan)
  Widget _buildSyaratKetentuanSwitch() {
    return SwitchListTile(
      title: const Text('Setuju Syarat & Ketentuan'),
      value: _setujuSyarat,
      onChanged: (bool value) {
        setState(() { //
          _setujuSyarat = value;
        });
      },
    );
  }
}