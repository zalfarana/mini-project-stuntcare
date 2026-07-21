import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../models/child_model.dart';
import '../services/child_service.dart';

class ChildProvider extends ChangeNotifier {
  final ChildService _childService = ChildService();

  List<ChildModel> _children = [];
  ChildModel? _selectedChild;
  bool _isLoading = false;
  String? _errorMessage;

  List<ChildModel> get children => _children;
  ChildModel? get selectedChild => _selectedChild;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get jumlahAnak => _children.length;

  // ─── Load Children ───────────────────────────────────────
  Future<void> loadChildren() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _children = await _childService.getChildren();
    } catch (e) {
      _errorMessage = 'Gagal memuat data anak.';
    }

    _isLoading = false;
    notifyListeners();
  }

  // ─── Select Child ────────────────────────────────────────
  void selectChild(ChildModel child) {
    _selectedChild = child;
    notifyListeners();
  }

  // ─── Add Child ───────────────────────────────────────────
  Future<ChildModel?> addChild({
    required String namaAnak,
    required String jenisKelamin,
    required String tanggalLahir,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final newChild = await _childService.addChild(
        namaAnak: namaAnak,
        jenisKelamin: jenisKelamin,
        tanggalLahir: tanggalLahir,
      );
      _children.insert(0, newChild);
      _isLoading = false;
      notifyListeners();
      return newChild;
    } catch (e) {
      _errorMessage = 'Gagal menambahkan anak.';
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  // ─── Update Child ─────────────────────────────────────────
  Future<bool> updateChild(
    int id, {
    String? namaAnak,
    String? jenisKelamin,
    String? tanggalLahir,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final updated = await _childService.updateChild(
        id,
        namaAnak: namaAnak,
        jenisKelamin: jenisKelamin,
        tanggalLahir: tanggalLahir,
      );
      final idx = _children.indexWhere((c) => c.id == id);
      if (idx != -1) _children[idx] = updated;
      if (_selectedChild?.id == id) _selectedChild = updated;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      if (e is DioException && e.response != null) {
        final data = e.response!.data;
        _errorMessage = data is Map
            ? (data['message'] ?? 'Gagal memperbarui data anak.')
            : 'Gagal memperbarui data anak.';
      } else {
        _errorMessage = 'Gagal memperbarui data anak. Periksa koneksi.';
      }
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ─── Delete Child ─────────────────────────────────────────
  Future<bool> deleteChild(int id) async {
    try {
      await _childService.deleteChild(id);
      _children.removeWhere((c) => c.id == id);
      if (_selectedChild?.id == id) _selectedChild = null;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menghapus data anak.';
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
