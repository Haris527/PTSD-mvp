import 'package:flutter/material.dart';

import '../../../shared/widgets/screen_padding.dart';
import '../widgets/reset_password_form.dart';

class ResetPasswordScreen extends StatelessWidget {
  final String email;

  const ResetPasswordScreen({
    super.key,
    required this.email,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Reset Password"),
      ),
      body: SafeArea(
        child: ScreenPadding(
          child: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 40),

                const Text(
                  "Enter reset code",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 12),

                Text(
                  "We sent a 6-digit code to $email. "
                  "Enter it below along with your new password.",
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 40),

                ResetPasswordForm(email: email),
              ],
            ),
          ),
        ),
      ),
    );
  }
}