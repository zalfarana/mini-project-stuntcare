import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/admin_service.dart';

class AdminProvider extends ChangeNotifier {
  final AdminService _adminService = AdminService();

  List<UserModel> _users = [];
  UserModel? _selectedUser;
  Map<String, int> _stats = {};
  bool _isLoading = false;
  bool _isStatsLoading = false;
  String? _errorMessage;

  List<UserModel> get users => _users;
  UserModel? get selectedUser => _selectedUser;
  Map<String, int> get stats => _stats;
  bool get isLoading => _isLoading;
  bool get isStatsLoading => _isStatsLoading;
  String? get errorMessage => _errorMessage;

  // ─── Load Stats ───────────────────────────────────────────
  Future<void> loadStats() async {
    _isStatsLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _stats = await _adminService.getStats();
    } catch (_) {
      _stats = {};
    }
    _isStatsLoading = false;
    notifyListeners();
  }

  // ─── Load Users ───────────────────────────────────────────
  Future<void> loadUsers({String? search}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _users = await _adminService.getUsers(search: search);
    } catch (e) {
      _errorMessage = _extractError(e, 'Gagal memuat data user.');
    }
    _isLoading = false;
    notifyListeners();
  }

  // ─── Select User ──────────────────────────────────────────
  void selectUser(UserModel user) {
    _selectedUser = user;
    notifyListeners();
  }

  // ─── Toggle Aktif ─────────────────────────────────────────
  Future<bool> toggleActive(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final updated = await _adminService.toggleActive(id);
      final idx = _users.indexWhere((u) => u.id == id);
      if (idx != -1) _users[idx] = updated;
      if (_selectedUser?.id == id) _selectedUser = updated;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = _extractError(e, 'Gagal mengubah status user.');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ─── Update User ──────────────────────────────────────────
  Future<bool> updateUser(int id, {String? name, String? email}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final updated = await _adminService.updateUser(id, name: name, email: email);
      final idx = _users.indexWhere((u) => u.id == id);
      if (idx != -1) _users[idx] = updated;
      if (_selectedUser?.id == id) _selectedUser = updated;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = _extractError(e, 'Gagal memperbarui data user.');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ─── Delete User ──────────────────────────────────────────
  Future<bool> deleteUser(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _adminService.deleteUser(id);
      _users.removeWhere((u) => u.id == id);
      if (_selectedUser?.id == id) _selectedUser = null;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = _extractError(e, 'Gagal menghapus user.');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  String _extractError(Object e, String fallback) {
    if (e is DioException && e.response != null) {
      final data = e.response!.data;
      if (data is Map) return data['message']?.toString() ?? fallback;
    }
    return fallback;
  }
}
