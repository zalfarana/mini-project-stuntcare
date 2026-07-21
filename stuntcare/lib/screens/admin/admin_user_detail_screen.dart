import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user_model.dart';
import '../../providers/admin_provider.dart';

class AdminUserDetailScreen extends StatelessWidget {
  const AdminUserDetailScreen({super.key});

  Future<void> _toggleActive(BuildContext context, UserModel user) async {
    final action = user.isActive ? 'nonaktifkan' : 'aktifkan';
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('${user.isActive ? "Nonaktifkan" : "Aktifkan"} User'),
        content: Text(
            'Yakin ingin $action akun ${user.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              user.isActive ? 'Nonaktifkan' : 'Aktifkan',
              style: TextStyle(
                  color: user.isActive
                      ? const Color(0xFFD32F2F)
                      : const Color(0xFF2E7D32)),
            ),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      final prov = context.read<AdminProvider>();
      final success = await prov.toggleActive(user.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(success
              ? prov.users
                      .firstWhere((u) => u.id == user.id,
                          orElse: () => user)
                      .isActive
                  ? '✅ Akun ${user.name} berhasil diaktifkan.'
                  : '✅ Akun ${user.name} berhasil dinonaktifkan.'
              : prov.errorMessage ?? 'Gagal mengubah status.'),
          backgroundColor:
              success ? const Color(0xFF2E7D32) : const Color(0xFFD32F2F),
        ));
        if (success) Navigator.pop(context);
      }
    }
  }

  Future<void> _deleteUser(BuildContext context, UserModel user) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Hapus User'),
        content: Text(
            'Yakin ingin menghapus akun ${user.name}? Semua data anak dan riwayat prediksinya juga akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus',
                style: TextStyle(color: Color(0xFFD32F2F))),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      final prov = context.read<AdminProvider>();
      final success = await prov.deleteUser(user.id);
      if (context.mounted) {
        if (success) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('✅ Akun ${user.name} berhasil dihapus.'),
            backgroundColor: const Color(0xFF2E7D32),
          ));
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(prov.errorMessage ?? 'Gagal menghapus user.'),
            backgroundColor: const Color(0xFFD32F2F),
          ));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ModalRoute.of(context)!.settings.arguments as UserModel;
    // Watch so badge updates if toggled
    final currentUser = context.watch<AdminProvider>().users.firstWhere(
          (u) => u.id == user.id,
          orElse: () => user,
        );

    final isActive = currentUser.isActive;
    final statusColor =
        isActive ? const Color(0xFF2E7D32) : const Color(0xFFD32F2F);

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF1A237E)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Detail User',
            style: TextStyle(
                color: Color(0xFF1A237E), fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: Color(0xFF3949AB)),
            tooltip: 'Edit User',
            onPressed: () async {
              await Navigator.pushNamed(context, '/admin-edit-user',
                  arguments: currentUser);
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Color(0xFFD32F2F)),
            tooltip: 'Hapus User',
            onPressed: () => _deleteUser(context, currentUser),
          ),
        ],
      ),
      body: SingleChildScrollView(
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
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 46,
                        backgroundColor:
                            const Color(0xFF3949AB).withValues(alpha: 0.1),
                        backgroundImage: currentUser.photoUrl != null
                            ? NetworkImage(currentUser.photoUrl!)
                            : null,
                        child: currentUser.photoUrl == null
                            ? Text(
                                currentUser.name.isNotEmpty
                                    ? currentUser.name[0].toUpperCase()
                                    : '?',
                                style: const TextStyle(
                                    color: Color(0xFF3949AB),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 32),
                              )
                            : null,
                      ),
                      Positioned(
                        bottom: 2,
                        right: 2,
                        child: Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: statusColor,
                            shape: BoxShape.circle,
                            border:
                                Border.all(color: Colors.white, width: 2),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(currentUser.name,
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(currentUser.email,
                      style: const TextStyle(
                          color: Colors.grey, fontSize: 13)),
                  const SizedBox(height: 12),
                  // Status badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 5),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                            isActive
                                ? Icons.check_circle_outline
                                : Icons.cancel_outlined,
                            color: statusColor,
                            size: 14),
                        const SizedBox(width: 4),
                        Text(
                          isActive ? 'Aktif' : 'Nonaktif',
                          style: TextStyle(
                              color: statusColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── Info Cards ────────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: _InfoCard(
                    icon: Icons.child_care,
                    label: 'Jumlah Anak',
                    value: '${currentUser.jumlahAnak ?? 0}',
                    color: const Color(0xFF3949AB),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _InfoCard(
                    icon: Icons.monitor_heart_outlined,
                    label: 'Prediksi',
                    value: '${currentUser.jumlahPrediksi ?? 0}',
                    color: const Color(0xFF00897B),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _InfoCard(
                    icon: Icons.calendar_today_outlined,
                    label: 'Bergabung',
                    value: currentUser.createdAtFormatted,
                    color: const Color(0xFF6D4C41),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // ── Toggle Aktif/Nonaktif Button ──────────────────
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () => _toggleActive(context, currentUser),
                icon: Icon(isActive
                    ? Icons.block_outlined
                    : Icons.check_circle_outline),
                label: Text(
                  isActive ? 'Nonaktifkan Akun' : 'Aktifkan Akun',
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      isActive ? const Color(0xFFD32F2F) : const Color(0xFF2E7D32),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // ── Edit Button ───────────────────────────────────
            SizedBox(
              height: 52,
              child: OutlinedButton.icon(
                onPressed: () async {
                  await Navigator.pushNamed(context, '/admin-edit-user',
                      arguments: currentUser);
                },
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Edit Data User',
                    style: TextStyle(
                        fontSize: 15, fontWeight: FontWeight.bold)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF3949AB),
                  side: const BorderSide(color: Color(0xFF3949AB)),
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

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  const _InfoCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.04), blurRadius: 8)
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 6),
          Text(value,
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: color),
              textAlign: TextAlign.center),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(color: Colors.grey, fontSize: 10),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
