import 'child_model.dart';

class PredictionHistoryModel {
  final int id;
  final int childId;
  final int usiaBulan;
  final double tinggiBadan;
  final double beratBadan;
  final String hasilPrediksi;
  final double? probabilitas;
  final String? rekomendasi;
  final String? createdAt;
  final ChildModel? child;

  PredictionHistoryModel({
    required this.id,
    required this.childId,
    required this.usiaBulan,
    required this.tinggiBadan,
    required this.beratBadan,
    required this.hasilPrediksi,
    this.probabilitas,
    this.rekomendasi,
    this.createdAt,
    this.child,
  });

  factory PredictionHistoryModel.fromJson(Map<String, dynamic> json) {
    return PredictionHistoryModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      childId: (json['child_id'] as num?)?.toInt() ?? 0,
      usiaBulan: (json['usia_bulan'] as num?)?.toInt() ?? 0,
      tinggiBadan: double.tryParse(json['tinggi_badan']?.toString() ?? '0') ?? 0.0,
      beratBadan: double.tryParse(json['berat_badan']?.toString() ?? '0') ?? 0.0,
      hasilPrediksi: json['hasil_prediksi']?.toString() ?? 'unknown',
      probabilitas: json['probabilitas'] != null
          ? double.tryParse(json['probabilitas'].toString())
          : null,
      rekomendasi: json['rekomendasi']?.toString(),
      createdAt: json['created_at']?.toString(),
      child: json['child'] != null
          ? ChildModel.fromJson(json['child'] as Map<String, dynamic>)
          : null,
    );
  }

  /// Tanggal pemeriksaan terformat: DD MMM YYYY
  String get tanggalFormatted {
    if (createdAt == null || createdAt!.isEmpty) return '-';
    try {
      // Ambil bagian tanggal saja
      final dateStr = createdAt!.contains('T')
          ? createdAt!.split('T').first
          : createdAt!.split(' ').first;
      final dt = DateTime.parse(dateStr);
      const months = [
        '', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
        'Jul', 'Ags', 'Sep', 'Okt', 'Nov', 'Des'
      ];
      return '${dt.day} ${months[dt.month]} ${dt.year}';
    } catch (_) {
      return createdAt!.length >= 10 ? createdAt!.substring(0, 10) : createdAt!;
    }
  }

  /// Label hasil prediksi yang lebih ramah pengguna
  String get hasilLabel {
    switch (hasilPrediksi.toLowerCase()) {
      case 'normal':
        return 'Normal';
      case 'stunted':
        return 'Stunting';
      case 'severely stunted':
        return 'Stunting Berat';
      case 'tinggi':
        return 'Di Atas Normal';
      default:
        return hasilPrediksi;
    }
  }

  /// Warna badge sesuai hasil prediksi
  String get statusColor {
    switch (hasilPrediksi.toLowerCase()) {
      case 'normal':
        return '#4CAF50';
      case 'stunted':
        return '#FF9800';
      case 'severely stunted':
        return '#F44336';
      case 'tinggi':
        return '#2196F3';
      default:
        return '#9E9E9E';
    }
  }
}
