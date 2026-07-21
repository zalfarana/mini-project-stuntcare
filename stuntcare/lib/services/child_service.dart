import 'package:dio/dio.dart';
import 'dart:io';
import '../models/child_model.dart';
import 'api_service.dart';

class ChildService {
  final ApiService _api = ApiService();

  // ─── Get All Children ────────────────────────────────────
  Future<List<ChildModel>> getChildren() async {
    final response = await _api.get('/children');
    final List data = response.data['data'];
    return data.map((json) => ChildModel.fromJson(json)).toList();
  }

  // ─── Get Child Detail ────────────────────────────────────
  Future<ChildModel> getChild(int id) async {
    final response = await _api.get('/children/$id');
    return ChildModel.fromJson(response.data['data']);
  }

  // ─── Add Child ───────────────────────────────────────────
  Future<ChildModel> addChild({
    required String namaAnak,
    required String jenisKelamin,
    required String tanggalLahir,
  }) async {
    final response = await _api.post('/children', data: {
      'nama_anak': namaAnak,
      'jenis_kelamin': jenisKelamin,
      'tanggal_lahir': tanggalLahir,
    });
    return ChildModel.fromJson(response.data['data']);
  }

  // ─── Update Child ─────────────────────────────────────────
  Future<ChildModel> updateChild(
    int id, {
    String? namaAnak,
    String? jenisKelamin,
    String? tanggalLahir,
  }) async {
    final Map<String, dynamic> data = {};
    if (namaAnak != null) data['nama_anak'] = namaAnak;
    if (jenisKelamin != null) data['jenis_kelamin'] = jenisKelamin;
    if (tanggalLahir != null) data['tanggal_lahir'] = tanggalLahir;

    // Pakai POST ke /update (compat Flutter Web + Native)
    // Native juga bisa pakai PUT apiResource, tapi POST lebih konsisten
    final response = await _api.post('/children/$id/update', data: data);
    return ChildModel.fromJson(response.data['data']);
  }

  // ─── Delete Child ─────────────────────────────────────────
  Future<void> deleteChild(int id) async {
    await _api.delete('/children/$id');
  }

  // ─── Upload Foto Anak ─────────────────────────────────────
  Future<String> uploadPhoto(int childId, File imageFile) async {
    final formData = FormData.fromMap({
      'foto': await MultipartFile.fromFile(
        imageFile.path,
        filename: 'foto_anak_$childId.jpg',
      ),
    });

    final response = await _api.postMultipart(
      '/children/$childId/photo',
      formData,
    );

    return response.data['foto_url'] ?? '';
  }

  // ─── Upload Foto Anak (Web) ───────────────────────────────
  Future<String> uploadPhotoBytes(
    int childId,
    List<int> bytes,
    String filename,
  ) async {
    final formData = FormData.fromMap({
      'foto': MultipartFile.fromBytes(bytes, filename: filename),
    });

    final response = await _api.postMultipart(
      '/children/$childId/photo',
      formData,
    );

    return response.data['foto_url'] ?? '';
  }
}
