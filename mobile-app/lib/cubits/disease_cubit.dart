// cubits/disease_cubit.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medicalapp/models/disease_model.dart';
import 'package:medicalapp/services/diseases_service.dart';

class DiseaseCubit extends Cubit<List<DiseaseModel>> {
  final DiseasesService service;
  final String token;

  int _page = 1;
  bool _isLoading = false;
  bool _hasMore = true;

  DiseaseCubit({
    required this.service,
    required this.token,
  }) : super([]) {
    loadFirstPage();
  }

  Future<void> loadFirstPage() async {
    _page = 1;
    _hasMore = true;
    emit([]);
    await _load();
  }

  Future<void> loadNextPage() async {
    if (_isLoading || !_hasMore) return;
    _page++;
    await _load();
  }

  Future<void> _load() async {
    _isLoading = true;

    final newDiseases = await service.getalldiseases(
      token: token,
      page: _page,
    );

    if (newDiseases.isEmpty) {
      _hasMore = false;
    } else {
      emit([...state, ...newDiseases]);
    }

    _isLoading = false;
  }
}
