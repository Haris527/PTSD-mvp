import 'package:flutter/material.dart';

import '../../../shared/widgets/screen_padding.dart';
import '../widgets/register_form.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Create Account"),
      ),
      body: SafeArea(
        child: ScreenPadding(
          child: SingleChildScrollView(
            child: Column(
              children: const [
                SizedBox(height: 30),

                Text(
                  "Create your account",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: 10),

                Text(
                  "Start your recovery journey with us",
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: 40),

                RegisterForm(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}