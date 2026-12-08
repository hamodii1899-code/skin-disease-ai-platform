// components/commnet_list_view.dart

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:medicalapp/components/comment_item.dart';
import 'package:medicalapp/models/comment_model.dart';

class CommentListView extends StatelessWidget {
  final List<CommentModel> comments;
  final String postId;

  const CommentListView({
    super.key,
    required this.comments,
    required this.postId,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: EdgeInsets.only(bottom: 8.h),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: comments.length,
      itemBuilder: (_, i) {
        return CommentItem(
          comment: comments[i],
          postId: postId,
        );
      },
    );
  }
}
