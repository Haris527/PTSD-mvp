import 'package:flutter/material.dart';

import '../../features/admin/screens/admin_screen.dart';
import '../../features/attendant/screens/attendant_screen.dart';
import '../../features/authentication/screens/login_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/therapist/screens/therapist_screen.dart';
import 'session_service.dart';

class SessionGate extends StatefulWidget {
  const SessionGate({super.key});

  @override
  State<SessionGate> createState() => _SessionGateState();
}

class _SessionGateState extends State<SessionGate> {
  final SessionService _sessionService = const SessionService();

  bool _loading = true;
  String? _role;

  @override
  void initState() {
    super.initState();
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    final loggedIn = await _sessionService.isLoggedIn();

    if (!mounted) {
      return;
    }

    if (!loggedIn) {
      setState(() {
        _loading = false;
        _role = null;
      });
      return;
    }

    final role = await _sessionService.getRole();

    if (!mounted) {
      return;
    }

    setState(() {
      _loading = false;
      _role = role;
    });
  }

  Widget _getScreenForRole() {
    switch (_role) {
      case 'patient':
        return const HomeScreen();

      case 'admin':
        return const AdminScreen();

      case 'therapist':
        return const TherapistScreen();

      case 'attendant':
        return const AttendantScreen();

      default:
        return const LoginScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return _getScreenForRole();
  }
}