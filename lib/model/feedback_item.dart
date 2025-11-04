// lib/model/feedback_item.dart
import 'dart:convert';

class FeedbackItem {
  String id;
  String nama;
  String nim;
  String fakultas;
  List<String> fasilitas;
  double nilaiKepuasan;
  String jenisFeedback;
  bool setujuSyarat;

  FeedbackItem({
    required this.id,
    required this.nama,
    required this.nim,
    required this.fakultas,
    required this.fasilitas,
    required this.nilaiKepuasan,
    required this.jenisFeedback,
    required this.setujuSyarat,
  });


  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama': nama,
      'nim': nim,
      'fakultas': fakultas,
      'fasilitas': fasilitas,
      'nilaiKepuasan': nilaiKepuasan,
      'jenisFeedback': jenisFeedback,
      'setujuSyarat' : setujuSyarat,
    };
  }

  factory FeedbackItem.fromJson(Map<String, dynamic> json) {
    return FeedbackItem(
      id: json['id'],
      nama: json['nama'],
      nim: json['nim'],
      fakultas: json['fakultas'],
      fasilitas: List<String>.from(json['fasilitas']),
      nilaiKepuasan: json['nilaiKepuasan'],
      jenisFeedback: json['jenisFeedback'],
      setujuSyarat: json['setujuSyarat'],
    );
  }


  static String encode(List<FeedbackItem> items) => json.encode(
    items
        .map<Map<String, dynamic>>((item) => item.toJson())
        .toList(),
  );

  // Helper untuk membaca list dari SharedPreferences
  static List<FeedbackItem> decode(String items) =>
      (json.decode(items) as List<dynamic>)
          .map<FeedbackItem>((item) => FeedbackItem.fromJson(item))
          .toList();
}