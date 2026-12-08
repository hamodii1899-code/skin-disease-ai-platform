// services/clinics_service.dart

import 'package:medicalapp/helper/api.dart';
import 'package:medicalapp/models/ClinicModel.dart';


class ClinicsService {

  /// 🟢 UPSERT CLINIC (Doctor)
  Future<ClinicModel> upsertClinic({
    required String token,
    required Map<String, dynamic> body,
  }) async {
    final data = await Api().post(
      url: 'http://192.168.43.220:5000/api/clinics/upsert',
      token: token,
      body: body,
    );

    return ClinicModel.fromJson(data['data']);
  }

  /// 🟢 GET MY CLINIC (Doctor)
  Future<ClinicModel?> getMyClinic(String token) async {
    final data = await Api().get(
      url: 'http://192.168.43.220:5000/api/clinics/me',
      token: token,
    );

    if (data['data'] == null) return null;
    return ClinicModel.fromJson(data['data']);
  }

  /// 🟢 GET ALL CLINICS (Pagination)
  Future<List<ClinicModel>> getAllClinics({
    required String token,
    required int page,
  }) async {
    final data = await Api().get(
      url: 'http://192.168.43.220:5000/api/clinics/all?page=$page',
      token: token,
    );

    final List list = data['data']['clinics'];
    return list.map((e) => ClinicModel.fromJson(e)).toList();
  }

  /// 🟢 GET CLINIC BY DOCTOR
  Future<ClinicModel> getClinicByDoctor(String token) async {
    final data = await Api().post(
      url: 'http://192.168.43.220:5000/api/clinics/by-doctor',
      token: token,
    );

    return ClinicModel.fromJson(data['data']);
  }
}
