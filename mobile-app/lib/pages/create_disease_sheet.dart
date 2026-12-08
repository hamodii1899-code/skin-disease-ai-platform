// pages/create_disease_sheet.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:medicalapp/cubits/token_cubit.dart';
import 'package:medicalapp/services/diseases_service.dart';
import 'package:medicalapp/const.dart';

class CreateDiseaseSheet extends StatefulWidget {
  const CreateDiseaseSheet({super.key});

  @override
  State<CreateDiseaseSheet> createState() => _CreateDiseaseSheetState();
}

class _CreateDiseaseSheetState extends State<CreateDiseaseSheet> {
  final name = TextEditingController();
  final desc = TextEditingController();
  final symptoms = TextEditingController();
  final treatment = TextEditingController();
  List<File> images = [];

  Future<void> pickImages() async {
    final picker = ImagePicker();
    final picked = await picker.pickMultiImage();
    if (picked.isNotEmpty) {
      setState(() {
        images = picked.map((e) => File(e.path)).toList();
      });
    }
  }

  Future<void> submit() async {
    final token = context.read<TokenCubit>().getToken();
    if (token == null) return;

    await DiseasesService().createDisease(
      token: token,
      name: name.text,
      description: desc.text,
      treatment: treatment.text,
      symptoms: symptoms.text.split(','),
      images: images,
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// HEADER
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey[400],
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              const Center(
                child: Text(
                  'Create Disease',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(height: 24),

              /// NAME
              _field(
                controller: name,
                label: 'Disease Name',
                hint: 'Enter disease name',
              ),

              const SizedBox(height: 14),

              /// DESCRIPTION
              _field(
                controller: desc,
                label: 'Description',
                hint: 'Short description',
                maxLines: 3,
              ),

              const SizedBox(height: 14),

              /// SYMPTOMS
              _field(
                controller: symptoms,
                label: 'Symptoms',
                hint: 'Separate with commas',
              ),

              const SizedBox(height: 14),

              /// TREATMENT
              _field(
                controller: treatment,
                label: 'Treatment',
                hint: 'Treatment method',
                maxLines: 2,
              ),

              const SizedBox(height: 20),

              /// IMAGES
              Text(
                'Images',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),

              const SizedBox(height: 8),

              Row(
                children: [
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: itemscolor,
                    ),
                    onPressed: pickImages,
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Pick Images'),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '${images.length} selected',
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),

              if (images.isNotEmpty) ...[
                const SizedBox(height: 12),
                SizedBox(
                  height: 80,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: images.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(width: 8),
                    itemBuilder: (_, i) => ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        images[i],
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 30),

              /// SUBMIT
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: itemscolor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: submit,
                  child: const Text(
                    'Create Disease',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }

  /// 🔹 Reusable input
  Widget _field({
    required TextEditingController controller,
    required String label,
    required String hint,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: const Color(0xffF5F7FB),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }
}
