import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:auth/core/theme.dart';
import 'package:auth/data/repositories/auth_repository.dart';
import 'package:auth/data/services/auth_api_service.dart';
import 'package:auth/ui/features/complete_profile/view_models/complete_profile_view_model.dart';
import 'package:auth/ui/features/complete_profile/views/complete_profile_screen.dart';
import 'package:auth/ui/features/forgot_password/view_models/forgot_password_view_model.dart';
import 'package:auth/ui/features/forgot_password/views/forgot_password_screen.dart';
import 'package:auth/ui/features/login/view_models/login_view_model.dart';
import 'package:auth/ui/features/login/views/login_screen.dart';
import 'package:auth/ui/features/onboarding/views/onboarding_screen.dart';
import 'package:auth/ui/features/otp/view_models/otp_view_model.dart';
import 'package:auth/ui/features/otp/views/otp_screen.dart';
import 'package:auth/ui/features/reset_password/view_models/reset_password_view_model.dart';
import 'package:auth/ui/features/reset_password/views/reset_password_screen.dart';
import 'package:auth/ui/features/signup/view_models/signup_view_model.dart';
import 'package:auth/ui/features/signup/views/signup_screen.dart';
import 'package:auth/ui/features/success/views/success_screen.dart';

import 'golden_utils.dart';

typedef PageBuilder = Widget Function();

/// Renders every screen at phone resolution and writes real PNGs.
///
/// Light variants:  screenshots/auth.png, auth-2.png ... auth-8.png
/// Dark  variants:  screenshots/auth-9.png ... auth-16.png
///
///   flutter test test/print_test.dart
void main() {
  final repo = AuthRepository(api: AuthApiService());

  // Gallery order (light first, then the same list in dark).
  final pages = <(String, PageBuilder)>[
    ('Onboarding', () => const OnboardingScreen()),
    (
      'Login',
      () => ChangeNotifierProvider(
            create: (_) => LoginViewModel(authRepository: repo),
            child: const LoginScreen(),
          ),
    ),
    (
      'Cadastro',
      () => ChangeNotifierProvider(
            create: (_) => SignupViewModel(
              repository: repo,
              seedPassword: 'Sunset#2024',
              seedAccepted: true,
            ),
            child: const SignupScreen(),
          ),
    ),
    (
      'Esqueci a senha',
      () => ChangeNotifierProvider(
            create: (_) => ForgotPasswordViewModel(repository: repo),
            child: const ForgotPasswordScreen(),
          ),
    ),
    (
      'Verificacao (OTP)',
      () => ChangeNotifierProvider(
            create: (_) => OtpViewModel(),
            child: const OtpScreen(flow: 'reset'),
          ),
    ),
    (
      'Nova senha',
      () => ChangeNotifierProvider(
            create: (_) => ResetPasswordViewModel(
              repository: repo,
              seedPassword: 'Aurora#88',
            ),
            child: const ResetPasswordScreen(),
          ),
    ),
    ('Sucesso', () => const SuccessScreen(type: 'account')),
    (
      'Completar perfil',
      () => ChangeNotifierProvider(
            create: (_) => CompleteProfileViewModel(repository: repo),
            child: const CompleteProfileScreen(),
          ),
    ),
  ];

  testWidgets('auth screenshots (claro + escuro)', (tester) async {
    await loadGoldenFonts();
    tester.binding.focusManager.highlightStrategy =
        FocusHighlightStrategy.alwaysTouch;
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);

    var idx = 0; // 0 -> auth.png, 1 -> auth-2.png, ...
    for (final theme in <ThemeData>[AppTheme.light(), AppTheme.dark()]) {
      for (final page in pages) {
        final key = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: key,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: theme,
              home: page.$2(),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 600));

        await tester.runAsync(() async {
          final boundary =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await boundary.toImage(pixelRatio: 3.0);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          final suffix = idx == 0 ? '' : '-${idx + 1}';
          final file = File('screenshots/auth$suffix.png');
          await file.create(recursive: true);
          await file.writeAsBytes(bytes!.buffer.asUint8List());
        });
        idx++;
      }
    }
  });
}
