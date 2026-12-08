// pages/upsert_clinic_page.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:medicalapp/const.dart';
import 'package:medicalapp/cubits/token_cubit.dart';
import 'package:medicalapp/services/clinics_service.dart';

class UpsertClinicPage extends StatefulWidget {
  const UpsertClinicPage({super.key});

  @override
  State<UpsertClinicPage> createState() => _UpsertClinicPageState();
}

class _UpsertClinicPageState extends State<UpsertClinicPage> {
  final _name = TextEditingController();
  final _address = TextEditingController();
  final _phone = TextEditingController();
  final _hours = TextEditingController();
  final _description = TextEditingController();

  List<String> days = [];
  List<File> images = [];

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final XFile? img = await picker.pickImage(source: ImageSource.gallery);
    if (img != null) {
      setState(() {
        images.add(File(img.path));
      });
    }
  }

  Widget _buildCard({required Widget child, required double radius}) {
    return Card(
      elevation: 6,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
      ),
      margin: EdgeInsets.symmetric(vertical: radius * 0.5),
      child: Padding(
        padding: EdgeInsets.all(radius * 0.8),
        child: child,
      ),
    );
  }

  InputDecoration _decoration(
    String label,
    IconData icon,
    double radius,
  ) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: itemscolor),
      filled: true,
      fillColor: Colors.grey[100],
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radius),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _phone.dispose();
    _hours.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final token = context.read<TokenCubit>().getToken();

    final size = MediaQuery.of(context).size;
    final h = size.height;
    final w = size.width;

    final radius = w * 0.05; // 🔥 radius نسبي

    return Scaffold(
      backgroundColor: homecolor,

      /// ================= APP BAR =================
      appBar: AppBar(
        toolbarHeight: h * 0.1, // 🔥 بدل 80
        centerTitle: true,
        title: Text(
          'Add Clinic',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: h * 0.025,
          ),
        ),
        backgroundColor: itemscolor,
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      /// ================= BODY =================
      body: Padding(
        padding: EdgeInsets.all(w * 0.04),
        child: ListView(
          children: [
            /// ================= IMAGES =================
            _buildCard(
              radius: radius,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Clinic Images',
                    style: TextStyle(
                      fontSize: h * 0.02,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: h * 0.015),
                  SizedBox(
                    height: h * 0.12,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        GestureDetector(
                          onTap: _pickImage,
                          child: Container(
                            width: h * 0.12,
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius:
                                  BorderRadius.circular(radius),
                            ),
                            child: Icon(
                              Icons.add_a_photo,
                              size: h * 0.035,
                              color: itemscolor,
                            ),
                          ),
                        ),
                        SizedBox(width: w * 0.03),
                        ...images.map(
                          (img) => Padding(
                            padding: EdgeInsets.only(right: w * 0.03),
                            child: ClipRRect(
                              borderRadius:
                                  BorderRadius.circular(radius),
                              child: Image.file(
                                img,
                                width: h * 0.12,
                                height: h * 0.12,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            /// ================= BASIC INFO =================
            _buildCard(
              radius: radius,
              child: Column(
                children: [
                  TextField(
                    controller: _name,
                    decoration: _decoration(
                      'Clinic Name',
                      Icons.local_hospital,
                      radius,
                    ),
                  ),
                  SizedBox(height: h * 0.015),
                  TextField(
                    controller: _address,
                    decoration: _decoration(
                      'Address',
                      Icons.location_on,
                      radius,
                    ),
                  ),
                ],
              ),
            ),

            /// ================= CONTACT =================
            _buildCard(
              radius: radius,
              child: Column(
                children: [
                  TextField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    decoration: _decoration(
                      'Phone Number',
                      Icons.phone,
                      radius,
                    ),
                  ),
                  SizedBox(height: h * 0.015),
                  TextField(
                    controller: _hours,
                    decoration: _decoration(
                      'Working Hours',
                      Icons.access_time,
                      radius,
                    ),
                  ),
                ],
              ),
            ),

            /// ================= DESCRIPTION =================
            _buildCard(
              radius: radius,
              child: TextField(
                controller: _description,
                maxLines: 4,
                decoration: _decoration(
                  'Description',
                  Icons.description_outlined,
                  radius,
                ),
              ),
            ),

            SizedBox(height: h * 0.03),

            /// ================= SAVE =================
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: itemscolor,
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(radius),
                  ),
                  padding:
                      EdgeInsets.symmetric(vertical: h * 0.02),
                ),
                onPressed: () async {
                  await ClinicsService().upsertClinic(
                    token: token!,
                    body: {
                      "name": _name.text.trim(),
                      "address": _address.text.trim(),
                      "contactNumber": _phone.text.trim(),
                      "workingDays": days,
                      "workingHours": _hours.text.trim(),
                      "description": _description.text.trim(),
                    },
                  );

                  if (!mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Clinic saved successfully'),
                    ),
                  );
                },
                child: Text(
                  'Add Clinic',
                  style: TextStyle(
                    fontSize: h * 0.022,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
