// components/clinic_card.dart


import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../models/ClinicModel.dart';
import '../const.dart';

class ClinicCard extends StatelessWidget {
  final ClinicModel clinic;

  const ClinicCard({super.key, required this.clinic});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: 16.w,
        vertical: 10.h,
      ),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: itemscolor,
        borderRadius: BorderRadius.circular(18.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// NAME
          Text(
            clinic.name,
            style: TextStyle(
              color: Colors.white,
              fontSize: 18.sp, // ✅ responsive
              fontWeight: FontWeight.bold,
            ),
          ),

          SizedBox(height: 12.h),

          _row(Icons.location_on, clinic.address),
          _row(Icons.phone, clinic.contactNumber),
          _row(Icons.calendar_today, clinic.workingDays.join(', ')),
          _row(Icons.access_time, clinic.workingHours),

          if (clinic.description.isNotEmpty) ...[
            SizedBox(height: 12.h),
            Text(
              clinic.description,
              style: TextStyle(
                color: Colors.white70,
                fontSize: 13.sp, // ✅ responsive
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _row(IconData icon, String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6.h),
      child: Row(
        children: [
          Icon(
            icon,
            color: Colors.white70,
            size: 18.sp, // ✅ responsive icon
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: Colors.white,
                fontSize: 14.sp, // ✅ responsive text
              ),
            ),
          ),
        ],
      ),
    );
  }
}
