// services/appointment_service.dart
import 'package:medicalapp/helper/api.dart';
import 'package:medicalapp/models/appointment_model.dart';

class AppointmentService {
  /// USER – CREATE
  Future<void> createAppointment({
    required String token,
    required String clinicId,
    required DateTime date,
    required String symptoms,
  }) async {
    await Api().post(
      url: 'http://192.168.43.220:5000/api/appointments/create',
      token: token,
      body: {
        "clinicId": clinicId,
        "appointmentDate": date.toIso8601String(),
        "symptoms": symptoms,
      },
    );
  }

  /// USER – MY APPOINTMENTS
  Future<List<AppointmentModel>> getMyAppointments(String token) async {
    final data = await Api().get(
      url: 'http://192.168.43.220:5000/api/appointments/my',
      token: token,
    );

    final List list = data['data'];
    return list.map((e) => AppointmentModel.fromJson(e)).toList();
  }

  /// DOCTOR – PENDING
  Future<List<AppointmentModel>> getDoctorAppointments(
      String token, String status) async {
    final data = await Api().get(
      url:
          'http://192.168.43.220:5000/api/appointments/doctor?status=$status',
      token: token,
    );

    final List list = data['data'];
    return list.map((e) => AppointmentModel.fromJson(e)).toList();
  }

  /// DOCTOR – RESPOND
  Future<void> respond({
    required String token,
    required String appointmentId,
    required String status,
    required String notes,
  }) async {
    await Api().post(
      url: 'http://192.168.43.220:5000/api/appointments/respond',
      token: token,
      body: {
        "appointmentId": appointmentId,
        "status": status,
        "notes": notes,
      },
    );
  }
}
