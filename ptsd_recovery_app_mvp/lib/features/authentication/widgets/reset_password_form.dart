import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routes/app_routes.dart';
import '../../../shared/widgets/custom_text_field.dart';
import '../../../shared/widgets/primary_button.dart';
import '../controllers/auth_controller.dart';
import '../models/reset_password_request.dart';
import '../services/auth_service.dart';
import 'password_text_field.dart';

class ResetPasswordForm extends StatefulWidget {
  final String email;

  const ResetPasswordForm({
    super.key,
    required this.email,
  });

  @override
  State<ResetPasswordForm> createState() => _ResetPasswordFormState();
}

class _ResetPasswordFormState extends State<ResetPasswordForm> {
  final _formKey = GlobalKey<FormState>();

  final codeController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final AuthController _authController = AuthController(
    AuthService(),
  );

  bool _isLoading = false;

  @override
  void dispose() {
    codeController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isLoading) {
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final message = await _authController.resetPassword(
        ResetPasswordRequest(
          email: widget.email,
          code: codeController.text.trim(),
          newPassword: passwordController.text,
        ),
      );

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );

      await Future.delayed(const Duration(milliseconds: 800));

      if (!mounted) {
        return;
      }

      context.go(AppRoutes.login);
    } catch (e) {
      if (!mounted) {
        return;
      }

      String errorMessage = "Something went wrong. Please try again.";

      final error = e.toString();

      if (error.contains("Invalid or expired reset code")) {
        errorMessage = "Invalid or expired code. Please try again.";
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage)),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  String? _validateCode(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Code is required";
    }

    if (value.trim().length != 6) {
      return "Enter the 6-digit code";
    }

    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return "Password is required";
    }

    if (value.length < 6) {
      return "Password must be at least 6 characters";
    }

    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return "Please confirm your password";
    }

    if (value != passwordController.text) {
      return "Passwords do not match";
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          CustomTextField(
            label: "6-Digit Code",
            controller: codeController,
            icon: Icons.pin,
            keyboardType: TextInputType.number,
            validator: _validateCode,
          ),

          const SizedBox(height: 20),

          PasswordTextField(
            controller: passwordController,
            label: "New Password",
            validator: _validatePassword,
          ),

          const SizedBox(height: 20),

          PasswordTextField(
            controller: confirmPasswordController,
            label: "Confirm New Password",
            validator: _validateConfirmPassword,
          ),

          const SizedBox(height: 30),

          PrimaryButton(
            text: _isLoading ? "Resetting..." : "Reset Password",
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}