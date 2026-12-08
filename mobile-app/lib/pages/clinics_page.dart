// pages/clinics_page.dart

import 'package:flutter/material.dart';
import '../const.dart';
import 'all_clinics_page.dart';
import 'my_clinic_page.dart';
import 'upsert_clinic_page.dart';

class ClinicsPage extends StatelessWidget {
  const ClinicsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: homecolor,
        appBar: AppBar(
          backgroundColor: itemscolor,
          title: const Text('Clinics', style: TextStyle(color: Colors.white)),
          bottom: const TabBar(
            indicatorColor: Colors.white,
            tabs: [
              Tab(text: 'Add'),
              Tab(text: 'My Clinic'),
              Tab(text: 'All Clinics'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            UpsertClinicPage(),
            MyClinicPage(),
            AllClinicsPage(),
          ],
        ),
      ),
    );
  }
}
