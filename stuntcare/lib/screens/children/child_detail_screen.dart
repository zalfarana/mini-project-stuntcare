import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/child_model.dart';
import '../../models/prediction_history_model.dart';
import '../../providers/child_provider.dart';
import '../../providers/prediction_provider.dart';

class ChildDetailScreen extends StatefulWidget {
  const ChildDetailScreen({super.key});

  @override
  State<ChildDetailScreen> createState() => _ChildDetailScreenState();
}

class _ChildDetailScreenState extends State<ChildDetailScreen> {
  List<PredictionHistoryModel> _histories = [];
  bool _loadingHistory = true;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      _loadHistory();
    }
  }

  Future<void> _loadHistory() async {
    setState(() => _loadingHistory = true);
    final child = ModalRoute.of(context)!.settings.arguments as ChildModel;
    final histories = await context
        .read<PredictionProvider>()
        .getHistoriesByChild(child.id);
    if (mounted) {
      // Urutkan dari terbaru ke terlama
      histories.sort((a, b) {
        final aDate = a.createdAt ?? '';
        final bDate = b.createdAt ?? '';
        return bDate.compareTo(aDate);
      });
      setState(() {
        _histories = histories;
        _loadingHistory = false;
      });
    }
  }

  Future<void> _deleteChild(ChildModel child) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Hapus Data Anak'),
        content: Text(
            'Yakin ingin menghapus data ${child.namaAnak}? Semua riwayat prediksi juga akan dihapus.'),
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

    if (confirm == true && mounted) {
      final success =
          await context.read<ChildProvider>().deleteChild(child.id);
      if (success && mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Data anak berhasil dihapus.')),
        );
      }
    }
  }

  /// Hitung trend tinggi badan antar dua pemeriksaan berurutan
  /// Histories sudah diurutkan terbaru → terlama (index 0 = paling baru)
  _TrendInfo? _getTrend(int index) {
    if (index >= _histories.length - 1) return null; // Tidak ada data sebelumnya
    final current = _histories[index];
    final previous = _histories[index + 1]; // Pemeriksaan sebelumnya (lebih lama)
    final diff = current.tinggiBadan - previous.tinggiBadan;
    final diffBerat = current.beratBadan - previous.beratBadan;
    return _TrendInfo(
      selisihTinggi: diff,
      selisihBerat: diffBerat,
    );
  }

  @override
  Widget build(BuildContext context) {
    final child = ModalRoute.of(context)!.settings.arguments as ChildModel;
    final isLaki = child.jenisKelamin == 'L';
    final genderColor =
        isLaki ? const Color(0xFF1565C0) : const Color(0xFFAD1457);

    return Scaffold(
      backgroundColor: const Color(0xFFF1F8E9),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF2E7D32)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Detail Anak',
            style: TextStyle(color: Color(0xFF1B5E20), fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: Color(0xFF2E7D32)),
            onPressed: () async {
              final childProv = context.read<ChildProvider>();
              final updated = await Navigator.pushNamed(
                  context, '/edit-child', arguments: child);
              // Reload riwayat & daftar anak jika berhasil disimpan
              if (updated == true && mounted) {
                childProv.loadChildren();
              }
              _loadHistory();
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Color(0xFFD32F2F)),
            onPressed: () => _deleteChild(child),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: const Color(0xFF2E7D32),
        onRefresh: _loadHistory,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Profile Card ──────────────────────────────────
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 12)
                  ],
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 46,
                      backgroundColor: genderColor.withValues(alpha: 0.1),
                      child: Icon(Icons.child_care, color: genderColor, size: 48),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      child.namaAnak,
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: genderColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        child.jenisKelaminLabel,
                        style: TextStyle(
                            color: genderColor, fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _InfoChip(
                          label: 'Usia',
                          value: '${child.usiaBulan} bln',
                          icon: Icons.cake_outlined,
                        ),
                        _InfoChip(
                          label: 'Lahir',
                          // Gunakan format tanggal yang rapi
                          value: child.tanggalLahirFormatted,
                          icon: Icons.calendar_today_outlined,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ── Pemeriksaan Terakhir Ringkasan (jika ada) ────
              if (!_loadingHistory && _histories.isNotEmpty) ...[
                _LastCheckSummaryCard(latest: _histories.first),
                const SizedBox(height: 16),
              ],

              // ── Warning jika usia > 60 bulan ─────────────────
              if (!child.canPredict) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF3E0),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFFB74D)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded,
                          color: Color(0xFFF57C00), size: 22),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Anak sudah berusia ${child.usiaBulan} bulan (>${ChildModel.maxUsiaDeteksi} bulan). Deteksi stunting hanya tersedia untuk usia 0-60 bulan.',
                          style: const TextStyle(
                              color: Color(0xFFE65100), fontSize: 12, height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // ── Predict Button ────────────────────────────────
              SizedBox(
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: child.canPredict
                      ? () async {
                          await Navigator.pushNamed(
                              context, '/prediction-input',
                              arguments: child);
                          _loadHistory();
                        }
                      : null,
                  icon: const Icon(Icons.analytics_outlined),
                  label: Text(
                    child.canPredict
                        ? 'Mulai Prediksi Stunting'
                        : 'Usia Melebihi Batas Deteksi',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E7D32),
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: Colors.grey[300],
                    disabledForegroundColor: Colors.grey[500],
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // ── Riwayat Prediksi ──────────────────────────────
              Row(
                children: [
                  const Text(
                    'Riwayat Prediksi',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1B5E20)),
                  ),
                  const Spacer(),
                  if (!_loadingHistory && _histories.isNotEmpty)
                    Text(
                      '${_histories.length} pemeriksaan',
                      style: const TextStyle(
                          color: Colors.grey, fontSize: 12),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              _loadingHistory
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: CircularProgressIndicator(
                            color: Color(0xFF2E7D32)),
                      ),
                    )
                  : _histories.isEmpty
                      ? _EmptyHistory()
                      : Column(
                          children: List.generate(_histories.length, (i) {
                            final trend = _getTrend(i);
                            return _HistoryMiniCard(
                              history: _histories[i],
                              trend: trend,
                              onDeleted: _loadHistory,
                            );
                          }),
                        ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Data class untuk trend ──────────────────────────────────────────────────
class _TrendInfo {
  final double selisihTinggi;
  final double selisihBerat;
  const _TrendInfo({required this.selisihTinggi, required this.selisihBerat});
}

// ── Widget: Info Chip ───────────────────────────────────────────────────────
class _InfoChip extends StatelessWidget {
  final String label;
  final String value;
  final IconData? icon;
  const _InfoChip({required this.label, required this.value, this.icon});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (icon != null)
          Icon(icon, size: 16, color: const Color(0xFF2E7D32)),
        const SizedBox(height: 2),
        Text(value,
            style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Color(0xFF1B5E20))),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      ],
    );
  }
}

// ── Widget: Ringkasan pemeriksaan terakhir ──────────────────────────────────
class _LastCheckSummaryCard extends StatelessWidget {
  final PredictionHistoryModel latest;
  const _LastCheckSummaryCard({required this.latest});

  Color get _color {
    switch (latest.hasilPrediksi.toLowerCase()) {
      case 'normal': return const Color(0xFF2E7D32);
      case 'stunted': return const Color(0xFFF57C00);
      case 'severely stunted': return const Color(0xFFD32F2F);
      case 'tinggi': return const Color(0xFF1565C0);
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _color.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.monitor_heart_outlined, color: _color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Pemeriksaan Terakhir',
                    style: TextStyle(color: Colors.grey, fontSize: 11)),
                const SizedBox(height: 2),
                Text(
                  '${latest.tinggiBadan} cm • ${latest.beratBadan} kg • ${latest.usiaBulan} bln',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                Text(latest.tanggalFormatted,
                    style: const TextStyle(color: Colors.grey, fontSize: 11)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: _color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              latest.hasilLabel,
              style: TextStyle(
                  color: _color, fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Widget: Empty History ───────────────────────────────────────────────────
class _EmptyHistory extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          Icon(Icons.history_toggle_off_outlined,
              size: 56, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          const Text('Belum ada riwayat prediksi',
              style: TextStyle(
                  color: Colors.grey, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          const Text('Tekan tombol prediksi untuk mulai pemeriksaan',
              style: TextStyle(color: Colors.grey, fontSize: 12),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

// ── Widget: History Mini Card dengan Trend ──────────────────────────────────
class _HistoryMiniCard extends StatelessWidget {
  final PredictionHistoryModel history;
  final _TrendInfo? trend;
  final VoidCallback? onDeleted;
  const _HistoryMiniCard({
    required this.history,
    this.trend,
    this.onDeleted,
  });

  Color get _color {
    switch (history.hasilPrediksi.toLowerCase()) {
      case 'normal': return const Color(0xFF2E7D32);
      case 'stunted': return const Color(0xFFF57C00);
      case 'severely stunted': return const Color(0xFFD32F2F);
      case 'tinggi': return const Color(0xFF1565C0);
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        await Navigator.pushNamed(context, '/history-detail', arguments: history);
        onDeleted?.call();
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.05), blurRadius: 8)
          ],
        ),
        child: Column(
          children: [
            // ── Baris utama: icon + data + badge ───────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.monitor_heart_outlined,
                        color: _color, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${history.tinggiBadan} cm • ${history.beratBadan} kg',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        Text(
                          '${history.usiaBulan} bulan • ${history.tanggalFormatted}',
                          style: const TextStyle(
                              color: Colors.grey, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _color.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          history.hasilLabel,
                          style: TextStyle(
                              color: _color,
                              fontWeight: FontWeight.bold,
                              fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // ── Baris trend (jika ada data sebelumnya) ─────────
            if (trend != null) _TrendRow(trend: trend!),
          ],
        ),
      ),
    );
  }
}

// ── Widget: Baris Trend Tinggi & Berat ─────────────────────────────────────
class _TrendRow extends StatelessWidget {
  final _TrendInfo trend;
  const _TrendRow({required this.trend});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
      child: Wrap(
        spacing: 8,
        children: [
          _TrendChip(
            label: 'Tinggi',
            selisih: trend.selisihTinggi,
            unit: 'cm',
          ),
          _TrendChip(
            label: 'Berat',
            selisih: trend.selisihBerat,
            unit: 'kg',
          ),
        ],
      ),
    );
  }
}

class _TrendChip extends StatelessWidget {
  final String label;
  final double selisih;
  final String unit;
  const _TrendChip({
    required this.label,
    required this.selisih,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    final isUp = selisih > 0;
    final isEqual = selisih == 0;
    final color = isEqual
        ? Colors.grey
        : isUp
            ? const Color(0xFF2E7D32)
            : const Color(0xFFD32F2F);
    final icon = isEqual
        ? Icons.remove
        : isUp
            ? Icons.trending_up
            : Icons.trending_down;
    final prefix = isUp ? '+' : '';
    final selisihStr =
        '$prefix${selisih.toStringAsFixed(1)} $unit';
    final desc = isEqual
        ? 'Tetap'
        : isUp
            ? 'Bertambah'
            : 'Berkurang';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 3),
          Text(
            '$label $desc $selisihStr',
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
