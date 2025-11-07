// lib/feedback_form_page.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_campus_feedback/model/feedback_item.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_campus_feedback/utils/star_display.dart';

class FeedbackFormPage extends StatefulWidget {
  const FeedbackFormPage({super.key});

  @override
  State<FeedbackFormPage> createState() => _FeedbackFormPageState();
}

class _FeedbackFormPageState extends State<FeedbackFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _nimController = TextEditingController();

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
    if (_formKey.currentState!.validate()) {
      if (!_setujuSyarat) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Row(
              children: [
                Icon(Icons.info_outline, color: Theme.of(context).colorScheme.error),
                const SizedBox(width: 12),
                const Text('Syarat & Ketentuan'),
              ],
            ),
            content: const Text(
              'Anda harus menyetujui syarat dan ketentuan untuk menyimpan feedback.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('OK'),
              ),
            ],
          ),
        );
        return;
      }

      final List<String> selectedFasilitas = [];
      _fasilitas.forEach((key, value) {
        if (value) {
          selectedFasilitas.add(key);
        }
      });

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

      await _saveFeedback(newFeedback);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 12),
                Text('Feedback berhasil disimpan!'),
              ],
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            margin: const EdgeInsets.all(16),
          ),
        );
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surfaceContainerLowest,
      appBar: AppBar(
        title: const Text(
          'Form Feedback Mahasiswa',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: colorScheme.surface,
        surfaceTintColor: colorScheme.surfaceTint,
      ),
      bottomNavigationBar: _buildStickySubmitButton(),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20.0),
          children: [
            // Header dengan icon
            _buildHeaderSection(),
            const SizedBox(height: 24),

            _buildSectionCard(
              title: 'Informasi Mahasiswa',
              icon: Icons.person_outline,
              children: [
                _buildNamaField(),
                _buildNimField(),
                _buildFakultasDropdown(),
              ],
            ),

            _buildSectionCard(
              title: 'Fasilitas yang Dinilai',
              icon: Icons.domain,
              children: [
                _buildFasilitasChips(),
              ],
            ),

            _buildSectionCard(
              title: 'Detail Feedback',
              icon: Icons.rate_review_outlined,
              children: [
                _buildNilaiKepuasanSlider(),
                const SizedBox(height: 20),
                _buildJenisFeedbackSegmented(),
              ],
            ),

            _buildSyaratKetentuanSwitch(),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  // Header Section dengan ilustrasi
  Widget _buildHeaderSection() {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colorScheme.primaryContainer,
            colorScheme.secondaryContainer,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: colorScheme.primary.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.feedback_outlined,
              size: 32,
              color: colorScheme.primary,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Berikan Feedback Anda',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Bantu kami meningkatkan layanan kampus',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSecondaryContainer,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 20.0),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, size: 20, color: colorScheme.primary),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ListView.separated(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: children.length,
              itemBuilder: (context, index) => children[index],
              separatorBuilder: (context, index) => const SizedBox(height: 16),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStickySubmitButton() {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: FilledButton.icon(
          icon: const Icon(Icons.send_rounded, size: 20),
          label: const Text(
            'Kirim Feedback',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 2,
          ),
          onPressed: _submitForm,
        ),
      ),
    );
  }

  Widget _buildNamaField() {
    return TextFormField(
      controller: _namaController,
      decoration: InputDecoration(
        labelText: 'Nama Mahasiswa',
        hintText: 'Masukkan nama lengkap',
        prefixIcon: const Icon(Icons.person_outline),
        filled: true,
        fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Theme.of(context).colorScheme.primary,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Theme.of(context).colorScheme.error,
            width: 1,
          ),
        ),
      ),
      validator: (value) =>
      (value == null || value.isEmpty) ? 'Nama wajib diisi' : null,
    );
  }

  Widget _buildNimField() {
    return TextFormField(
      controller: _nimController,
      decoration: InputDecoration(
        labelText: 'NIM',
        hintText: 'Masukkan nomor induk mahasiswa',
        prefixIcon: const Icon(Icons.badge_outlined),
        filled: true,
        fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Theme.of(context).colorScheme.primary,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Theme.of(context).colorScheme.error,
            width: 1,
          ),
        ),
      ),
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) =>
      (value == null || value.isEmpty) ? 'NIM wajib diisi' : null,
    );
  }

  Widget _buildFakultasDropdown() {
    return DropdownButtonFormField<String>(
      value: _selectedFakultas,
      decoration: InputDecoration(
        labelText: 'Fakultas',
        hintText: 'Pilih fakultas Anda',
        prefixIcon: const Icon(Icons.school_outlined),
        filled: true,
        fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Theme.of(context).colorScheme.primary,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Theme.of(context).colorScheme.error,
            width: 1,
          ),
        ),
      ),
      items: _listFakultas
          .map((fakultas) => DropdownMenuItem(
        value: fakultas,
        child: Text(fakultas),
      ))
          .toList(),
      onChanged: (value) {
        setState(() {
          _selectedFakultas = value;
        });
      },
      validator: (value) =>
      (value == null) ? 'Fakultas wajib dipilih' : null,
    );
  }

  Widget _buildFasilitasChips() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Pilih fasilitas yang ingin Anda nilai:',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8.0,
          runSpacing: 8.0,
          children: _fasilitas.keys.map((fasilitas) {
            final isSelected = _fasilitas[fasilitas]!;
            return FilterChip(
              label: Text(fasilitas),
              selected: isSelected,
              onSelected: (bool selected) {
                setState(() {
                  _fasilitas[fasilitas] = selected;
                });
              },
              showCheckmark: true,
              elevation: isSelected ? 2 : 0,
              shadowColor: Theme.of(context).colorScheme.shadow,
              selectedColor: Theme.of(context).colorScheme.primaryContainer,
              checkmarkColor: Theme.of(context).colorScheme.primary,
              labelStyle: TextStyle(
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildNilaiKepuasanSlider() {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Tingkat Kepuasan',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${_nilaiKepuasan.round()}/5',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Center(
          child: StarDisplay(
            rating: _nilaiKepuasan,
            color: colorScheme.primary,
            size: 32.0,
          ),
        ),
        const SizedBox(height: 8),
        SliderTheme(
          data: SliderThemeData(
            trackHeight: 4,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
            activeTrackColor: colorScheme.primary,
            inactiveTrackColor: colorScheme.surfaceContainerHighest,
            thumbColor: colorScheme.primary,
            overlayColor: colorScheme.primary.withOpacity(0.2),
          ),
          child: Slider(
            value: _nilaiKepuasan,
            min: 1,
            max: 5,
            divisions: 4,
            label: _nilaiKepuasan.round().toString(),
            onChanged: (double value) {
              setState(() {
                _nilaiKepuasan = value;
              });
            },
          ),
        ),
      ],
    );
  }

  Widget _buildJenisFeedbackSegmented() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Jenis Feedback',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: SegmentedButton<String>(
            segments: const [
              ButtonSegment(
                value: 'Saran',
                label: Text('Saran'),
                icon: Icon(Icons.lightbulb_outline),
              ),
              ButtonSegment(
                value: 'Keluhan',
                label: Text('Keluhan'),
                icon: Icon(Icons.warning_amber_rounded),
              ),
              ButtonSegment(
                value: 'Apresiasi',
                label: Text('Apresiasi'),
                icon: Icon(Icons.thumb_up_outlined),
              ),
            ],
            selected: {_jenisFeedback},
            onSelectionChanged: (Set<String> newSelection) {
              setState(() {
                _jenisFeedback = newSelection.first;
              });
            },
            style: ButtonStyle(
              visualDensity: VisualDensity.comfortable,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSyaratKetentuanSwitch() {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(top: 8),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _setujuSyarat
              ? colorScheme.primary.withOpacity(0.3)
              : colorScheme.outline.withOpacity(0.2),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SwitchListTile(
        title: const Text(
          'Setuju Syarat & Ketentuan',
          style: TextStyle(fontWeight: FontWeight.w500),
        ),
        subtitle: Text(
          'Saya menyetujui bahwa data yang saya berikan adalah benar',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        value: _setujuSyarat,
        onChanged: (bool value) {
          setState(() {
            _setujuSyarat = value;
          });
        },
        activeColor: colorScheme.primary,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}