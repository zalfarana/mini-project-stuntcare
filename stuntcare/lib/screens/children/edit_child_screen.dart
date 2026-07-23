import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/child_model.dart';
import '../../providers/child_provider.dart';

class EditChildScreen extends StatefulWidget {
  const EditChildScreen({super.key});

  @override
  State<EditChildScreen> createState() => _EditChildScreenState();
}

class _EditChildScreenState extends State<EditChildScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late String _jenisKelamin;
  late DateTime _tanggalLahir;
  late ChildModel _child;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _child =
          ModalRoute.of(context)!.settings.arguments as ChildModel;
      _nameCtrl = TextEditingController(text: _child.namaAnak);
      _jenisKelamin = _child.jenisKelamin;
      _tanggalLahir = DateTime.parse(_child.tanggalLahir);
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final earliestAllowed = DateTime(now.year - 5, now.month, now.day);

    final picked = await showDatePicker(
      context: context,
      initialDate: _tanggalLahir.isBefore(earliestAllowed)
          ? earliestAllowed
          : _tanggalLahir,
      firstDate: earliestAllowed,
      lastDate: now,
      helpText: 'Pilih tanggal lahir (maks. 5 tahun lalu)',
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: Color(0xFF2E7D32)),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _tanggalLahir = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    // Validasi usia maks 60 bulan
    final now = DateTime.now();
    int usiaBulan = (now.year - _tanggalLahir.year) * 12 +
        (now.month - _tanggalLahir.month);
    if (now.day < _tanggalLahir.day) usiaBulan--;
    if (usiaBulan > ChildModel.maxUsiaDeteksi) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Hanya anak berusia 0-${ChildModel.maxUsiaDeteksi} bulan (0-5 tahun) yang dapat didaftarkan. Usia: $usiaBulan bulan.'),
          backgroundColor: const Color(0xFFF57C00),
        ),
      );
      return;
    }

    final tanggalStr =
        '${_tanggalLahir.year}-${_tanggalLahir.month.toString().padLeft(2, '0')}-${_tanggalLahir.day.toString().padLeft(2, '0')}';

    final success = await context.read<ChildProvider>().updateChild(
      _child.id,
      namaAnak: _nameCtrl.text.trim(),
      jenisKelamin: _jenisKelamin,
      tanggalLahir: tanggalStr,
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Data anak berhasil diperbarui! ✅'),
          backgroundColor: Color(0xFF2E7D32),
        ),
      );
      Navigator.pop(context, true); // Kembalikan true sebagai sinyal refresh
    } else {
      final errMsg =
          context.read<ChildProvider>().errorMessage ?? 'Gagal memperbarui data anak.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errMsg),
          backgroundColor: const Color(0xFFD32F2F),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final childProv = context.watch<ChildProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF1F8E9),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF2E7D32)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Edit Data Anak',
            style: TextStyle(
                color: Color(0xFF1B5E20), fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Nama
                    TextFormField(
                      controller: _nameCtrl,
                      textCapitalization: TextCapitalization.words,
                      decoration: _inputDecoration('Nama Anak', Icons.badge_outlined),
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return 'Nama anak wajib diisi.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    // Jenis Kelamin
                    const Text('Jenis Kelamin',
                        style: TextStyle(color: Colors.grey, fontSize: 13)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _GenderOption(
                            label: 'Laki-laki',
                            icon: Icons.male,
                            selected: _jenisKelamin == 'L',
                            color: const Color(0xFF1565C0),
                            onTap: () => setState(() => _jenisKelamin = 'L'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _GenderOption(
                            label: 'Perempuan',
                            icon: Icons.female,
                            selected: _jenisKelamin == 'P',
                            color: const Color(0xFFAD1457),
                            onTap: () => setState(() => _jenisKelamin = 'P'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Tanggal Lahir
                    const Text('Tanggal Lahir',
                        style: TextStyle(color: Colors.grey, fontSize: 13)),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: _pickDate,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF9FBF7),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE0E0E0)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_today_outlined,
                                color: Color(0xFF2E7D32), size: 20),
                            const SizedBox(width: 12),
                            Text(
                              '${_tanggalLahir.day}/${_tanggalLahir.month}/${_tanggalLahir.year}',
                              style: const TextStyle(fontSize: 15),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Submit
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: childProv.isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E7D32),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                  child: childProv.isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2.5))
                      : const Text('Simpan Perubahan',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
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

class _GenderOption extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _GenderOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.1) : const Color(0xFFF9FBF7),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? color : const Color(0xFFE0E0E0),
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: selected ? color : Colors.grey, size: 26),
            const SizedBox(height: 4),
            Text(label,
                style: TextStyle(
                    color: selected ? color : Colors.grey,
                    fontWeight:
                        selected ? FontWeight.bold : FontWeight.normal,
                    fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
