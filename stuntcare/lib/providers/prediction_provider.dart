import 'package:flutter/foundation.dart';
import '../models/prediction_history_model.dart';
import '../services/prediction_service.dart';

class PredictionProvider extends ChangeNotifier {
  final PredictionService _predictionService = PredictionService();

  List<PredictionHistoryModel> _histories = [];
  Map<String, dynamic>? _lastResult;
  Map<String, dynamic>? _dashboardData;
  bool _isLoading = false;
  bool _isPredicting = false;
  String? _errorMessage;

  List<PredictionHistoryModel> get histories => _histories;
  Map<String, dynamic>? get lastResult => _lastResult;
  Map<String, dynamic>? get dashboardData => _dashboardData;
  bool get isLoading => _isLoading;
  bool get isPredicting => _isPredicting;
  String? get errorMessage => _errorMessage;

  // ─── Predict ─────────────────────────────────────────────
  Future<Map<String, dynamic>?> predict({
    required int childId,
    required double tinggiBadan,
    required double beratBadan,
  }) async {
    _isPredicting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _predictionService.predict(
        childId: childId,
        tinggiBadan: tinggiBadan,
        beratBadan: beratBadan,
      );
      _lastResult = result;
      _isPredicting = false;
      // Auto reload data to keep state in sync
      await loadDashboard();
      await loadHistories();
      notifyListeners();
      return result;
    } catch (e) {
      _errorMessage =
          'Gagal melakukan prediksi. Pastikan FastAPI service berjalan.';
      _isPredicting = false;
      notifyListeners();
      return null;
    }
  }

  // ─── Load All Histories ───────────────────────────────────
  Future<void> loadHistories() async {
    _isLoading = true;
    notifyListeners();

    try {
      _histories = await _predictionService.getHistories();
    } catch (e) {
      _errorMessage = 'Gagal memuat riwayat prediksi.';
    }

    _isLoading = false;
    notifyListeners();
  }

  // ─── Load Histories by Child ──────────────────────────────
  Future<List<PredictionHistoryModel>> getHistoriesByChild(
      int childId) async {
    try {
      return await _predictionService.getHistoriesByChild(childId);
    } catch (e) {
      return [];
    }
  }

  // ─── Delete History ───────────────────────────────────────
  Future<bool> deleteHistory(int id) async {
    try {
      await _predictionService.deleteHistory(id);
      _histories.removeWhere((h) => h.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menghapus riwayat.';
      notifyListeners();
      return false;
    }
  }

  // ─── Load Dashboard ───────────────────────────────────────
  Future<void> loadDashboard() async {
    try {
      _dashboardData = await _predictionService.getDashboard();
      notifyListeners();
    } catch (e) {
      // Silent fail untuk dashboard
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void clearLastResult() {
    _lastResult = null;
    notifyListeners();
  }
}
