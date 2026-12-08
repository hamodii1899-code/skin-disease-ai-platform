// components/post_intro_item.dart
// components/post_intro_item.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:medicalapp/const.dart';
import 'package:medicalapp/cubits/token_cubit.dart';
import 'package:medicalapp/cubits/username_cubit.dart';
import 'dart:io';

import '../cubits/post_cubit_cubit.dart';

class PostIntroItem extends StatefulWidget {
  const PostIntroItem({super.key});

  @override
  State<PostIntroItem> createState() => _PostIntroItemState();
}

class _PostIntroItemState extends State<PostIntroItem> {
  void _showBottomSheet(BuildContext context) {
    final token = context.read<TokenCubit>().getToken();
    final role = context.read<UsernameCubit>().getrole();
    final postCubit = context.read<PostCubit>();

    if (role == "doctor") {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Only patients can upload a post'),
          backgroundColor: Color.fromARGB(255, 159, 95, 90),
        ),
      );
      return;
    }

    final TextEditingController descriptionController =
        TextEditingController();
    File? imageFile;
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      backgroundColor: homecolor,
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return SingleChildScrollView(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Container(
            color: itemscolor,
            padding: EdgeInsets.all(20.w), // ✅ responsive
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Create a Post',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 20.h),

                  /// IMAGE PICKER
                  GestureDetector(
                    onTap: () async {
                      final ImagePicker picker = ImagePicker();
                      final XFile? image =
                          await picker.pickImage(source: ImageSource.gallery);
                      if (image != null) {
                        imageFile = File(image.path);
                        setState(() {});
                      }
                    },
                    child: Container(
                      width: double.infinity,
                      height: 150.h, // ✅ responsive
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: imageFile == null
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add_a_photo,
                                    size: 36.sp, color: Colors.grey),
                                SizedBox(height: 10.h),
                                Text(
                                  'Tap to upload a photo',
                                  style: TextStyle(
                                      color: Colors.grey,
                                      fontSize: 13.sp),
                                ),
                              ],
                            )
                          : ClipRRect(
                              borderRadius: BorderRadius.circular(10.r),
                              child:
                                  Image.file(imageFile!, fit: BoxFit.cover),
                            ),
                    ),
                  ),

                  SizedBox(height: 20.h),

                  /// DESCRIPTION FIELD
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: TextFormField(
                      maxLines: 3,
                      controller: descriptionController,
                      style: TextStyle(fontSize: 14.sp),
                      decoration: InputDecoration(
                        hintStyle:
                            TextStyle(color: Colors.grey, fontSize: 13.sp),
                        hintText: 'Description',
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20.r),
                          borderSide:
                              const BorderSide(color: Colors.white),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20.r),
                          borderSide:
                              const BorderSide(color: Colors.white),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20.r),
                          borderSide:
                              const BorderSide(color: Colors.white),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20.r),
                          borderSide:
                              const BorderSide(color: Colors.white),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please fill in the description';
                        }
                        return null;
                      },
                    ),
                  ),

                  SizedBox(height: 15.h),

                  /// POST BUTTON
                  ElevatedButton(
                    onPressed: () async {
                      if (formKey.currentState!.validate()) {
                        if (imageFile == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Please select an image'),
                              backgroundColor: Colors.red,
                            ),
                          );
                          return;
                        }

                        await postCubit.addPost(
                          token: token!,
                          image: imageFile!,
                          description: descriptionController.text,
                        );

                        Navigator.pop(context);

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Post created successfully'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      }
                    },
                    child: Text(
                      'Post',
                      style: TextStyle(fontSize: 14.sp),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 2.w),
      child: Container(
        height: 195.h, // ✅ responsive
        width: double.infinity,
        margin: EdgeInsets.symmetric(horizontal: 8.w, vertical: 12.h),
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          color: itemscolor,
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            /// GIF
            SizedBox(
              height: 130.h,
              width: 130.w,
              child:
                  Image.asset('lib/assets/output-onlinegiftools (10).gif'),
            ),

            /// TEXTS
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(left: 12.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "How do you feel?",
                      style: TextStyle(
                        fontSize: 18.sp,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      "Upload Your Post",
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      "Now To Help You",
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 14.h),

                    ElevatedButton(
                      onPressed: () => _showBottomSheet(context),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Create Post',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13.sp),
                          ),
                          SizedBox(width: 5.w),
                          Icon(
                            Icons.arrow_circle_right_rounded,
                            color: itemscolor,
                            size: 18.sp,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
