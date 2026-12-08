// components/posts_list_view.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:medicalapp/components/custom_post_item.dart';
import 'package:medicalapp/cubits/post_cubit_cubit.dart';
import 'package:medicalapp/models/post_model.dart';
import 'package:shimmer/shimmer.dart';

class PostsListView extends StatelessWidget {
  const PostsListView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PostCubit, List<PostModel>>(
      builder: (context, posts) {
        if (posts.isEmpty) {
          return Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: Container(height: 300),
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: posts.length,
          itemBuilder: (_, i) {
            return CustomPostItem(
              postModel: posts.reversed.toList()[i],
            );
          },
        );
      },
    );
  }
}
