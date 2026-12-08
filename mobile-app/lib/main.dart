// main.dart

// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:medicalapp/services/comment_service.dart';

// import 'cubits/comment_cubit.dart';
// import 'cubits/token_cubit.dart';
// import 'cubits/username_cubit.dart';
// import 'cubits/post_cubit_cubit.dart';

// import 'pages/main_page.dart';
// import 'pages/login_page.dart';
// import 'pages/signup_page.dart';
// import 'pages/history_page.dart';
// import 'pages/profile_page.dart';
// import 'pages/chat_bot_page.dart';
// import 'pages/explore_page.dart';
// import 'pages/post_page.dart';
// import 'pages/disease_page.dart';

// void main() {
//   runApp(const MedicalApp());
// }

// class MedicalApp extends StatelessWidget {
//   const MedicalApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MultiBlocProvider(
//       providers: [
//         BlocProvider<TokenCubit>(create: (_) => TokenCubit()),
//         BlocProvider<UsernameCubit>(create: (_) => UsernameCubit()),
//         BlocProvider<PostCubit>(create: (_) => PostCubit()),
//         // BlocProvider<CommentCubit>(create: (_) => CommentCubit()),
//         BlocProvider<CommentCubit>(
//   create: (_) => CommentCubit(CommentService()),
// ),

//       ],
//       child: MaterialApp(
//         debugShowCheckedModeBanner: false,
//         initialRoute: '/LoginPage',
//         routes: {
//           '/LoginPage': (_) => const LoginPage(),
//           '/SignUpPage': (_) => SignupPage(),
//           '/MainPage': (_) => const MainPage(),
//           '/HistoryPage': (_) => const HistoryPage(),
//           '/ProfilePage': (_) => const ProfilePage(),
//           '/ChatBotPage': (_) => const ChatBotPage(),
//           '/ExplorePage': (_) => const ExpolrePage(),
//           '/PostPage': (_) => const PostPage(),
//           '/DiseasePage': (_) => DiseasePage(),
//         },
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'services/comment_service.dart';

import 'cubits/comment_cubit.dart';
import 'cubits/token_cubit.dart';
import 'cubits/username_cubit.dart';
import 'cubits/post_cubit_cubit.dart';

import 'pages/main_page.dart';
import 'pages/login_page.dart';
import 'pages/signup_page.dart';
import 'pages/history_page.dart';
import 'pages/profile_page.dart';
import 'pages/chat_bot_page.dart';
import 'pages/explore_page.dart';
import 'pages/post_page.dart';
import 'pages/disease_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MedicalApp());
}

class MedicalApp extends StatelessWidget {
  const MedicalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<TokenCubit>(
          create: (_) => TokenCubit(),
        ),
        BlocProvider<UsernameCubit>(
          create: (_) => UsernameCubit(),
        ),
        BlocProvider<PostCubit>(
          create: (_) => PostCubit(),
        ),
        BlocProvider<CommentCubit>(
          create: (_) => CommentCubit(CommentService()),
        ),
      ],
      child: ScreenUtilInit(
        designSize: const Size(375, 812), // 📱 iPhone X baseline
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            initialRoute: '/LoginPage',
            routes: {
              '/LoginPage': (_) => const LoginPage(),
              '/SignUpPage': (_) => const SignupPage(),
              '/MainPage': (_) => const MainPage(),
              '/HistoryPage': (_) => const HistoryPage(),
              '/ProfilePage': (_) => const ProfilePage(),
              '/ChatBotPage': (_) => const ChatBotPage(),
              '/ExplorePage': (_) => const ExpolrePage(),
              '/PostPage': (_) => const PostPage(),
              '/DiseasePage': (_) =>  DiseasePage(),
            },
          );
        },
      ),
    );
  }
}
