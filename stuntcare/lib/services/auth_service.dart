import 'package:dio/dio.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/user_model.dart';
import 'api_service.dart';
import 'storage_service.dart';

class AuthService {
  final ApiService _api = ApiService();
  // Lazy init: hanya dibuat saat pertama kali dibutuhkan
  GoogleSignIn? _googleSignIn;
  GoogleSignIn get _gsi => _googleSignIn ??= GoogleSignIn(scopes: ['email', 'profile']);


  // ─── Register ───────────────────────────────────────────
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      final response = await _api.post('/auth/register', data: {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
      });

      final isPending = response.data['pending'] == true;
      final data = response.data['data'];
      final user = UserModel.fromJson(data['user']);

      if (isPending) {
        return {
          'success': true,
          'pending': true,
          'user': user,
          'message': response.data['message'] ?? 'Akun Anda sedang menunggu aktivasi.'
        };
      }

      final token = data['token'];
      await StorageService.saveToken(token);
      await StorageService.saveUser(user);

      return {'success': true, 'user': user, 'token': token};
    } on DioException catch (e) {
      return _handleError(e);
    }
  }

  // ─── Login Email/Password ────────────────────────────────
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _api.post('/auth/login', data: {
        'email': email,
        'password': password,
      });

      final data = response.data['data'];
      final user = UserModel.fromJson(data['user']);
      final token = data['token'];

      await StorageService.saveToken(token);
      await StorageService.saveUser(user);

      return {'success': true, 'user': user, 'token': token};
    } on DioException catch (e) {
      return _handleError(e);
    }
  }

  // ─── Login Google ────────────────────────────────────────
  Future<Map<String, dynamic>> loginWithGoogle() async {
    try {
      final googleUser = await _gsi.signIn();
      if (googleUser == null) {
        return {'success': false, 'message': 'Login Google dibatalkan.'};
      }

      final response = await _api.post('/auth/google', data: {
        'name': googleUser.displayName ?? '',
        'email': googleUser.email,
        'google_id': googleUser.id,
        'photo_url': googleUser.photoUrl,
      });

      final data = response.data['data'];
      final user = UserModel.fromJson(data['user']);
      final token = data['token'];

      await StorageService.saveToken(token);
      await StorageService.saveUser(user);

      return {'success': true, 'user': user, 'token': token};
    } on DioException catch (e) {
      return _handleError(e);
    } catch (e) {
      return {'success': false, 'message': 'Gagal login dengan Google: $e'};
    }
  }

  // ─── Get Profile ─────────────────────────────────────────
  Future<UserModel?> getProfile() async {
    try {
      final response = await _api.get('/profile');
      return UserModel.fromJson(response.data['data']);
    } catch (_) {
      return null;
    }
  }

  // ─── Logout ──────────────────────────────────────────────
  Future<void> logout() async {
    try {
      await _gsi.signOut().catchError((_) => null);
      await StorageService.clearAll();
    } catch (_) {
      // Abaikan error saat logout
    }
  }

  // ─── Error Handler ───────────────────────────────────────
  Map<String, dynamic> _handleError(DioException e) {
    if (e.response != null) {
      final data = e.response!.data;
      // Laravel validation error (422)
      if (e.response!.statusCode == 422) {
        final errors = data['errors'] as Map<String, dynamic>?;
        if (errors != null) {
          final firstError = errors.values.first;
          final message = firstError is List ? firstError.first : firstError;
          return {'success': false, 'message': message.toString()};
        }
      }
      // Other errors
      final isPending = data is Map ? data['pending'] == true : false;
      final message = data is Map ? (data['message'] ?? 'Terjadi kesalahan.') : 'Terjadi kesalahan.';
      return {
        'success': false,
        'pending': isPending,
        'message': message.toString(),
      };
    }
    return {
      'success': false,
      'message': 'Tidak dapat terhubung ke server. Periksa koneksi internet.'
    };
  }
}
