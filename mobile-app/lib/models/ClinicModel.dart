// models/ClinicModel.dart

import 'package:medicalapp/models/DoctorModel.dart';

class ClinicModel {
  final String id;
  final String name;
  final String address;
  final String contactNumber;
  final List<String> workingDays;
  final String workingHours;
  final String description;
  final DoctorModel? doctor;

  ClinicModel({
    required this.id,
    required this.name,
    required this.address,
    required this.contactNumber,
    required this.workingDays,
    required this.workingHours,
    required this.description,
    this.doctor,
  });

  factory ClinicModel.fromJson(Map<String, dynamic> json) {
    return ClinicModel(
      id: json['_id'],
      name: json['name'],
      address: json['address'],
      contactNumber: json['contactNumber'],
      workingDays: List<String>.from(json['workingDays'] ?? []),
      workingHours: json['workingHours'] ?? '',
      description: json['description'] ?? '',

      /// 🔥 الحل هون
      doctor: json['doctor'] is Map<String, dynamic>
          ? DoctorModel.fromJson(json['doctor'])
          : null,
    );
  }
}
