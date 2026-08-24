import 'package:flutter/material.dart';

import '../../content/screens/content_recommendations_screen.dart';
import '../../../shared/widgets/screen_padding.dart';
import '../models/activity.dart';
import '../services/activity_service.dart';
import 'activity_detail_screen.dart';
import 'activity_history_screen.dart';
import '../models/patient_assigned_activity.dart';

class ActivitiesHomeScreen extends StatefulWidget {
  const ActivitiesHomeScreen({super.key});

  @override
  State<ActivitiesHomeScreen> createState() => _ActivitiesHomeScreenState();
}

class _ActivitiesHomeScreenState extends State<ActivitiesHomeScreen> {
  final ActivityService _activityService = ActivityService();
  List<PatientAssignedActivity>? _assignedActivities;
  List<Activity>? _todayActivities;

  String? _loadError;
  final Set<int> _skippingIds = {};

  @override
  void initState() {
    super.initState();
    _loadTodayActivities();
  }

    Future<void> _loadTodayActivities() async {
    try {
      final activities = await _activityService.getTodayActivities();
      final assigned = await _activityService.getAssignedActivities();

      if (!mounted) {
        return;
      }

      setState(() {
        _todayActivities = activities;
        _assignedActivities = assigned;
        _loadError = null;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        _loadError = "Could not load today's activities. Please try again.";
      });
    }
  }

  Future<void> _openActivity(Activity activity) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ActivityDetailScreen(activity: activity),
      ),
    );

    _loadTodayActivities();
  }

  Future<void> _skipActivity(Activity activity) async {
    setState(() {
      _skippingIds.add(activity.id);
    });

    try {
      final replacement = await _activityService.skipActivity(activity.id);

      if (!mounted) {
        return;
      }

      setState(() {
        final index =
            _todayActivities!.indexWhere((a) => a.id == activity.id);

        if (index != -1) {
          _todayActivities![index] = replacement;
        }

        _skippingIds.remove(activity.id);
      });
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        _skippingIds.remove(activity.id);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Could not skip this activity. Please try again."),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
            appBar: AppBar(
        title: const Text("Recovery Activities"),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: "Completed Activities",
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const ActivityHistoryScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: ScreenPadding(
          child: RefreshIndicator(
            onRefresh: _loadTodayActivities,
            child: ListView(
              children: [
                                const SizedBox(height: 16),

                if (_assignedActivities != null &&
                    _assignedActivities!.any((a) => !a.completed)) ...[
                  const Text(
                    "Assigned by your therapist",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                                    ..._assignedActivities!
                      .where((a) => !a.completed)
                      .map(
                        (item) => Card(
                          color: Colors.blue.shade50,
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            title: Text(item.title),
                            subtitle: Text(
                              item.note != null
                                  ? "From ${item.therapistFirstName} ${item.therapistLastName} - ${item.note}"
                                  : "From ${item.therapistFirstName} ${item.therapistLastName}",
                            ),
                            trailing:
                                const Icon(Icons.arrow_forward_ios, size: 16),
                            onTap: () => _openActivity(
                              Activity(
                                id: item.contentId,
                                title: item.title,
                                category: item.category,
                                instructions: item.instructions,
                                extraData: item.extraData,
                                completedToday: item.completed,
                              ),
                            ),
                          ),
                        ),
                      ),
                  const SizedBox(height: 20),
                ],

                const Text(
                  "Today's Activities",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 4),

                Text(
                  "A small, personalized set chosen for you today. "
                  "Not feeling one? Skip it for a new one.",
                  style: TextStyle(color: Colors.grey.shade700),
                ),

                const SizedBox(height: 16),

                if (_loadError != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Text(_loadError!),
                  )
                else if (_todayActivities == null)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(child: CircularProgressIndicator()),
                  )
                                else
                  ..._todayActivities!.map(
                    (activity) => _ActivityCard(
                      activity: activity,
                      isSkipping: _skippingIds.contains(activity.id),
                      onTap: () => _openActivity(activity),
                      onSkip: () => _skipActivity(activity),
                    ),
                  ),

                const SizedBox(height: 20),

                OutlinedButton.icon(
                  icon: const Icon(Icons.movie_outlined),
                  label: const Text("Explore Movies & Songs"),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) =>
                            const ContentRecommendationsScreen(),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  final Activity activity;
  final bool isSkipping;
  final VoidCallback onTap;
  final VoidCallback onSkip;

  const _ActivityCard({
    required this.activity,
    required this.isSkipping,
    required this.onTap,
    required this.onSkip,
  });

  IconData get _icon {
    switch (activity.category) {
      case 'breathing':
        return Icons.air;
      case 'journaling':
        return Icons.edit_note;
      case 'gratitude':
        return Icons.favorite_border;
      case 'riddle':
        return Icons.psychology_outlined;
      default:
        return Icons.self_improvement;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        leading: Icon(_icon),
        title: Text(activity.title),
        subtitle: Text(
          activity.instructions,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: activity.completedToday
            ? const Icon(Icons.check_circle, color: Colors.green)
            : isSkipping
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : IconButton(
                    icon: const Icon(Icons.skip_next_outlined),
                    tooltip: "Skip",
                    onPressed: onSkip,
                  ),
      ),
    );
  }
}