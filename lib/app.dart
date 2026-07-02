import 'package:flutter/material.dart';

import 'package:auth/core/router.dart';
import 'package:auth/core/theme.dart';

/// Root widget. Wires the Material 3 theme with declarative routing (go_router).
class AuthApp extends StatelessWidget {
  const AuthApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Auth Template',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      routerConfig: appRouter,
    );
  }
}
