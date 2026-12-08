// components/custom_text_field.dart

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:medicalapp/const.dart';

class CustomTextField extends StatefulWidget {
  final String hintText;
  final bool obs;
  final String labeltxt;
  final Function(String)? onChanged;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final TextEditingController? controller;

  const CustomTextField({
    super.key,
    required this.hintText,
    required this.labeltxt,
    this.onChanged,
    this.keyboardType,
    required this.obs,
    required this.validator,
    this.controller,
  });

  @override
  _CustomTextFieldState createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  late bool _isObscured;

  @override
  void initState() {
    super.initState();
    _isObscured = widget.obs;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 30.w), // ✅ responsive
      child: SizedBox(
        width: double.infinity,
        height: 56.h, // ✅ responsive height
        child: TextFormField(
          controller: widget.controller,
          keyboardType: widget.keyboardType,
          obscureText: _isObscured,
          validator: widget.validator,
          onChanged: widget.onChanged,
          style: TextStyle(
            color: Colors.white,
            fontSize: 14.sp, // ✅ responsive text
          ),
          decoration: InputDecoration(
            labelText: widget.labeltxt,
            labelStyle: TextStyle(
              color: txtcolor,
              fontSize: 13.sp, // ✅ responsive label
            ),
            filled: true,
            fillColor: itemscolor,
            hintStyle: TextStyle(
              color: txtcolor,
              fontSize: 13.sp,
            ),
            hintText: widget.hintText,

            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20.r),
              borderSide: const BorderSide(color: itemscolor),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20.r),
              borderSide: const BorderSide(color: Colors.white),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20.r),
              borderSide: const BorderSide(color: itemscolor),
            ),

            suffixIcon: widget.obs
                ? IconButton(
                    icon: Icon(
                      _isObscured
                          ? Icons.visibility_off
                          : Icons.visibility,
                      color: Colors.white,
                      size: 18.sp, // ✅ responsive icon
                    ),
                    onPressed: () {
                      setState(() {
                        _isObscured = !_isObscured;
                      });
                    },
                  )
                : null,
          ),
        ),
      ),
    );
  }
}
