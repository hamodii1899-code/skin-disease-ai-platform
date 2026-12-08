// components/comment_item.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:medicalapp/const.dart';
import 'package:medicalapp/cubits/comment_cubit.dart';
import 'package:medicalapp/cubits/token_cubit.dart';
import 'package:medicalapp/models/comment_model.dart';

class CommentItem extends StatelessWidget {
  final CommentModel comment;
  final String postId;

  const CommentItem({
    super.key,
    required this.comment,
    required this.postId,
  });

  @override
  Widget build(BuildContext context) {
    final token = context.read<TokenCubit>().getToken();

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: itemscolor,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 18.r,
            child: const Icon(Icons.person),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        comment.username,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14.sp,
                        ),
                      ),
                    ),
                    if (comment.isDoctor)
                      const Icon(Icons.star, color: Colors.amber, size: 16),
                  ],
                ),
                SizedBox(height: 4.h),
                Text(
                  comment.text,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13.sp,
                  ),
                ),
              ],
            ),
          ),
          if (token != null)
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.white),
              onPressed: () {
                context.read<CommentCubit>().removeComment(
                      token: token,
                      postId: postId,
                      commentId: comment.id,
                    );
              },
            ),
        ],
      ),
    );
  }
}
