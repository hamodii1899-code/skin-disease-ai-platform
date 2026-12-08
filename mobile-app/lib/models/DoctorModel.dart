// models/DoctorModel.dart
class DoctorModel {
  final String id;
  final String name;
  final String email;
  final String role;

  DoctorModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  factory DoctorModel.fromJson(Map<String, dynamic> json) {
    return DoctorModel(
      id: json['_id'],
      name: json['name'],
      email: json['email'],
      role: json['role'],
    );
  }
}
