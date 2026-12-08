// pages/doctor_appointments_page.dart


import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../cubits/token_cubit.dart';
import '../services/appointment_service.dart';
import '../models/appointment_model.dart';
import '../const.dart';

class DoctorAppointmentsPage extends StatefulWidget {
  const DoctorAppointmentsPage({super.key});

  @override
  State<DoctorAppointmentsPage> createState() =>
      _DoctorAppointmentsPageState();
}

class _DoctorAppointmentsPageState extends State<DoctorAppointmentsPage> {
  String status = 'pending';

  @override
  Widget build(BuildContext context) {
    final token = context.read<TokenCubit>().getToken();
    final size = MediaQuery.of(context).size;
    final w = size.width;
    final h = size.height;

    return Scaffold(
      backgroundColor: homecolor,
      appBar: AppBar(
        toolbarHeight: 80,
        backgroundColor: itemscolor,
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
        title: const Text(
          'Appointments',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            /// ================= FILTER =================
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: w * 0.04,
                vertical: h * 0.015,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _filterButton('pending'),
                  _filterButton('accepted'),
                  _filterButton('declined'),
                ],
              ),
            ),

            /// ================= LIST =================
            Expanded(
              child: FutureBuilder<List<AppointmentModel>>(
                future: AppointmentService()
                    .getDoctorAppointments(token!, status),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  final list = snapshot.data!
                      .where((a) => a.status == status)
                      .toList();

                  if (list.isEmpty) {
                    return Center(
                      child: Text(
                        'No ${status.toUpperCase()} appointments',
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.only(bottom: h * 0.02),
                    itemCount: list.length,
                    itemBuilder: (_, i) =>
                        _appointmentCard(list[i], w),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// ================= FILTER BUTTON =================
  Widget _filterButton(String s) {
    return ChoiceChip(
      label: Text(
        s.toUpperCase(),
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      selected: status == s,
      selectedColor: itemscolor,
      backgroundColor: Colors.grey[200],
      labelStyle: TextStyle(
        color: status == s ? Colors.white : Colors.black,
      ),
      onSelected: (_) {
        setState(() => status = s);
      },
    );
  }

  /// ================= CARD =================
  Widget _appointmentCard(AppointmentModel a, double w) {
    return Card(
      margin: EdgeInsets.symmetric(
        horizontal: w * 0.04,
        vertical: 8,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// PATIENT
            Text(
              a.patientName ?? 'Patient',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              '📍 ${a.clinicName}',
              style: const TextStyle(color: Colors.grey),
            ),

            Text(
              '📅 ${DateFormat('yyyy-MM-dd – HH:mm').format(a.appointmentDate)}',
            ),

            const SizedBox(height: 6),
            Text('🩺 ${a.symptoms}'),

            const SizedBox(height: 14),

            /// ACTIONS
            if (a.status == 'pending')
              Row(
                children: [
                  /// ACCEPT
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        padding:
                            const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () => _accept(a.id),
                      child: const Text(
                        'Accept',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  /// DECLINE
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        padding:
                            const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () => _decline(a.id),
                      child: const Text(
                        'Decline',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              )
            else
              Chip(
                label: Text(
                  a.status.toUpperCase(),
                  style: const TextStyle(color: Colors.white),
                ),
                backgroundColor: a.status == 'accepted'
                    ? Colors.green
                    : Colors.red,
              ),
          ],
        ),
      ),
    );
  }

  /// ================= ACCEPT =================
  Future<void> _accept(String id) async {
    final token = context.read<TokenCubit>().getToken();

    await AppointmentService().respond(
      token: token!,
      appointmentId: id,
      status: 'accepted',
      notes: '',
    );

    setState(() {});
  }

  /// ================= DECLINE =================
  Future<void> _decline(String id) async {
    final token = context.read<TokenCubit>().getToken();

    await AppointmentService().respond(
      token: token!,
      appointmentId: id,
      status: 'declined',
      notes: '',
    );

    setState(() {});
  }
}
