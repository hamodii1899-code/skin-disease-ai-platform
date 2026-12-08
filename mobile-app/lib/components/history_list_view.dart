// components/history_list_view.dart


import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:medicalapp/components/custom_post_item.dart';
import 'package:medicalapp/cubits/token_cubit.dart';
import 'package:medicalapp/models/post_model.dart';
import 'package:medicalapp/services/post_service.dart';
import 'package:shimmer/shimmer.dart';

class HistoryListView extends StatelessWidget {
  const HistoryListView({super.key});

  @override
  Widget build(BuildContext context) {
    final token = context.read<TokenCubit>().getToken();

    return FutureBuilder<List<PostModel>>(
      future: PostService().getHistoryPosts(token!),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: ListView.builder(
              padding: EdgeInsets.symmetric(vertical: 8.h),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 5,
              itemBuilder: (context, index) {
                return Padding(
                  padding: EdgeInsets.all(8.w),
                  child: Card(
                    color: Colors.white,
                    margin: EdgeInsets.all(8.w),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(12.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 18.r,
                                backgroundColor: Colors.grey,
                              ),
                              SizedBox(width: 10.w),
                              Container(
                                width: 100.w,
                                height: 14.h,
                                color: Colors.grey,
                              ),
                            ],
                          ),
                          SizedBox(height: 10.h),
                          Container(
                            width: double.infinity,
                            height: 14.h,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 10.h),
                          Container(
                            width: double.infinity,
                            height: 180.h,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 10.h),
                          Center(
                            child: Container(
                              width: 100.w,
                              height: 14.h,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        } else if (snapshot.hasError) {
          return Center(
            child: Text(
              'Error: ${snapshot.error}',
              style: TextStyle(fontSize: 14.sp),
            ),
          );
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(30.w),
              child: Image.asset(
                'lib/assets/empty-cart.png',
                width: 200.w,
              ),
            ),
          );
        } else {
          final posts = snapshot.data!;
          return ListView.builder(
            padding: EdgeInsets.only(bottom: 16.h),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: posts.length,
            itemBuilder: (context, index) {
              return CustomPostItem(postModel: posts[index]);
            },
          );
        }
      },
    );
  }
}
