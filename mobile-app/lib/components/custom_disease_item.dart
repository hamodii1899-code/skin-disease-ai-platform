// components/custom_disease_item.dart

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:medicalapp/const.dart';
import 'package:medicalapp/models/disease_model.dart';

class CustomDiseaseItem extends StatelessWidget {
  const CustomDiseaseItem({super.key, required this.diseasemodel});

  final DiseaseModel diseasemodel;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          '/DiseasePage',
          arguments: diseasemodel,
        );
      },
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 20.w,
          vertical: 15.h,
        ),
        child: Card(
          color: itemscolor,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              /// IMAGE
              Container(
                height: 180.h, // ✅ responsive image height
                decoration: BoxDecoration(
                  color: itemscolor,
                  image: diseasemodel.images.isNotEmpty
                      ? DecorationImage(
                          image: NetworkImage(diseasemodel.images[0]),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: diseasemodel.images.isEmpty
                    ? Center(
                        child: Icon(
                          Icons.image_not_supported,
                          size: 40.sp, // ✅ responsive icon
                          color: Colors.grey,
                        ),
                      )
                    : null,
              ),

              /// NAME
              Container(
                padding: EdgeInsets.all(12.w),
                color: itemscolor,
                child: Text(
                  diseasemodel.name,
                  style: TextStyle(
                    fontSize: 16.sp, // ✅ responsive text
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
