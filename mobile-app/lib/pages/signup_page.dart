// pages/signup_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medicalapp/components/custom_button.dart';
import 'package:medicalapp/components/custom_text_field.dart';
import 'package:medicalapp/const.dart';
import 'package:medicalapp/cubits/token_cubit.dart';
import 'package:medicalapp/cubits/username_cubit.dart';
import 'package:medicalapp/services/signup_service.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _userNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _medicalLicenseController =
      TextEditingController();

  bool _isLoading = false;
  String _selectedRole = 'patient';

  Future<void> _register() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final body = {
        'name': _userNameController.text,
        'email': _emailController.text,
        'password': _passwordController.text,
        'role': _selectedRole,
      };

      if (_selectedRole == 'doctor') {
        body['medicalLicense'] = _medicalLicenseController.text;
      }

      final response = await signUp(body: body);

      setState(() => _isLoading = false);

      if (response['status']) {
        context.read<TokenCubit>().setToken(response['token']);
        context.read<UsernameCubit>().setUsername(
              role: response['role'],
              username: response['name'],
            );

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Account created successfully')),
        );
        Navigator.pushReplacementNamed(context, '/MainPage');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response['error'] ?? "Registration failed"),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final h = size.height;
    final w = size.width;

    return Scaffold(
      body: Container(
        width: w,
        height: h,
        color: homecolor,
        child: SafeArea(
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  AppBar(
                    toolbarHeight: h * 0.1,
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                    centerTitle: true,
                    leading: IconButton(
                      icon: const Icon(Icons.arrow_back, color: itemscolor),
                      onPressed: () => Navigator.pop(context),
                    ),
                    title: const Text(
                      "SignUp",
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: itemscolor,
                      ),
                    ),
                  ),

                  SizedBox(height: h * 0.02),

                  Image.asset(
                    'lib/assets/output-onlinegiftools (9).gif',
                    height: h * 0.25,
                    width: w * 0.7,
                    fit: BoxFit.contain,
                  ),

                  SizedBox(height: h * 0.03),

                  CustomTextField(
                    controller: _userNameController,
                    hintText: "Enter Your Name ...",
                    labeltxt: "Name",
                    obs: false,
                    validator: (value) =>
                        value == null || value.isEmpty ? 'Name is required' : null,
                  ),

                  SizedBox(height: h * 0.02),

                  CustomTextField(
                    controller: _emailController,
                    hintText: "Enter Your Email ...",
                    labeltxt: "Email Address",
                    obs: false,
                    validator: (value) =>
                        value == null || value.isEmpty ? 'Email is required' : null,
                  ),

                  SizedBox(height: h * 0.02),

                  CustomTextField(
                    controller: _passwordController,
                    hintText: "Enter Your Password ...",
                    labeltxt: "Password",
                    obs: true,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Password is required';
                      }
                      if (value.length < 6) {
                        return 'Password must be at least 6 characters';
                      }
                      return null;
                    },
                  ),

                  SizedBox(height: h * 0.03),

                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: w * 0.08),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Select Role:",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: itemscolor,
                          ),
                        ),
                        RadioListTile<String>(
                          title: const Text("User",
                              style: TextStyle(color: itemscolor)),
                          value: 'patient',
                          groupValue: _selectedRole,
                          onChanged: (v) => setState(() => _selectedRole = v!),
                        ),
                        RadioListTile<String>(
                          title: const Text("Doctor",
                              style: TextStyle(color: itemscolor)),
                          value: 'doctor',
                          groupValue: _selectedRole,
                          onChanged: (v) => setState(() => _selectedRole = v!),
                        ),
                      ],
                    ),
                  ),

                  if (_selectedRole == 'doctor')
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: w * 0.1),
                      child: CustomTextField(
                        controller: _medicalLicenseController,
                        hintText: "Enter Your Medical License ...",
                        labeltxt: "Medical License",
                        obs: false,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Medical License is required';
                          }
                          return null;
                        },
                      ),
                    ),

                  SizedBox(height: h * 0.03),

                  _isLoading
                      ? const CircularProgressIndicator()
                      : CustomButton(
                          hint: "Submit",
                          hintColor: Colors.white,
                          buttonColor: itemscolor,
                          onTap: _register,
                        ),

                  SizedBox(height: h * 0.03),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
