// pages/explore_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medicalapp/components/diseases_grid_view.dart';
import 'package:medicalapp/const.dart';
import 'package:medicalapp/cubits/disease_cubit.dart';
import 'package:medicalapp/cubits/token_cubit.dart';
import 'package:medicalapp/cubits/username_cubit.dart';
import 'package:medicalapp/pages/create_disease_sheet.dart';
import 'package:medicalapp/services/diseases_service.dart';

class ExpolrePage extends StatelessWidget {
  const ExpolrePage({super.key});

  @override
  Widget build(BuildContext context) {
    final role = context.read<UsernameCubit>().getrole();
    final token = context.read<TokenCubit>().getToken();

    return BlocProvider(
      create: (_) => DiseaseCubit(
        service: DiseasesService(),
        token: token!,
      ),
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: 80,
          centerTitle: true,
          title: const Text('Explore', style: TextStyle(color: Colors.white)),
          backgroundColor: itemscolor,
          automaticallyImplyLeading: false,
        ),

        /// CREATE DISEASE (Doctor only)
        floatingActionButton: role == 'doctor'
            ? FloatingActionButton(
                backgroundColor: itemscolor,
                child: const Icon(Icons.add, color: Colors.white),
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => const CreateDiseaseSheet(),
                  );
                },
              )
            : null,

        body: const DiseasesGridView(),
      ),
    );
  }
}
