// models/clinic_response_model.dart


import 'package:medicalapp/models/ClinicModel.dart';

class ClinicResponse {
  final List<ClinicModel> clinics;
  final int totalPages;
  final int currentPage;

  ClinicResponse({
    required this.clinics,
    required this.totalPages,
    required this.currentPage,
  });

  factory ClinicResponse.fromJson(Map<String, dynamic> json) {
    return ClinicResponse(
      clinics: List<ClinicModel>.from(
        json['data']['clinics'].map((e) => ClinicModel.fromJson(e)),
      ),
      totalPages: json['data']['totalPages'],
      currentPage: json['data']['currentPage'],
    );
  }
}
