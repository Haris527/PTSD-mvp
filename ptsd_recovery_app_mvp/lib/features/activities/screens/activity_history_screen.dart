import 'package:flutter/material.dart';

import '../../../shared/widgets/screen_padding.dart';
import '../models/completed_activity.dart';
import '../services/activity_service.dart';

class ActivityHistoryScreen extends StatefulWidget {
  const ActivityHistoryScreen({super.key});

  @override
  State<ActivityHistoryScreen> createState() => _ActivityHistoryScreenState();
}

class _ActivityHistoryScreenState extends State<ActivityHistoryScreen> {
  final ActivityService _activityService = ActivityService();

  List<CompletedActivity>? _history;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    try {
      final history = await _activityService.getHistory();

      if (!mounted) {
        return;
      }

      setState(() {
        _history = history;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        _loadError = "Could not load your history. Please try again.";
      });
    }
  }

  String _categoryLabel(String category) {
    switch (category) {
      case 'breathing':
        return "Breathing Exercise";
      case 'journaling':
        return "Journaling";
      case 'gratitude':
        return "Gratitude";
      case 'riddle':
        return "Cognitive Riddle";
      default:
        return category;
    }
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();
    final now = DateTime.now();
    final isToday = local.year == now.year &&
        local.month == now.month &&
        local.day == now.day;

    if (isToday) {
      return "Today, ${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}";
    }

    return "${local.day}/${local.month}/${local.year}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Completed Activities"),
      ),
      body: SafeArea(
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_loadError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text(_loadError!),
        ),
      );
    }

    if (_history == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_history!.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Text("You haven't completed any activities yet."),
        ),
      );
    }

    return ScreenPadding(
      child: ListView.builder(
        itemCount: _history!.length,
        itemBuilder: (context, index) {
          final entry = _history![index];

          return Card(
            margin: const EdgeInsets.only(top: 12),
            child: ListTile(
              title: Text(entry.title),
              subtitle: Text(_categoryLabel(entry.category)),
              trailing: Text(
                _formatDate(entry.completedAt),
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}