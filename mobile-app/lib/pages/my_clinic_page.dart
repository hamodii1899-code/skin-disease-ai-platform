// pages/my_clinic_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medicalapp/cubits/token_cubit.dart';
import 'package:medicalapp/services/clinics_service.dart';
import '../components/clinic_card.dart';
import '../const.dart';

class MyClinicPage extends StatelessWidget {
  const MyClinicPage({super.key});

  @override
  Widget build(BuildContext context) {
    final token = context.read<TokenCubit>().getToken();

    final size = MediaQuery.of(context).size;
    final h = size.height;
    final w = size.width;

    return Scaffold(
      backgroundColor: homecolor,
      body: SafeArea(
        child: FutureBuilder(
          future: ClinicsService().getMyClinic(token!),
          builder: (context, snapshot) {
            /// ⏳ لا لودينغ – نفس منطقك
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox();
            }

            /// ❌ ما في عيادة
            if (!snapshot.hasData || snapshot.data == null) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: w * 0.1),
                  child: Text(
                    'You haven’t added a clinic yet',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: h * 0.02,
                      color: Colors.grey[700],
                    ),
                  ),
                ),
              );
            }

            /// ✅ في عيادة
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(
                horizontal: w * 0.04,
                vertical: h * 0.02,
              ),
              child: ClinicCard(
                clinic: snapshot.data!,
              ),
            );
          },
        ),
      ),
    );
  }
}
