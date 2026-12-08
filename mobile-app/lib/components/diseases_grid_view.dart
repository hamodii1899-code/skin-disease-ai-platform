// components/diseases_grid_view.dart


import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:medicalapp/components/custom_disease_item.dart';
import 'package:medicalapp/cubits/disease_cubit.dart';
import 'package:medicalapp/models/disease_model.dart';

class DiseasesGridView extends StatefulWidget {
  const DiseasesGridView({super.key});

  @override
  State<DiseasesGridView> createState() => _DiseasesGridViewState();
}

class _DiseasesGridViewState extends State<DiseasesGridView> {
  final ScrollController _controller = ScrollController();

  @override
  void initState() {
    super.initState();

    _controller.addListener(() {
      if (_controller.position.pixels >=
          _controller.position.maxScrollExtent - 200.h) { // ✅ responsive trigger
        context.read<DiseaseCubit>().loadNextPage();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DiseaseCubit, List<DiseaseModel>>(
      builder: (context, diseases) {
        if (diseases.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        return ListView.builder(
          controller: _controller,
          padding: EdgeInsets.only(top: 8.h, bottom: 16.h), // ✅ responsive padding
          itemCount: diseases.length,
          itemBuilder: (context, index) {
            return CustomDiseaseItem(
              diseasemodel: diseases[index],
            );
          },
        );
      },
    );
  }
}
