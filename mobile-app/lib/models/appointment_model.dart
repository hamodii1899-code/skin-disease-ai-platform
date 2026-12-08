// models/appointment_model.dart


class AppointmentModel {
  final String id;

  final String clinicName;
  final String clinicAddress;

  final DateTime appointmentDate;
  final String symptoms;
  final String status;
  final String notes;

  /// optional حسب الدور
  final String? doctorName;
  final String? patientName;

  AppointmentModel({
    required this.id,
    required this.clinicName,
    required this.clinicAddress,
    required this.appointmentDate,
    required this.symptoms,
    required this.status,
    required this.notes,
    this.doctorName,
    this.patientName,
  });

  factory AppointmentModel.fromJson(Map<String, dynamic> json) {
    return AppointmentModel(
      id: json['_id'],

      clinicName: json['clinic'] is Map
          ? json['clinic']['name']
          : '',

      clinicAddress: json['clinic'] is Map
          ? json['clinic']['address']
          : '',

      appointmentDate: DateTime.parse(json['appointmentDate']),

      symptoms: json['symptoms'] ?? '',
      status: json['status'] ?? '',
      notes: json['notes'] ?? '',

      /// USER SIDE
      doctorName: json['doctor'] is Map
          ? json['doctor']['name']
          : null,

      /// DOCTOR SIDE
      patientName: json['patient'] is Map
          ? json['patient']['name']
          : null,
    );
  }
}
