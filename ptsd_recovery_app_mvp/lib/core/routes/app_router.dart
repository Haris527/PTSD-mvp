import 'package:go_router/go_router.dart';

import '../../features/admin/screens/admin_screen.dart';
import '../../features/attendant/screens/attendant_screen.dart';
import '../../features/authentication/screens/login_screen.dart';
import '../../features/authentication/screens/register_screen.dart';
import '../../features/authentication/screens/forgot_password_screen.dart';
import '../../features/authentication/screens/reset_password_screen.dart';
import '../../features/connections/screens/join_attendant_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/therapist/screens/therapist_screen.dart';

import '../auth/session_service.dart';
import 'app_routes.dart';

final SessionService _sessionService = const SessionService();

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.login,

  redirect: (context, state) async {
    final isLoggedIn = await _sessionService.isLoggedIn();
    final role = await _sessionService.getRole();

    final currentLocation = state.matchedLocation;

    final isLoginPage = currentLocation == AppRoutes.login;
    final isRegisterPage = currentLocation == AppRoutes.register;
    final isForgotPasswordPage =
        currentLocation == AppRoutes.forgotPassword;
    final isResetPasswordPage =
        currentLocation == AppRoutes.resetPassword;
    final isJoinAttendantPage =
        currentLocation == AppRoutes.joinAttendant;

    final isPublicPage =
        isLoginPage ||
        isRegisterPage ||
        isForgotPasswordPage ||
        isResetPasswordPage ||
        isJoinAttendantPage;

    // User is not logged in.
    if (!isLoggedIn) {
      // Allow public pages.
      if (isPublicPage) {
        return null;
      }

      // Prevent access to protected pages.
      return AppRoutes.login;
    }

    // User is already logged in.
    // Don't allow them to return to login/register/forgot password.
    if (isPublicPage) {
  switch (role) {
    case 'patient':
      return AppRoutes.patient;

    case 'admin':
      return AppRoutes.admin;

    case 'therapist':
      return AppRoutes.therapist;

    case 'attendant':
      return AppRoutes.attendant;

    default:
      await _sessionService.logout();
      return AppRoutes.login;
  }
}

// Protect patient route.
if (currentLocation == AppRoutes.patient) {
  if (role != 'patient') {
    switch (role) {
      case 'admin':
        return AppRoutes.admin;

      case 'therapist':
        return AppRoutes.therapist;

      case 'attendant':
        return AppRoutes.attendant;

      default:
        await _sessionService.logout();
        return AppRoutes.login;
    }
  }

  return null;
}

// Protect admin route.
if (currentLocation == AppRoutes.admin) {
  if (role != 'admin') {
    switch (role) {
      case 'patient':
        return AppRoutes.patient;

      case 'therapist':
        return AppRoutes.therapist;

      case 'attendant':
        return AppRoutes.attendant;

      default:
        await _sessionService.logout();
        return AppRoutes.login;
    }
  }

  return null;
}

// Protect therapist route.
if (currentLocation == AppRoutes.therapist) {
  if (role != 'therapist') {
    switch (role) {
      case 'patient':
        return AppRoutes.patient;

      case 'admin':
        return AppRoutes.admin;

      case 'attendant':
        return AppRoutes.attendant;

      default:
        await _sessionService.logout();
        return AppRoutes.login;
    }
  }

  return null;
}

// Protect attendant route.
if (currentLocation == AppRoutes.attendant) {
  if (role != 'attendant') {
    switch (role) {
      case 'patient':
        return AppRoutes.patient;

      case 'admin':
        return AppRoutes.admin;

      case 'therapist':
        return AppRoutes.therapist;

      default:
        await _sessionService.logout();
        return AppRoutes.login;
    }
  }

  return null;
}

return null;
  },

  routes: [
    GoRoute(
      path: AppRoutes.login,
      builder: (context, state) => const LoginScreen(),
    ),

    GoRoute(
      path: AppRoutes.register,
      builder: (context, state) => const RegisterScreen(),
    ),

    GoRoute(
      path: AppRoutes.forgotPassword,
      builder: (context, state) => const ForgotPasswordScreen(),
    ),

    GoRoute(
      path: AppRoutes.resetPassword,
      builder: (context, state) {
        final email = state.extra is String
            ? state.extra as String
            : '';

        return ResetPasswordScreen(email: email);
      },
    ),

    GoRoute(
      path: AppRoutes.joinAttendant,
      builder: (context, state) => const JoinAttendantScreen(),
    ),

    GoRoute(
      path: AppRoutes.patient,
      builder: (context, state) => const HomeScreen(),
    ),

    GoRoute(
      path: AppRoutes.admin,
      builder: (context, state) => const AdminScreen(),
    ),

    GoRoute(
      path: AppRoutes.therapist,
      builder: (context, state) => const TherapistScreen(),
    ),

    GoRoute(
      path: AppRoutes.attendant,
      builder: (context, state) => const AttendantScreen(),
    ),
  ],
);