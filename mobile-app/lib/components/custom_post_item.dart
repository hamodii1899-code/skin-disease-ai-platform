// components/custom_post_item.dart

import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:medicalapp/const.dart';
import 'package:medicalapp/models/post_model.dart';

class CustomPostItem extends StatefulWidget {
  final PostModel postModel;

  const CustomPostItem({
    super.key,
    required this.postModel,
  });

  @override
  State<CustomPostItem> createState() => _CustomPostItemState();
}

class _CustomPostItemState extends State<CustomPostItem> {
  bool showImage = false;

  @override
  Widget build(BuildContext context) {
    final post = widget.postModel;
    final imageUrl = post.fixedImage;

    return InkWell(
      onTap: () {
        Navigator.pushNamed(
          context,
          '/PostPage',
          arguments: post,
        );
      },
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 6.w),
        child: Card(
          color: itemscolor,
          margin: EdgeInsets.all(8.w),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14.r),
          ),
          child: Padding(
            padding: EdgeInsets.all(12.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// ================= HEADER =================
                Row(
                  children: [
                    CircleAvatar(
                      radius: 18.r,
                      child: Icon(
                        FontAwesomeIcons.user,
                        size: 14.sp,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        post.username ?? '',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14.sp,
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 8.h),

                /// ================= DESCRIPTION =================
                Text(
                  post.description ?? '',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14.sp,
                  ),
                ),

                SizedBox(height: 10.h),

                /// ================= IMAGE + BLUR + SHOW MORE =================
                if (imageUrl.isNotEmpty)
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8.r),
                        child: post.isBloody
                            ? ImageFiltered(
                                imageFilter: ImageFilter.blur(
                                  sigmaX: showImage ? 0 : 12,
                                  sigmaY: showImage ? 0 : 12,
                                ),
                                child: _image(imageUrl),
                              )
                            : _image(imageUrl),
                      ),

                      /// DARK OVERLAY
                      if (post.isBloody && !showImage)
                        Container(
                          height: 200.h,
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.45),
                            borderRadius:
                                BorderRadius.circular(8.r),
                          ),
                        ),

                      /// SHOW MORE (⬅️ يظهر مباشرة)
                      if (post.isBloody && !showImage)
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                          ),
                          onPressed: () {
                            setState(() {
                              showImage = true;
                            });
                          },
                          child: Text(
                            'Show more',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 14.sp,
                            ),
                          ),
                        ),
                    ],
                  ),

                SizedBox(height: 10.h),

                /// ================= COMMENT BUTTON =================
                Row(
                  children: [
                    Icon(
                      Icons.comment,
                      color: Colors.white,
                      size: 20.sp,
                    ),
                    SizedBox(width: 6.w),
                    Text(
                      'comment',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13.sp,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// ================= IMAGE WITH FALLBACK =================
  Widget _image(String url) {
    return Image.network(
      url,
      height: 200.h,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) {
        return Container(
          height: 200.h,
          color: Colors.grey[300],
          alignment: Alignment.center,
          child: Icon(
            Icons.broken_image,
            size: 36.sp,
            color: Colors.grey,
          ),
        );
      },
    );
  }
}
