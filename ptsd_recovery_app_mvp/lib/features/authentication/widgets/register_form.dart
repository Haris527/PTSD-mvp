import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routes/app_routes.dart';
import '../../../shared/widgets/custom_text_field.dart';
import '../../../shared/widgets/primary_button.dart';
import 'password_text_field.dart';
import '../controllers/auth_controller.dart';
import '../models/register_request.dart';
import '../services/auth_service.dart';

class RegisterForm extends StatefulWidget {
  const RegisterForm({super.key});

  @override
  State<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<RegisterForm> {
  final _formKey = GlobalKey<FormState>();

  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final AuthController _authController = AuthController(
    AuthService(),
  );

  bool _isLoading = false;

  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();

    super.dispose();
  }

  Future<void> _register() async {
    // Prevent multiple registration requests
    if (_isLoading) {
      return;
    }

    // Validate all fields
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final request = RegisterRequest(
      firstName: firstNameController.text.trim(),
      lastName: lastNameController.text.trim(),
      email: emailController.text.trim(),
      password: passwordController.text,
    );

    try {
      final response = await _authController.register(request);

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response.message),
        ),
      );

      // Give the user a moment to see the success message
      await Future.delayed(
        const Duration(milliseconds: 800),
      );

      if (!mounted) {
        return;
      }

      // Return to login screen
      context.go(AppRoutes.login);
    } catch (e) {
      if (!mounted) {
        return;
      }

      String message = "Registration failed";

      final error = e.toString();

      if (error.contains("Email already registered")) {
        message = "An account with this email already exists";
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  String? _validateName(
    String? value,
    String fieldName,
  ) {
    if (value == null || value.trim().isEmpty) {
      return "$fieldName is required";
    }

    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Email is required";
    }

    final emailRegex = RegExp(
      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
    );

    if (!emailRegex.hasMatch(value.trim())) {
      return "Enter a valid email";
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
            label: "First Name",
            controller: firstNameController,
            icon: Icons.person,
            validator: (value) {
              return _validateName(value, "First Name");
            },
          ),

          const SizedBox(height: 20),

          CustomTextField(
            label: "Last Name",
            controller: lastNameController,
            icon: Icons.person_outline,
            validator: (value) {
              return _validateName(value, "Last Name");
            },
          ),

          const SizedBox(height: 20),

          CustomTextField(
            label: "Email",
            controller: emailController,
            icon: Icons.email,
            keyboardType: TextInputType.emailAddress,
            validator: _validateEmail,
          ),

          const SizedBox(height: 20),

          PasswordTextField(
            controller: passwordController,
            validator: _validatePassword,
          ),

          const SizedBox(height: 20),

          PasswordTextField(
            controller: confirmPasswordController,
            label: "Confirm Password",
            validator: _validateConfirmPassword,
          ),

          const SizedBox(height: 30),

          PrimaryButton(
            text: _isLoading
                ? "Creating Account..."
                : "Create Account",
            onPressed: _register,
          ),
        ],
      ),
    );
  }
}