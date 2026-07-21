class UserModel {
  final int id;
  final String name;
  final String email;
  final String? photoUrl;
  final String role;       // 'user' atau 'admin'
  final bool isActive;
  final String? createdAt;
  final int? jumlahAnak;
  final int? jumlahPrediksi;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.photoUrl,
    this.role = 'user',
    this.isActive = true,
    this.createdAt,
    this.jumlahAnak,
    this.jumlahPrediksi,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      photoUrl: json['photo_url']?.toString(),
      role: json['role']?.toString() ?? 'user',
      isActive: json['is_active'] == true || json['is_active'] == 1,
      createdAt: json['created_at']?.toString(),
      jumlahAnak: (json['jumlah_anak'] as num?)?.toInt(),
      jumlahPrediksi: (json['jumlah_prediksi'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'photo_url': photoUrl,
      'role': role,
      'is_active': isActive,
    };
  }

  bool get isAdmin => role == 'admin';

  /// Tanggal daftar terformat
  String get createdAtFormatted {
    if (createdAt == null || createdAt!.isEmpty) return '-';
    try {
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

  UserModel copyWith({
    String? name,
    String? email,
    bool? isActive,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      photoUrl: photoUrl,
      role: role,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
      jumlahAnak: jumlahAnak,
      jumlahPrediksi: jumlahPrediksi,
    );
  }
}
