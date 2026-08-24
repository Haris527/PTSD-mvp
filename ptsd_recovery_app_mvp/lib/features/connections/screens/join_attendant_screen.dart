import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routes/app_routes.dart';
import '../../../shared/widgets/custom_text_field.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/screen_padding.dart';
import '../../authentication/widgets/password_text_field.dart';
import '../services/connection_service.dart';

class JoinAttendantScreen extends StatefulWidget {
  const JoinAttendantScreen({super.key});

  @override
  State<JoinAttendantScreen> createState() => _JoinAttendantScreenState();
}

class _JoinAttendantScreenState extends State<JoinAttendantScreen> {
  final _formKey = GlobalKey<FormState>();

  final codeController = TextEditingController();
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final ConnectionService _connectionService = ConnectionService();

  bool _isSubmitting = false;

  @override
  void dispose() {
    codeController.dispose();
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      await _connectionService.joinAsAttendant(
        code: codeController.text.trim(),
        firstName: firstNameController.text.trim(),
        lastName: lastNameController.text.trim(),
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Account created and connected. Please log in."),
        ),
      );

      context.go(AppRoutes.login);
    } catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_extractError(e))),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  String _extractError(Object e) {
    final message = e.toString();

    if (message.contains("already been used")) {
      return "This code has already been used.";
    }
    if (message.contains("expired")) {
      return "This code has expired.";
    }
    if (message.contains("Invalid invite code")) {
      return "Invalid invite code.";
    }
    if (message.contains("already registered")) {
      return "An account with this email already exists. Log in and "
          "redeem the code from your dashboard instead.";
    }

    return "Could not join. Please try again.";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Join as Attendant"),
      ),
      body: SafeArea(
        child: ScreenPadding(
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),

                  const Text(
                    "Enter your invite code",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    "Enter the code you received by email, along with "
                    "your details, to create your account.",
                  ),

                  const SizedBox(height: 24),

                  CustomTextField(
                    label: "Invite Code",
                    controller: codeController,
                    icon: Icons.qr_code,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "Invite code is required";
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  CustomTextField(
                    label: "First Name",
                    controller: firstNameController,
                    icon: Icons.person_outline,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "First name is required";
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  CustomTextField(
                    label: "Last Name",
                    controller: lastNameController,
                    icon: Icons.person_outline,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "Last name is required";
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  CustomTextField(
                    label: "Email",
                    controller: emailController,
                    icon: Icons.email,
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "Email is required";
                      }
                      if (!value.contains("@")) {
                        return "Enter a valid email";
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  PasswordTextField(
                    controller: passwordController,
                    label: "Password",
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

                  const SizedBox(height: 30),

                  PrimaryButton(
                    text: _isSubmitting ? "Joining..." : "Join",
                    onPressed: () {
                      if (!_isSubmitting) {
                        _submit();
                      }
                    },
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}