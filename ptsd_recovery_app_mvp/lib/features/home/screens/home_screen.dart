import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/session_service.dart';
import '../../../core/routes/app_routes.dart';
import '../../assessment/screens/assessment_intro_screen.dart';
import '../../assessment/screens/assessment_result_screen.dart';
import '../../assessment/services/assessment_service.dart';
import '../../activities/screens/activities_home_screen.dart';
import '../../connections/screens/support_screen.dart';
import '../../progress/screens/progress_dashboard_screen.dart';
import '../../triggers/screens/trigger_profile_screen.dart';
import '../models/dashboard_guidance.dart';
import '../services/guidance_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final SessionService _sessionService = const SessionService();
  final GuidanceService _guidanceService = GuidanceService();

  String? _firstName;
  DashboardGuidance? _guidance;

  @override
  void initState() {
    super.initState();
    _loadFirstName();
    _loadGuidance();
  }

  Future<void> _loadFirstName() async {
    final firstName = await _sessionService.getFirstName();

    if (!mounted) {
      return;
    }

    setState(() {
      _firstName = firstName;
    });
  }
  Future<void> _dismissGuidance(NextAction action) async {
    try {
      await _guidanceService.dismiss(action.type);
      _loadGuidance();
    } catch (e) {
      // Silent failure - worst case the card just stays until next load.
    }
  }

  Future<void> _loadGuidance() async {
    try {
      final guidance = await _guidanceService.getNextStep();

      if (!mounted) {
        return;
      }

      setState(() {
        _guidance = guidance;
      });
    } catch (e) {
      // Guidance is a helpful extra, not essential - fail silently
      // and just don't show the "What's Next" card.
    }
  }

  Future<void> _logout(BuildContext context) async {
    await _sessionService.logout();

    if (!context.mounted) {
      return;
    }

    context.go(AppRoutes.login);
  }

  Future<void> _openAssessment(BuildContext context) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    try {
      final assessmentService = AssessmentService();
      final latestResult = await assessmentService.getLatestAssessment();

      if (!context.mounted) {
        return;
      }

      Navigator.of(context).pop();

      if (latestResult != null) {
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => AssessmentResultScreen(
              result: latestResult,
            ),
          ),
        );
      } else {
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => const AssessmentIntroScreen(),
          ),
        );
      }

      _loadGuidance();
    } catch (e) {
      if (!context.mounted) {
        return;
      }

      Navigator.of(context).pop();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Could not check your assessment status. Please try again.",
          ),
        ),
      );
    }
  }

  Future<void> _openTriggers(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const TriggerProfileScreen(),
      ),
    );

    _loadGuidance();
  }

  Future<void> _openActivities(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const ActivitiesHomeScreen(),
      ),
    );

    _loadGuidance();
  }

  Future<void> _openSupport(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const SupportScreen(),
      ),
    );

    _loadGuidance();
  }

  void _handleGuidanceTap(BuildContext context, String type) {
    switch (type) {
      case 'take_assessment':
        _openAssessment(context);
        break;

      case 'set_triggers':
        _openTriggers(context);
        break;

      case 'complete_activities':
        _openActivities(context);
        break;

      case 'add_attendant':
        _openSupport(context);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final greeting = _guidance?.isFirstTime == true
        ? (_firstName != null && _firstName!.isNotEmpty
            ? "Welcome, $_firstName!"
            : "Welcome!")
        : (_firstName != null && _firstName!.isNotEmpty
            ? "Welcome back, $_firstName!"
            : "Welcome back!");

    return Scaffold(
      appBar: AppBar(
        title: const Text("PTSD Recovery"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: "Logout",
            onPressed: () => _logout(context),
          ),
        ],
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // Welcome section
              Text(
                greeting,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                "Continue your recovery journey today.",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade700,
                ),
              ),

              const SizedBox(height: 24),

              if (_guidance?.nextAction != null) ...[
                _buildWhatsNextCard(context, _guidance!.nextAction!),
                const SizedBox(height: 24),
              ],

              // Assessment card
              _DashboardCard(
                icon: Icons.assignment_outlined,
                title: "PTSD Assessment",
                description:
                    "Assess your symptoms and understand your current progress.",
                onTap: () => _openAssessment(context),
              ),

              const SizedBox(height: 16),

              // Recovery activities
              _DashboardCard(
                icon: Icons.favorite_outline,
                title: "Today's Recovery Activities",
                description:
                    "View and complete your personalised recovery activities.",
                onTap: () => _openActivities(context),
              ),

              const SizedBox(height: 16),

              // Trigger Profile card
              _DashboardCard(
                icon: Icons.shield_outlined,
                title: "Trigger Profile",
                description: "Manage things that tend to affect you.",
                onTap: () => _openTriggers(context),
              ),

              const SizedBox(height: 16),

              // Progress
              _DashboardCard(
                icon: Icons.show_chart,
                title: "My Progress",
                description:
                    "View your recovery progress and symptom trends.",
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const ProgressDashboardScreen(),
                    ),
                  );
                },
              ),

              const SizedBox(height: 16),

              // AI companion
              _DashboardCard(
                icon: Icons.chat_bubble_outline,
                title: "AI Recovery Companion",
                description:
                    "Talk with your supportive AI companion whenever you need help.",
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        "AI Companion will be available soon.",
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 16),

              // Support
              _DashboardCard(
                icon: Icons.people_outline,
                title: "Support",
                description:
                    "Manage your therapist and trusted support persons.",
                onTap: () => _openSupport(context),
              ),

              const SizedBox(height: 30),

              // Crisis support
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.warning_amber_rounded,
                        size: 32,
                      ),

                      const SizedBox(width: 15),

                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Need immediate support?",
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 5),

                            Text(
                              "Access crisis support if you are experiencing severe distress.",
                              style: TextStyle(
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

    Widget _buildWhatsNextCard(BuildContext context, NextAction action) {
    return Card(
      color: Colors.blue.shade50,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () => _handleGuidanceTap(context, action.type),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.arrow_circle_right_outlined,
                        size: 30,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "What's Next",
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              action.title,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close, size: 20),
              tooltip: "Not now",
              onPressed: () => _dismissGuidance(action),
            ),
          ],
        ),
      ),
    );
  }
}


// Reusable dashboard card
class _DashboardCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  const _DashboardCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [

              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  size: 28,
                ),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      description,
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(
                Icons.arrow_forward_ios,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}