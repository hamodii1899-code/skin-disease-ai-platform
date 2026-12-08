// cubits/clinic_cubit.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medicalapp/models/ClinicModel.dart';

import 'package:medicalapp/services/clinics_service.dart';

class ClinicCubit extends Cubit<List<ClinicModel>> {
  final ClinicsService service = ClinicsService();

  ClinicCubit() : super([]);

  Future<void> loadAllClinics(String token, int page) async {
    final clinics = await service.getAllClinics(token: token, page: page);
    emit([...state, ...clinics]); // pagination
  }

  Future<ClinicModel?> loadMyClinic(String token) async {
    return await service.getMyClinic(token);
  }

  Future<void> upsertClinic(String token, Map<String, dynamic> body) async {
    await service.upsertClinic(token: token, body: body);
  }
}
