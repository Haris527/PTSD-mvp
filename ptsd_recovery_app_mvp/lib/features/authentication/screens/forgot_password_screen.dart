import 'package:flutter/material.dart';

import '../../../shared/widgets/screen_padding.dart';
import '../widgets/forgot_password_form.dart';

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Forgot Password"),
      ),
      body: SafeArea(
        child: ScreenPadding(
          child: SingleChildScrollView(
            child: Column(
              children: const [
                SizedBox(height: 40),

                Text(
                  "Forgot your password?",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: 12),

                Text(
                  "Enter your email address and we'll help you reset your password.",
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: 40),

                ForgotPasswordForm(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}