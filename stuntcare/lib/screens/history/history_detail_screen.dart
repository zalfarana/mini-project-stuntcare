import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/prediction_history_model.dart';
import '../../providers/prediction_provider.dart';

class HistoryDetailScreen extends StatelessWidget {
  const HistoryDetailScreen({super.key});

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'normal': return const Color(0xFF2E7D32);
      case 'stunted': return const Color(0xFFF57C00);
      case 'severely stunted': return const Color(0xFFD32F2F);
      case 'tinggi': return const Color(0xFF1565C0);
      default: return Colors.grey;
    }
  }

  Future<void> _deleteHistory(
      BuildContext context, PredictionHistoryModel history) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Riwayat'),
        content: const Text('Apakah Anda yakin ingin menghapus riwayat ini?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Hapus',
                  style: TextStyle(color: Color(0xFFD32F2F)))),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      final success =
          await context.read<PredictionProvider>().deleteHistory(history.id);
      if (success && context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Riwayat berhasil dihapus.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final history =
        ModalRoute.of(context)!.settings.arguments as PredictionHistoryModel;
    final statusColor = _getStatusColor(history.hasilPrediksi);

    return Scaffold(
      backgroundColor: const Color(0xFFF1F8E9),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF2E7D32)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Detail Riwayat',
            style: TextStyle(
                color: Color(0xFF1B5E20), fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Color(0xFFD32F2F)),
            onPressed: () => _deleteHistory(context, history),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Status Header
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [statusColor.withValues(alpha: 0.8), statusColor],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Icon(Icons.monitor_heart_outlined,
                      color: Colors.white, size: 48),
                  const SizedBox(height: 8),
                  Text(
                    history.hasilLabel,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold),
                  ),
                  if (history.probabilitas != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Risiko: ${history.probabilitas!.toStringAsFixed(0)}%',
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 14),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Detail Info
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
                  const Text('Data Pemeriksaan',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1B5E20),
                          fontSize: 15)),
                  const SizedBox(height: 12),
                  if (history.child != null)
                    _InfoRow(
                        label: 'Nama Anak', value: history.child!.namaAnak),
                  _InfoRow(
                      label: 'Usia Saat Pemeriksaan',
                      value: '${history.usiaBulan} bulan'),
                  _InfoRow(
                      label: 'Tinggi Badan',
                      value: '${history.tinggiBadan} cm'),
                  _InfoRow(
                      label: 'Berat Badan',
                      value: '${history.beratBadan} kg'),
                  if (history.createdAt != null)
                    _InfoRow(
                        label: 'Tanggal Pemeriksaan',
                        value: history.createdAt!.substring(0, 10)),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Rekomendasi
            if (history.rekomendasi != null && history.rekomendasi!.isNotEmpty)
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
                      history.rekomendasi!,
                      style: TextStyle(
                          color: statusColor.withValues(alpha: 0.85),
                          fontSize: 14,
                          height: 1.5),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 24),

            // Delete Button
            SizedBox(
              height: 52,
              child: OutlinedButton.icon(
                onPressed: () => _deleteHistory(context, history),
                icon: const Icon(Icons.delete_outline,
                    color: Color(0xFFD32F2F)),
                label: const Text('Hapus Riwayat',
                    style: TextStyle(
                        color: Color(0xFFD32F2F),
                        fontWeight: FontWeight.bold,
                        fontSize: 15)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFD32F2F)),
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

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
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
