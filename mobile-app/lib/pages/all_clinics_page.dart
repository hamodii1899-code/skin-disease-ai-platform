// pages/all_clinics_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medicalapp/cubits/token_cubit.dart';
import 'package:medicalapp/services/clinics_service.dart';
import '../models/ClinicModel.dart';
import '../components/clinic_card.dart';
import '../const.dart';

class AllClinicsPage extends StatefulWidget {
  const AllClinicsPage({super.key});

  @override
  State<AllClinicsPage> createState() => _AllClinicsPageState();
}

class _AllClinicsPageState extends State<AllClinicsPage> {
  final List<ClinicModel> clinics = [];
  final ScrollController controller = ScrollController();

  int page = 1;
  bool loading = false;
  bool hasMore = true;

  @override
  void initState() {
    super.initState();
    fetch();

    controller.addListener(() {
      if (controller.position.pixels >=
              controller.position.maxScrollExtent - 200 &&
          !loading &&
          hasMore) {
        fetch();
      }
    });
  }

  Future<void> fetch() async {
    loading = true;
    final token = context.read<TokenCubit>().getToken();

    final res = await ClinicsService().getAllClinics(
      token: token!,
      page: page,
    );

    if (!mounted) return;

    setState(() {
      clinics.addAll(res);
      page++;
      loading = false;
      if (res.isEmpty) hasMore = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final h = size.height;
    final w = size.width;

    return Scaffold(
      backgroundColor: homecolor,
      body: SafeArea(
        child: clinics.isEmpty && loading
            ? const Center(child: CircularProgressIndicator())
            : ListView.builder(
                controller: controller,
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(
                  horizontal: w * 0.04,
                  vertical: h * 0.015,
                ),
                itemCount: clinics.length + (hasMore ? 1 : 0),
                itemBuilder: (context, i) {
                  if (i < clinics.length) {
                    return ClinicCard(clinic: clinics[i]);
                  }

                  /// 🔄 Loader آخر الصفحة
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Center(
                      child: loading
                          ? const CircularProgressIndicator()
                          : const SizedBox(),
                    ),
                  );
                },
              ),
      ),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}
