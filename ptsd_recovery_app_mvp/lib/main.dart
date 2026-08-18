import 'package:flutter/material.dart';

import 'core/routes/app_router.dart';
import 'core/theme/app_theme.dart';

void main() {

  runApp(const PTSDRecoveryApp());

}

class PTSDRecoveryApp extends StatelessWidget {

  const PTSDRecoveryApp({super.key});

  @override
  Widget build(BuildContext context) {

    return MaterialApp.router(

      debugShowCheckedModeBanner: false,

      title: 'PTSD Recovery',

      theme: AppTheme.lightTheme,

      routerConfig: appRouter,

    );

  }

}