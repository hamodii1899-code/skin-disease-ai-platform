// pages/home_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medicalapp/components/post_intro_item.dart';
import 'package:medicalapp/components/posts_list_view.dart';
import 'package:medicalapp/const.dart';
import 'package:medicalapp/cubits/post_cubit_cubit.dart';
import 'package:medicalapp/cubits/token_cubit.dart';
import 'package:medicalapp/cubits/username_cubit.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final username = context.read<UsernameCubit>().getUserName();
    final token = context.read<TokenCubit>().getToken();

    final size = MediaQuery.of(context).size;
    final h = size.height;
    final w = size.width;

    return BlocProvider(
      create: (_) => PostCubit()..fetchPosts(token!),
      child: Scaffold(
        backgroundColor: homecolor,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          toolbarHeight: h * 0.1, // 🔥 بدل 80
          backgroundColor: itemscolor,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                username ?? "No Name",
                style: TextStyle(
                  fontSize: h * 0.024, // 🔥 بدل 20
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: h * 0.004),
              Text(
                'Good Morning!',
                style: TextStyle(
                  fontSize: h * 0.022, // 🔥 بدل 18
                  color: Colors.white,
                ),
              ),
            ],
          ),
          actions: [
            GestureDetector(
              onTap: () => Navigator.pushNamed(context, '/ProfilePage'),
              child: Padding(
                padding: EdgeInsets.only(right: w * 0.04),
                child: CircleAvatar(
                  radius: h * 0.03, // 🔥 بدل 25
                  backgroundImage:
                      const AssetImage('lib/assets/patient (1).png'),
                ),
              ),
            ),
          ],
        ),
        body: const SingleChildScrollView(
          child: Column(
            children: [
              PostIntroItem(),
              PostsListView(),
            ],
          ),
        ),
      ),
    );
  }
}
