// pages/login_page.dart


import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medicalapp/components/custom_button.dart';
import 'package:medicalapp/const.dart';
import 'package:medicalapp/cubits/token_cubit.dart';
import 'package:medicalapp/cubits/username_cubit.dart';
import '../components/custom_text_field.dart';
import '../services/login_service.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isLoading = false;

  Future<void> _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      final response = await login(body: {
        'email': _emailController.text,
        'password': _passwordController.text,
      });

      setState(() {
        _isLoading = false;
      });

      if (response['status']) {
        context.read<TokenCubit>().setToken(response['token']);
        context.read<UsernameCubit>().setUsername(
          role: response['role'],
          username: response['name'],
        );

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Login successful!')),
        );
        Navigator.pushReplacementNamed(context, '/MainPage');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response['error'] ?? 'Login failed')),
        );
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final h = size.height;
    final w = size.width;

    return Scaffold(
      body: Container(
        height: double.infinity,
        width: double.infinity,
        decoration: const BoxDecoration(color: homecolor),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.only(top: h * 0.02),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    SizedBox(height: h * 0.02),

                    /// TITLE
                    Text(
                      "Login",
                      style: TextStyle(
                        fontSize: w * 0.085,
                        fontWeight: FontWeight.bold,
                        color: itemscolor,
                      ),
                    ),

                    SizedBox(height: h * 0.03),

                    /// IMAGE
                    Image.asset(
                      'lib/assets/output-onlinegiftools (8).gif',
                      height: h * 0.38,
                      width: w * 0.75,
                      fit: BoxFit.contain,
                    ),

                    /// EMAIL
                    CustomTextField(
                      controller: _emailController,
                      hintText: "Enter Your Email ...",
                      labeltxt: "Email",
                      obs: false,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your email';
                        }
                        return null;
                      },
                      onChanged: (value) {},
                    ),

                    SizedBox(height: h * 0.025),

                    /// PASSWORD
                    CustomTextField(
                      controller: _passwordController,
                      hintText: "Enter Your Password",
                      labeltxt: "Password",
                      obs: true,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your password';
                        }
                        return null;
                      },
                      onChanged: (value) {},
                    ),

                    SizedBox(height: h * 0.03),

                    /// BUTTON
                    _isLoading
                        ? const CircularProgressIndicator()
                        : CustomButton(
                            hint: "Submit",
                            hintColor: Colors.white,
                            buttonColor: itemscolor,
                            onTap: _handleLogin,
                          ),

                    SizedBox(height: h * 0.02),

                    /// SIGN UP
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Don\'t have an account?',
                          style: TextStyle(
                            color: itemscolor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.pushNamed(context, '/SignUpPage');
                          },
                          child: const Padding(
                            padding: EdgeInsets.only(left: 4),
                            child: Text(
                              'Create an account',
                              style: TextStyle(
                                decoration: TextDecoration.underline,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: h * 0.02),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
