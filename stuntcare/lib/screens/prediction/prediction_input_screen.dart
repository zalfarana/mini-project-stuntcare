import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/child_model.dart';
import '../../providers/prediction_provider.dart';

class PredictionInputScreen extends StatefulWidget {
  const PredictionInputScreen({super.key});

  @override
  State<PredictionInputScreen> createState() => _PredictionInputScreenState();
}

class _PredictionInputScreenState extends State<PredictionInputScreen> {
  final _formKey = GlobalKey<FormState>();
  final _tinggiCtrl = TextEditingController();
  final _beratCtrl = TextEditingController();

  @override
  void dispose() {
    _tinggiCtrl.dispose();
    _beratCtrl.dispose();
    super.dispose();
  }

  Future<void> _predict() async {
    if (!_formKey.currentState!.validate()) return;

    final child =
        ModalRoute.of(context)!.settings.arguments as ChildModel;

    final result = await context.read<PredictionProvider>().predict(
          childId: child.id,
          tinggiBadan: double.parse(_tinggiCtrl.text),
          beratBadan: double.parse(_beratCtrl.text),
        );

    if (!mounted) return;

    if (result != null) {
      Navigator.pushReplacementNamed(
        context,
        '/prediction-result',
        arguments: {
          'result': result,
          'child': child,
        },
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              context.read<PredictionProvider>().errorMessage ??
                  'Prediksi gagal.'),
          backgroundColor: const Color(0xFFD32F2F),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final child =
        ModalRoute.of(context)!.settings.arguments as ChildModel;
    final predProv = context.watch<PredictionProvider>();

    // Safety guard: jika usia > 60 bulan, kembali
    if (!child.canPredict) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Deteksi stunting hanya untuk usia 0-${ChildModel.maxUsiaDeteksi} bulan. Usia anak: ${child.usiaBulan} bulan.'),
            backgroundColor: const Color(0xFFF57C00),
          ),
        );
        Navigator.pop(context);
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF1F8E9),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF2E7D32)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Cek Pertumbuhan',
            style: TextStyle(
                color: Color(0xFF1B5E20), fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Child Info Banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF2E7D32), Color(0xFF43A047)],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.white.withValues(alpha: 0.2),
                    child: const Icon(Icons.child_care,
                        color: Colors.white, size: 26),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          child.namaAnak,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16),
                        ),
                        Text(
                          '${child.jenisKelaminLabel} • ${child.usiaBulan} bulan',
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Form
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05), blurRadius: 12)
                ],
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Masukkan Data Pengukuran',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1B5E20)),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Data akan dikirim ke model ML untuk prediksi stunting',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                    const SizedBox(height: 20),

                    // Tinggi Badan
                    TextFormField(
                      controller: _tinggiCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: _inputDecoration(
                          'Tinggi Badan', 'cm', Icons.height),
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return 'Tinggi badan wajib diisi.';
                        }
                        final val = double.tryParse(v);
                        if (val == null) return 'Masukkan angka yang valid.';
                        if (val < 30 || val > 200) {
                          return 'Tinggi badan harus antara 30-200 cm.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Berat Badan
                    TextFormField(
                      controller: _beratCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: _inputDecoration(
                          'Berat Badan', 'kg', Icons.monitor_weight_outlined),
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return 'Berat badan wajib diisi.';
                        }
                        final val = double.tryParse(v);
                        if (val == null) return 'Masukkan angka yang valid.';
                        if (val < 1 || val > 100) {
                          return 'Berat badan harus antara 1-100 kg.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 8),

                    // Info
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F8E9),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.info_outline,
                              color: Color(0xFF2E7D32), size: 16),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Usia dalam bulan & jenis kelamin otomatis dihitung dari data anak.',
                              style: TextStyle(
                                  color: Color(0xFF2E7D32), fontSize: 11),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Predict Button
            SizedBox(
              height: 56,
              child: ElevatedButton.icon(
                onPressed: predProv.isPredicting ? null : _predict,
                icon: predProv.isPredicting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2.5))
                    : const Icon(Icons.analytics_outlined, size: 22),
                label: Text(
                  predProv.isPredicting ? 'Memproses...' : 'Prediksi Sekarang',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D32),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(
      String label, String suffix, IconData icon) {
    return InputDecoration(
      labelText: label,
      suffixText: suffix,
      prefixIcon: Icon(icon, color: const Color(0xFF2E7D32)),
      filled: true,
      fillColor: const Color(0xFFF9FBF7),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE0E0E0))),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE0E0E0))),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF2E7D32), width: 2)),
    );
  }
}
