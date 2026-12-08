// components/button.dart

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class MyButton extends StatelessWidget {
  const MyButton({
    super.key,
    required this.text,
    this.onTap,
  });

  final String text;
  final void Function()? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          vertical: 14.h,   // ✅ responsive padding
          horizontal: 20.w,
        ),
        decoration: BoxDecoration(
          color: const Color.fromARGB(255, 15, 31, 174),
          borderRadius: BorderRadius.circular(28.r), // ✅ responsive radius
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // TEXT
            Text(
              text,
              style: TextStyle(
                color: Colors.white,
                fontSize: 16.sp, // ✅ responsive font
                fontWeight: FontWeight.w500,
              ),
            ),

            SizedBox(width: 8.w), // ✅ spacing horizontal

            // ICON
            Icon(
              Icons.arrow_forward,
              color: Colors.white,
              size: 18.sp, // ✅ responsive icon
            ),
          ],
        ),
      ),
    );
  }
}
