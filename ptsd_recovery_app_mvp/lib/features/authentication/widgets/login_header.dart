import 'package:flutter/material.dart';

import '../../../core/theme/app_text_styles.dart';

class LoginHeader extends StatelessWidget {
  const LoginHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [

        const Icon(
          Icons.health_and_safety,
          size: 90,
          color: Colors.blue,
        ),

        const SizedBox(height: 20),

        Text(
          "PTSD Recovery",
          style: AppTextStyles.heading1,
        ),

        const SizedBox(height: 8),

        Text(
          "Welcome Back",
          style: AppTextStyles.heading2,
        ),

        const SizedBox(height: 10),

        Text(
          "Continue your recovery journey",
          style: AppTextStyles.bodySmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}