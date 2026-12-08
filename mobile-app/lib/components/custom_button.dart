// components/custom_button.dart

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key,
    required this.hint,
    this.onTap,
    required this.hintColor,
    required this.buttonColor,
  });

  final VoidCallback? onTap;
  final String hint;
  final Color hintColor;
  final Color buttonColor;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 56.h,        // ✅ responsive height
        width: 220.w,       // ✅ responsive width
        decoration: BoxDecoration(
          color: buttonColor,
          borderRadius: BorderRadius.circular(30.r), // ✅ responsive radius
        ),
        child: Center(
          child: Text(
            hint,
            style: TextStyle(
              color: hintColor,
              fontSize: 18.sp, // ✅ responsive font
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
