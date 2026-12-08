// pages/user_clinics_page.dart

// pages/user_clinics_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medicalapp/components/clinic_card.dart';
import 'package:medicalapp/cubits/token_cubit.dart';

import 'package:medicalapp/pages/create_appointment_page.dartcreate_appointment_page.dart';
import 'package:medicalapp/services/clinics_service.dart';
import 'package:medicalapp/const.dart';

class UserClinicsPage extends StatelessWidget {
  const UserClinicsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final token = context.read<TokenCubit>().getToken();

    return Scaffold(
      backgroundColor: homecolor,

      /// APP BAR
      appBar: AppBar(
        backgroundColor: itemscolor,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Clinics',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      /// BODY
      body: FutureBuilder(
        future: ClinicsService().getAllClinics(token: token!, page: 1),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                'No clinics available',
                style: TextStyle(color: Colors.grey),
              ),
            );
          }

          final clinics = snapshot.data!;

          return ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 16),
            itemCount: clinics.length,
            separatorBuilder: (_, __) => const SizedBox(height: 16),
            itemBuilder: (_, i) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      /// CLINIC CARD
                      ClinicCard(clinic: clinics[i]),

                      const SizedBox(height: 12),

                      /// BOOK BUTTON
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: SizedBox(
                          width: double.infinity,
                          height: 45,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: itemscolor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => CreateAppointmentPage(
                                    clinic: clinics[i],
                                  ),
                                ),
                              );
                            },
                            child: const Text(
                              'Book Appointment',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
