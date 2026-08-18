import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/routes/app_routes.dart';

class LoginFooter extends StatelessWidget {
  const LoginFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,

      children: [

        const Text(
          "Don't have an account?",
        ),

        TextButton(
          onPressed: () {
                context.push(AppRoutes.register); 
         },

          child: const Text(
            "Create Account",
          ),
        ),
      ],
    );
  }
}