// services/diseases_service.dart

import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:medicalapp/helper/api.dart';
import 'package:medicalapp/models/disease_model.dart';

class DiseasesService {

  /// GET DISEASES WITH PAGINATION ✅
  Future<List<DiseaseModel>> getalldiseases({
    required String token,
    required int page,
  }) async {
    final data = await Api().get(
      url: 'http://192.168.43.220:5000/api/diseases/all?page=$page',
      token: token,
    );

    List<DiseaseModel> diseaseslist = [];

    if (data != null && data['success'] == true) {
      final List<dynamic> diseases = data['data']['diseases'];
      for (var disease in diseases) {
        diseaseslist.add(DiseaseModel.fromJson(disease));
      }
    }

    return diseaseslist;
  }

  /// CREATE DISEASE (Doctor)
  Future<bool> createDisease({
    required String token,
    required String name,
    required String description,
    required List<String> symptoms,
    required String treatment,
    required List<File> images,
  }) async {
    var request = http.MultipartRequest(
      'POST',
      Uri.parse('http://192.168.43.220:5000/api/diseases/create'),
    );

    request.headers['Authorization'] = 'Bearer $token';

    request.fields['name'] = name;
    request.fields['description'] = description;
    request.fields['treatment'] = treatment;
    request.fields['symptoms'] = symptoms.join(',');

    for (var img in images) {
      request.files.add(
        await http.MultipartFile.fromPath('images', img.path),
      );
    }

    final response = await request.send();
    return response.statusCode == 200;
  }
}
