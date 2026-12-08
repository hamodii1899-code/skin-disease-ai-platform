// pages/profile_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:medicalapp/components/custom_user_info.dart';
import 'package:medicalapp/const.dart';
import 'package:medicalapp/cubits/username_cubit.dart';
import 'package:shimmer/shimmer.dart';
import '../cubits/token_cubit.dart';
import '../models/user_model.dart';
import '../services/get_user_info_service.dart';
import '../services/logout_service.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late UserModel _user;

  Future<void> _showEditProfileDialog(BuildContext context) async {
    final nameController = TextEditingController(text: _user.name);
    final emailController = TextEditingController(text: _user.email);
    final passwordController = TextEditingController();

    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: itemscolor,
          title: const Text('Edit Profile',style: TextStyle(color: Colors.white),),
          content: SingleChildScrollView(
            child: Column(
              children: [
                 TextField(
                  controller: nameController,
            decoration:  InputDecoration(
              
              filled: true,
              fillColor: Colors.white,
              focusedBorder:  OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: const BorderSide(color: Colors.white)
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: const BorderSide(color: Colors.white)
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: const BorderSide(color: Colors.white)
              ),
              
              hintText: 'Enter new name',
              hintStyle: const TextStyle(color: Color.fromARGB(255, 116, 115, 115))
            ),
            
          ),
                const SizedBox(height: 8,),
               TextField(
                controller: emailController,
            decoration:  InputDecoration(
              
              filled: true,
              fillColor: Colors.white,
              focusedBorder:  OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: const BorderSide(color: Colors.white)
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: const BorderSide(color: Colors.white)
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: const BorderSide(color: Colors.white)
              ),
              
              hintText: 'Enter new Email',
              hintStyle: const TextStyle(color: Color.fromARGB(255, 116, 115, 115))
            ),
            
          ),
                const SizedBox(height: 8,),
                TextField(
                  obscureText: true,
                  controller: passwordController,
            decoration:  InputDecoration(
              
              filled: true,
              fillColor: Colors.white,
              focusedBorder:  OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: const BorderSide(color: Colors.white)
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: const BorderSide(color: Colors.white)
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: const BorderSide(color: Colors.white)
              ),
              
              hintText: 'Enter new Passowrd',
              hintStyle: const TextStyle(color: Color.fromARGB(255, 116, 115, 115))
            ),
            
          ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Cancel',style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold,fontSize: 15),),
            ),
            TextButton(
              onPressed: () async {
                final token = context.read<TokenCubit>().getToken();
                if (token != null) {
                  final body = {
                    'name': nameController.text,
                    'email': emailController.text,
                    'password': passwordController.text.isNotEmpty
                        ? passwordController.text
                        : null,
                  };

                  try {
                    await UserInfoService()
                        .updateuserinfo(token: token, body: body);
                    Navigator.pop(context);
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Failed to update profile: $e')),
                    );
                  }
                }
              },
              child: const Text('Save',style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold,fontSize: 15),),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final token = context.read<TokenCubit>().getToken();
    final role = context.read<UsernameCubit>().getrole();

    print(token);
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: homecolor,

      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        toolbarHeight: 80,
        centerTitle: true,
        title:
            const Text('Profile', style: TextStyle(color: Colors.white)),
        backgroundColor: itemscolor,
       
        actions: [
       
        IconButton(
  icon: const Icon(Icons.logout),
  color: Colors.white,
  onPressed: () {
    logout(context: context);
  },
),

          
        ],
      ),
      body: SingleChildScrollView(
        child: FutureBuilder<UserModel>(
          future: UserInfoService().getuserinfo(token!),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.04,
                  vertical: screenHeight * 0.02,
                ),
                child: Column(
                  children: [
                    Center(
                      child: Shimmer.fromColors(
                        baseColor: Colors.white,
                        highlightColor: Colors.grey[100]!,
                        child: Container(
                          width: screenWidth * 0.6,
                          height: screenWidth * 0.6,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.02),
                    ...List.generate(
                      3,
                      (index) => Shimmer.fromColors(
                        baseColor: Colors.white,
                        highlightColor: Colors.grey[100]!,
                        child: Card(
                          elevation: 10,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          margin: EdgeInsets.symmetric(
                            vertical: screenWidth * 0.02,
                          ),
                          child: Container(
                            width: double.infinity,
                            height: screenHeight * 0.1,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            } else if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            } else if (snapshot.hasData) {
              _user = snapshot.data!;
              if (_user.name == null ||
                  _user.email == null ||
                  _user.name!.isEmpty ||
                  _user.email!.isEmpty) {
                return Center(
                  child: Image.asset(
                    'lib/assets/patient (1).png',
                    fit: BoxFit.cover,
                    height: screenHeight * 0.5,
                    width: screenWidth * 0.7,
                  ),
                );
              }
              return Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.04,
                  vertical: screenHeight * 0.02,
                ),
                child: Column(
                  children: [
                    Center(
                      child: Image.asset(
                        'lib/assets/patient (1).png',
                        width: screenWidth * 0.6,
                        height: screenWidth * 0.6,
                      ),
                    ),
                    const SizedBox(height: 30),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 18),
                        child: IconButton(
                          onPressed: () {
                            _showEditProfileDialog(context);
                          },
                          icon: const Icon(
                            FontAwesomeIcons.userPen,
                            color: itemscolor,
                            size: 25,
                          ),
                        ),
                      ),
                    ),
                    CustomUserInfo(
                      usertext: _user.name!,
                      label: 'Username',
                    ),
                    SizedBox(height: screenHeight * 0.02),
                    CustomUserInfo(
                      usertext: _user.email!,
                      label: 'Email',
                    ),
                    SizedBox(height: screenHeight * 0.01),
                    if (role == 'doctor' && _user.medicalLicense != null)
                      CustomUserInfo(
                        usertext: _user.medicalLicense!,
                        label: 'Medical License',
                      ),
                    SizedBox(height: screenHeight * 0.02),
                  ],
                ),
              );
            } else {
              return const Center(child: Text('No data available'));
            }
          },
        ),
      ),
    );
  }
}