import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  UserModel? _user;
  bool _isLoading = false;
  bool _isLoggedIn = false;
  String? _errorMessage;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _isLoggedIn;
  bool get isAdmin => _user?.isAdmin ?? false;
  /// Route tujuan setelah login berdasarkan role
  String get homeRoute => isAdmin ? '/admin-dashboard' : '/dashboard';
  String? get errorMessage => _errorMessage;

  // ─── Init (cek token lokal saat app start) ───────────────
  Future<void> checkLoginStatus() async {
    _isLoading = true;
    notifyListeners();

    final loggedIn = await StorageService.isLoggedIn();
    if (loggedIn) {
      _user = await StorageService.getUser();
      _isLoggedIn = true;
    } else {
      _isLoggedIn = false;
    }

    _isLoading = false;
    notifyListeners();
  }

  // ─── Register ────────────────────────────────────────────
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _authService.register(
      name: name,
      email: email,
      password: password,
      passwordConfirmation: passwordConfirmation,
    );

    _isLoading = false;

    if (result['success'] == true) {
      final pending = result['pending'] == true;
      if (!pending) {
        _user = result['user'];
        _isLoggedIn = true;
      }
      notifyListeners();
      return {
        'success': true,
        'pending': pending,
        'message': result['message'] ?? 'Registrasi berhasil.'
      };
    } else {
      _errorMessage = result['message'];
      notifyListeners();
      return {
        'success': false,
        'pending': false,
        'message': _errorMessage ?? 'Registrasi gagal.'
      };
    }
  }

  // ─── Login Email/Password ─────────────────────────────────
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _authService.login(
      email: email,
      password: password,
    );

    _isLoading = false;

    if (result['success'] == true) {
      _user = result['user'];
      _isLoggedIn = true;
      notifyListeners();
      return true;
    } else {
      _errorMessage = result['message'];
      notifyListeners();
      return false;
    }
  }

  // ─── Login Google ─────────────────────────────────────────
  Future<bool> loginWithGoogle() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _authService.loginWithGoogle();

    _isLoading = false;

    if (result['success'] == true) {
      _user = result['user'];
      _isLoggedIn = true;
      notifyListeners();
      return true;
    } else {
      _errorMessage = result['message'];
      notifyListeners();
      return false;
    }
  }

  // ─── Logout ───────────────────────────────────────────────
  Future<void> logout() async {
    await _authService.logout();
    _user = null;
    _isLoggedIn = false;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
