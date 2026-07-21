import '../models/user_model.dart';
import 'api_service.dart';

class AdminService {
  final ApiService _api = ApiService();

  // ─── Stats ───────────────────────────────────────────────
  Future<Map<String, int>> getStats() async {
    final response = await _api.get('/admin/stats');
    final data = response.data['data'] as Map<String, dynamic>;
    return {
      'total_users':       (data['total_users'] as num?)?.toInt() ?? 0,
      'active_users':      (data['active_users'] as num?)?.toInt() ?? 0,
      'inactive_users':    (data['inactive_users'] as num?)?.toInt() ?? 0,
      'total_children':    (data['total_children'] as num?)?.toInt() ?? 0,
      'total_predictions': (data['total_predictions'] as num?)?.toInt() ?? 0,
    };
  }

  // ─── Get All Users ────────────────────────────────────────
  Future<List<UserModel>> getUsers({String? search}) async {
    final response = await _api.get('/admin/users',
        params: search != null && search.isNotEmpty ? {'search': search} : null);
    final List data = response.data['data'];
    return data.map((json) => UserModel.fromJson(json)).toList();
  }

  // ─── Get User Detail ──────────────────────────────────────
  Future<UserModel> getUser(int id) async {
    final response = await _api.get('/admin/users/$id');
    return UserModel.fromJson(response.data['data']);
  }

  // ─── Update User ──────────────────────────────────────────
  Future<UserModel> updateUser(int id, {String? name, String? email}) async {
    final Map<String, dynamic> data = {};
    if (name != null) data['name'] = name;
    if (email != null) data['email'] = email;
    final response = await _api.post('/admin/users/$id/update', data: data);
    return UserModel.fromJson(response.data['data']);
  }

  // ─── Toggle Aktif/Nonaktif ────────────────────────────────
  Future<UserModel> toggleActive(int id) async {
    final response = await _api.post('/admin/users/$id/toggle');
    return UserModel.fromJson(response.data['data']);
  }

  // ─── Delete User ──────────────────────────────────────────
  Future<void> deleteUser(int id) async {
    await _api.delete('/admin/users/$id');
  }
}
