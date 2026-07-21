class AppConfig {
  // Base URL untuk API Laravel
  // Web Chrome (dev): http://localhost:8000
  // HP Fisik: ganti dengan IP lokal komputer Anda, contoh: http://192.168.1.10:8000
  static const String baseUrl = 'http://192.168.1.206:8000/api';

  // Timeout untuk HTTP requests (detik)
  static const int connectTimeout = 30;
  static const int receiveTimeout = 30;

  // Key untuk SharedPreferences
  static const String tokenKey = 'auth_token';
  static const String userKey = 'auth_user';
}
