import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routes/app_routes.dart';
import '../../../shared/widgets/custom_text_field.dart';
import '../../../shared/widgets/primary_button.dart';
import '../controllers/auth_controller.dart';
import '../models/login_request.dart';
import '../models/user_role.dart';
import '../services/auth_service.dart';
import 'password_text_field.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool rememberMe = false;

  final AuthController _authController = AuthController(
    AuthService(),
  );

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final request = LoginRequest(
      email: emailController.text.trim(),
      password: passwordController.text,
    );

    try {
      final response = await _authController.login(request);

      if (!mounted) {
        return;
      }

      switch (response.role) {
        case UserRole.patient:
          context.go(AppRoutes.patient);
          break;

        case UserRole.admin:
          context.go(AppRoutes.admin);
          break;

        case UserRole.therapist:
          context.go(AppRoutes.therapist);
          break;

        case UserRole.attendant:
          context.go(AppRoutes.attendant);
          break;
      }
    } catch (e) {
      if (!mounted) {
        return;
      }

      String message =
          "Something went wrong. Please check your connection and try again.";

      final error = e.toString();

      if (error.contains("Invalid email or password")) {
        message = "Invalid email or password";
      } else if (error.contains("inactive")) {
        message = "Your account is inactive. Please contact support.";
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          CustomTextField(
            label: "Email",
            controller: emailController,
            icon: Icons.email,
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return "Email is required";
              }

              if (!value.contains("@")) {
                return "Enter a valid email";
              }

              return null;
            },
          ),

          const SizedBox(height: 20),

          PasswordTextField(
            controller: passwordController,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return "Password is required";
              }

              if (value.length < 6) {
                return "Minimum 6 characters";
              }

              return null;
            },
          ),

          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () {
                context.push(AppRoutes.forgotPassword);
              },
              child: const Text("Forgot Password?"),
            ),
          ),

          CheckboxListTile(
            value: rememberMe,
            onChanged: (value) {
              setState(() {
                rememberMe = value ?? false;
              });
            },
            controlAffinity: ListTileControlAffinity.leading,
            title: const Text("Remember Me"),
          ),

          const SizedBox(height: 25),

          PrimaryButton(
            text: "Login",
            onPressed: _login,
          ),

          const SizedBox(height: 12),

          TextButton(
            onPressed: () {
              context.push(AppRoutes.joinAttendant);
            },
            child: const Text("Have an invite code? Join as Attendant"),
          ),
        ],
      ),
    );
  }
}