import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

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

/// App-wide repository (composition root). In a bigger app register this in a
/// DI container such as `get_it` or a top-level `MultiProvider`.
final AuthRepository _authRepository = AuthRepository(api: AuthApiService());

/// Declarative navigation with go_router. Two coherent journeys share the OTP
/// step, disambiguated by the `?flow=` query parameter:
///
///   sign-up: / -> /login -> /signup -> /otp?flow=signup -> /complete-profile -> /success
///   reset:   /login -> /forgot-password -> /otp?flow=reset -> /reset-password -> /success
final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: <RouteBase>[
    GoRoute(
      path: '/',
      builder: (context, state) => const OnboardingScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => ChangeNotifierProvider(
        create: (_) => LoginViewModel(authRepository: _authRepository),
        child: const LoginScreen(),
      ),
    ),
    GoRoute(
      path: '/signup',
      builder: (context, state) => ChangeNotifierProvider(
        create: (_) => SignupViewModel(
          repository: _authRepository,
          seedPassword: 'Sunset#2024',
        ),
        child: const SignupScreen(),
      ),
    ),
    GoRoute(
      path: '/forgot-password',
      builder: (context, state) => ChangeNotifierProvider(
        create: (_) => ForgotPasswordViewModel(repository: _authRepository),
        child: const ForgotPasswordScreen(),
      ),
    ),
    GoRoute(
      path: '/otp',
      builder: (context, state) => ChangeNotifierProvider(
        create: (_) => OtpViewModel(),
        child: OtpScreen(flow: state.uri.queryParameters['flow'] ?? 'reset'),
      ),
    ),
    GoRoute(
      path: '/reset-password',
      builder: (context, state) => ChangeNotifierProvider(
        create: (_) => ResetPasswordViewModel(
          repository: _authRepository,
          seedPassword: 'Aurora#88',
        ),
        child: const ResetPasswordScreen(),
      ),
    ),
    GoRoute(
      path: '/complete-profile',
      builder: (context, state) => ChangeNotifierProvider(
        create: (_) => CompleteProfileViewModel(repository: _authRepository),
        child: const CompleteProfileScreen(),
      ),
    ),
    GoRoute(
      path: '/success',
      builder: (context, state) =>
          SuccessScreen(type: state.uri.queryParameters['type'] ?? 'account'),
    ),
  ],
);
