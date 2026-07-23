class ChildModel {
  final int id;
  final int userId;
  final String namaAnak;
  final String? fotoAnak;
  final String jenisKelamin; // 'L' atau 'P'
  final String tanggalLahir;
  final String? createdAt;

  ChildModel({
    required this.id,
    required this.userId,
    required this.namaAnak,
    this.fotoAnak,
    required this.jenisKelamin,
    required this.tanggalLahir,
    this.createdAt,
  });

  factory ChildModel.fromJson(Map<String, dynamic> json) {
    return ChildModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      userId: (json['user_id'] as num?)?.toInt() ?? 0,
      namaAnak: json['nama_anak']?.toString() ?? '',
      fotoAnak: json['foto_anak']?.toString(),
      jenisKelamin: json['jenis_kelamin']?.toString() ?? 'L',
      // Ambil hanya bagian tanggal (YYYY-MM-DD) dari ISO string
      tanggalLahir: _parseDate(json['tanggal_lahir']),
      createdAt: json['created_at']?.toString(),
    );
  }

  /// Parse berbagai format tanggal menjadi YYYY-MM-DD
  static String _parseDate(dynamic raw) {
    if (raw == null) return '';
    final str = raw.toString();
    // Jika ada 'T' (ISO 8601), ambil bagian sebelum T
    if (str.contains('T')) {
      return str.split('T').first;
    }
    // Jika ada spasi (MySQL datetime), ambil bagian pertama
    if (str.contains(' ')) {
      return str.split(' ').first;
    }
    return str;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'nama_anak': namaAnak,
      'foto_anak': fotoAnak,
      'jenis_kelamin': jenisKelamin,
      'tanggal_lahir': tanggalLahir,
      'created_at': createdAt,
    };
  }

  /// Menghitung usia anak dalam bulan berdasarkan tanggal lahir
  int get usiaBulan {
    if (tanggalLahir.isEmpty) return 0;
    try {
      final lahir = DateTime.parse(tanggalLahir);
      final sekarang = DateTime.now();
      int bulan = (sekarang.year - lahir.year) * 12 +
          (sekarang.month - lahir.month);
      // Koreksi jika hari belum lewat
      if (sekarang.day < lahir.day) bulan--;
      return bulan < 0 ? 0 : bulan;
    } catch (_) {
      return 0;
    }
  }

  /// Batas usia maksimal deteksi stunting (60 bulan / 5 tahun)
  static const int maxUsiaDeteksi = 60;

  /// Apakah anak masih bisa dideteksi stunting (usia 0-60 bulan)
  bool get canPredict => usiaBulan <= maxUsiaDeteksi;

  /// Menghitung usia anak dalam tahun
  int get usiaTahun => usiaBulan ~/ 12;

  /// Format tanggal lahir yang rapi: DD MMM YYYY
  String get tanggalLahirFormatted {
    if (tanggalLahir.isEmpty) return '-';
    try {
      final dt = DateTime.parse(tanggalLahir);
      const months = [
        '', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
        'Jul', 'Ags', 'Sep', 'Okt', 'Nov', 'Des'
      ];
      return '${dt.day} ${months[dt.month]} ${dt.year}';
    } catch (_) {
      return tanggalLahir;
    }
  }

  /// Format nama jenis kelamin
  String get jenisKelaminLabel =>
      jenisKelamin == 'L' ? 'Laki-laki' : 'Perempuan';
}
