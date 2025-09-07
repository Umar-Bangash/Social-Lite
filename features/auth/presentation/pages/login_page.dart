/*

 Login Page: on this page an existing user can login with
 - email
 - password

 Once the user successfully login they will be redirected to home page.

 if the user dont have an account they can go to register page from here 
 to create one.

 */

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_lite/features/auth/presentation/components/my_button.dart';
import 'package:social_lite/features/auth/presentation/components/my_textfield.dart';
import 'package:social_lite/features/auth/presentation/cubits/auth_cubit.dart';

class LoginPage extends StatefulWidget {
  final void Function()? onTap;
  const LoginPage({required this.onTap, super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // text controllers ...
  final emailController = TextEditingController();
  final pwdController = TextEditingController();

  // login button pressed
  void login() {
    // prepeare eamil & password
    final String email = emailController.text;
    final String pw = pwdController.text;

    // authcubit
    final authcubit = context.read<AuthCubit>();
    // ensure that these fields are not empty
    if (email.isNotEmpty && pw.isNotEmpty) {
      authcubit.login(email, pw);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please enter both email and password')),
      );
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    pwdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // lgog
                Icon(
                  Icons.lock_open_outlined,
                  size: 80,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 50),
                // welcome back msg
                Text(
                  'Welcome back you\'ve been missed',
                  style: TextStyle(
                    fontSize: 16,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 25),
                // email txt-field
                MyTextfield(
                  controller: emailController,
                  hintText: 'Email',
                  obscureText: false,
                ),

                // pwd txt-field
                MyTextfield(
                  controller: pwdController,
                  hintText: 'Password',
                  obscureText: true,
                ),
                const SizedBox(height: 25),
                // login button
                MyButton(buttonName: 'Login', onTap: login),
                const SizedBox(height: 40),
                // not a member? register now
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'not a member?',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    TextButton(
                      onPressed: widget.onTap,
                      child: Text(
                        'Register now',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.inversePrimary,
                        ),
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
}
