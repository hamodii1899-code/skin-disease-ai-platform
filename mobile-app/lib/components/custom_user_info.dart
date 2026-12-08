// components/custom_user_info.dart

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:medicalapp/const.dart';

class CustomUserInfo extends StatelessWidget {
  const CustomUserInfo({
    super.key,
    required this.label,
    required this.usertext,
  });

  final String label;
  final String usertext;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 10,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15.r), // ✅ responsive radius
      ),
      margin: EdgeInsets.symmetric(
        vertical: 8.h,
        horizontal: 20.w,
      ),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(16.w), // ✅ responsive padding
        decoration: BoxDecoration(
          color: itemscolor,
          borderRadius: BorderRadius.circular(15.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                color: Colors.white70,
                fontSize: 13.sp, // ✅ responsive label
                fontWeight: FontWeight.w300,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              usertext,
              style: TextStyle(
                color: Colors.white,
                fontSize: 16.sp, // ✅ responsive text
                fontWeight: FontWeight.w400,
              ),
              overflow: TextOverflow.visible,
            ),
          ],
        ),
      ),
    );
  }
}
