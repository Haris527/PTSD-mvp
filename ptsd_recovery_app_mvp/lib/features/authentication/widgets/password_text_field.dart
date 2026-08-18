import 'package:flutter/material.dart';

class PasswordTextField extends StatefulWidget {
  final String? Function(String?)? validator;
  final TextEditingController controller;
  
  final String label;

  const PasswordTextField({
    this.validator,
    super.key,

    required this.controller,

    this.label = "Password",

  });

  @override
  State<PasswordTextField> createState() => _PasswordTextFieldState();
}

class _PasswordTextFieldState extends State<PasswordTextField> {

  bool obscure = true;

  @override
  Widget build(BuildContext context) {

    return TextFormField(

      controller: widget.controller,
      validator: widget.validator,
      obscureText: obscure,

      decoration: InputDecoration(

        labelText: widget.label,

        prefixIcon: const Icon(Icons.lock),

        suffixIcon: IconButton(

          onPressed: () {

            setState(() {

              obscure = !obscure;

            });

          },

          icon: Icon(

            obscure

                ? Icons.visibility_off

                : Icons.visibility,

          ),

        ),

      ),

    );

  }

}