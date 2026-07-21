import 'package:flutter/material.dart';
import '../../models/child_model.dart';

class PredictionResultScreen extends StatelessWidget {
  const PredictionResultScreen({super.key});

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'normal': return const Color(0xFF2E7D32);
      case 'stunted': return const Color(0xFFF57C00);
      case 'severely stunted': return const Color(0xFFD32F2F);
      case 'tinggi': return const Color(0xFF1565C0);
      default: return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'normal': return Icons.check_circle_outline;
      case 'stunted': return Icons.warning_amber_outlined;
      case 'severely stunted': return Icons.dangerous_outlined;
      case 'tinggi': return Icons.trending_up;
      default: return Icons.help_outline;
    }
  }

  String _getStatusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'normal': return 'Normal';
      case 'stunted': return 'Stunting';
      case 'severely stunted': return 'Stunting Berat';
      case 'tinggi': return 'Di Atas Normal';
      default: return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    final result = args['result'] as Map<String, dynamic>;
    final child = args['child'] as ChildModel;

    final hasilPrediksi = result['hasil_prediksi']?.toString() ?? 'unknown';
    final probabilitas = result['probabilitas'];
    final rekomendasi = result['rekomendasi']?.toString() ?? '';
    final usiaBulan = result['usia_bulan'];

    final statusColor = _getStatusColor(hasilPrediksi);
    final statusIcon = _getStatusIcon(hasilPrediksi);
    final statusLabel = _getStatusLabel(hasilPrediksi);

    return Scaffold(
      backgroundColor: const Color(0xFFF1F8E9),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF2E7D32)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Hasil Prediksi',
            style: TextStyle(
                color: Color(0xFF1B5E20), fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Status Card
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    statusColor.withValues(alpha: 0.85),
                    statusColor,
                  ],
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: statusColor.withValues(alpha: 0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Icon(statusIcon, color: Colors.white, size: 64),
                  const SizedBox(height: 12),
                  Text(
                    statusLabel,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Hasil Deteksi Stunting',
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8), fontSize: 13),
                  ),
                  if (probabilitas != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Probabilitas Risiko: ${probabilitas.toStringAsFixed(0)}%',
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Child & Measurement Info
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05), blurRadius: 10)
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Detail Pemeriksaan',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1B5E20),
                          fontSize: 15)),
                  const SizedBox(height: 12),
                  _DetailRow(label: 'Nama Anak', value: child.namaAnak),
                  _DetailRow(label: 'Jenis Kelamin', value: child.jenisKelaminLabel),
                  _DetailRow(label: 'Usia', value: '${usiaBulan ?? child.usiaBulan} bulan'),
                  _DetailRow(
                      label: 'Tinggi Badan',
                      value: '${result['tinggi_badan']} cm'),
                  _DetailRow(
                      label: 'Berat Badan',
                      value: '${result['berat_badan']} kg'),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Rekomendasi
            if (rekomendasi.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: statusColor.withValues(alpha: 0.2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.lightbulb_outline,
                            color: statusColor, size: 20),
                        const SizedBox(width: 8),
                        Text('Rekomendasi',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: statusColor,
                                fontSize: 15)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      rekomendasi,
                      style: TextStyle(
                          color: statusColor.withValues(alpha: 0.85),
                          fontSize: 14,
                          height: 1.5),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 24),

            // Buttons
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.pushNamedAndRemoveUntil(
                    context, '/dashboard', (r) => false),
                icon: const Icon(Icons.home_outlined),
                label: const Text('Kembali ke Beranda',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D32),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 52,
              child: OutlinedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.refresh, color: Color(0xFF2E7D32)),
                label: const Text('Periksa Lagi',
                    style: TextStyle(
                        color: Color(0xFF2E7D32),
                        fontSize: 15,
                        fontWeight: FontWeight.bold)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFF2E7D32)),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(color: Colors.grey, fontSize: 13)),
          Text(value,
              style: const TextStyle(
                  fontWeight: FontWeight.w600, fontSize: 13)),
        ],
      ),
    );
  }
}
