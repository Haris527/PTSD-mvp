import 'package:flutter/material.dart';

import '../../../shared/widgets/screen_padding.dart';
import '../widgets/login_footer.dart';
import '../widgets/login_form.dart';
import '../widgets/login_header.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      body: SafeArea(

        child: ScreenPadding(

          child: SingleChildScrollView(

            child: Column(

              children: const [

                SizedBox(height: 40),

                LoginHeader(),

                SizedBox(height: 50),

                LoginForm(),

                SizedBox(height: 30),

                LoginFooter(),

              ],

            ),

          ),

        ),

      ),

    );
  }
}