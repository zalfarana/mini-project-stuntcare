import '../models/prediction_history_model.dart';
import 'api_service.dart';

class PredictionService {
  final ApiService _api = ApiService();

  // ─── Prediksi Stunting ────────────────────────────────────
  Future<Map<String, dynamic>> predict({
    required int childId,
    required double tinggiBadan,
    required double beratBadan,
  }) async {
    final response = await _api.post('/predict', data: {
      'child_id': childId,
      'tinggi_badan': tinggiBadan,
      'berat_badan': beratBadan,
    });

    return response.data['data'] as Map<String, dynamic>;
  }

  // ─── Get All Histories ────────────────────────────────────
  Future<List<PredictionHistoryModel>> getHistories() async {
    final response = await _api.get('/histories');
    final List data = response.data['data'];
    return data
        .map((json) => PredictionHistoryModel.fromJson(json))
        .toList();
  }

  // ─── Get History by Child ─────────────────────────────────
  Future<List<PredictionHistoryModel>> getHistoriesByChild(int childId) async {
    final response = await _api.get('/children/$childId/histories');
    final List data = response.data['data'];
    return data
        .map((json) => PredictionHistoryModel.fromJson(json))
        .toList();
  }

  // ─── Get History Detail ───────────────────────────────────
  Future<PredictionHistoryModel> getHistory(int id) async {
    final response = await _api.get('/histories/$id');
    return PredictionHistoryModel.fromJson(response.data['data']);
  }

  // ─── Delete History ───────────────────────────────────────
  Future<void> deleteHistory(int id) async {
    await _api.post('/histories/$id/delete');
  }

  // ─── Get Dashboard Data ───────────────────────────────────
  Future<Map<String, dynamic>> getDashboard() async {
    final response = await _api.get('/dashboard');
    return response.data['data'] as Map<String, dynamic>;
  }
}
