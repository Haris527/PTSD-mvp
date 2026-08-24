import 'package:flutter/material.dart';

import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/screen_padding.dart';
import '../models/activity.dart';
import '../services/activity_service.dart';

class ActivityDetailScreen extends StatefulWidget {
  final Activity activity;

  const ActivityDetailScreen({
    super.key,
    required this.activity,
  });

  @override
  State<ActivityDetailScreen> createState() => _ActivityDetailScreenState();
}

class _ActivityDetailScreenState extends State<ActivityDetailScreen> {
  final ActivityService _activityService = ActivityService();

  bool _isCompleting = false;
  bool _isCompleted = false;

  final TextEditingController _reflectionController = TextEditingController();
  final TextEditingController _riddleAnswerController = TextEditingController();

  bool _riddleAnsweredCorrectly = false;
  bool _riddleGaveUp = false;
  String? _riddleFeedback;

  @override
  void initState() {
    super.initState();
    _isCompleted = widget.activity.completedToday;
  }

  @override
  void dispose() {
    _reflectionController.dispose();
    _riddleAnswerController.dispose();
    super.dispose();
  }

    bool get _canComplete {
    switch (widget.activity.category) {
      case 'journaling':
      case 'gratitude':
        return _isMeaningfulReflection(_reflectionController.text);
      case 'riddle':
        return _riddleAnsweredCorrectly || _riddleGaveUp;
      default:
        return true;
    }
  }

  bool _isMeaningfulReflection(String text) {
    final trimmed = text.trim();

    if (trimmed.length < 15) {
      return false;
    }

    final words = trimmed
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList();

    if (words.length < 3) {
      return false;
    }

    final uniqueChars = trimmed.replaceAll(RegExp(r'\s'), '').split('').toSet();

    if (uniqueChars.length < 4) {
      return false;
    }

    return true;
  }

  void _submitRiddleAnswer() {
    final answer = widget.activity.extraData?['answer'] as String?;

    if (answer == null) {
      return;
    }

    final guess = _riddleAnswerController.text.trim().toLowerCase();
    final correct = answer.trim().toLowerCase();

    setState(() {
      if (guess == correct) {
        _riddleAnsweredCorrectly = true;
        _riddleFeedback = "That's right!";
      } else {
        _riddleFeedback = "Not quite — try again, or view the answer below.";
      }
    });
  }

  Future<void> _markComplete() async {
    if (!_canComplete) {
      String message = "Please complete the activity first.";

      if (widget.activity.category == 'journaling' ||
          widget.activity.category == 'gratitude') {
        message = "Please write something before marking this complete.";
      } else if (widget.activity.category == 'riddle') {
        message =
            "Try answering the riddle, or view the answer, before marking complete.";
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
      return;
    }

    setState(() {
      _isCompleting = true;
    });

    try {
      await _activityService.completeActivity(widget.activity.id);

      if (!mounted) {
        return;
      }

      setState(() {
        _isCompleted = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Nice work — marked as complete.")),
      );
    } catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Could not mark this complete. Please try again."),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isCompleting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final activity = widget.activity;

    return Scaffold(
      appBar: AppBar(
        title: Text(activity.title),
      ),
      body: SafeArea(
        child: ScreenPadding(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),

                Text(
                  activity.instructions,
                  style: const TextStyle(fontSize: 16, height: 1.4),
                ),

                const SizedBox(height: 24),

                ..._buildCategorySpecificContent(activity),

                const SizedBox(height: 30),

                if (_isCompleted)
                  const Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.green),
                      SizedBox(width: 8),
                      Text("Completed today"),
                    ],
                  )
                else
                  PrimaryButton(
                    text: _isCompleting ? "Saving..." : "Mark as Complete",
                    onPressed: () {
                      if (!_isCompleting) {
                        _markComplete();
                      }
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

  List<Widget> _buildCategorySpecificContent(Activity activity) {
    switch (activity.category) {
      case 'breathing':
        return _buildBreathingContent(activity);

      case 'journaling':
      case 'gratitude':
        return _buildReflectionContent();

      case 'riddle':
        return _buildRiddleContent(activity);

      default:
        return [];
    }
  }

  List<Widget> _buildBreathingContent(Activity activity) {
    final pattern = activity.extraData?['pattern'] as Map<String, dynamic>?;
    final rounds = activity.extraData?['rounds'];

    if (pattern == null) {
      return [];
    }

    return [
      Card(
        color: Colors.blue.shade50,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Pattern",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text("Inhale: ${pattern['inhale']}s"),
              if ((pattern['hold'] ?? 0) > 0) Text("Hold: ${pattern['hold']}s"),
              Text("Exhale: ${pattern['exhale']}s"),
              if ((pattern['hold_after_exhale'] ?? 0) > 0)
                Text("Hold: ${pattern['hold_after_exhale']}s"),
              if (rounds != null) ...[
                const SizedBox(height: 8),
                Text("Suggested rounds: $rounds"),
              ],
            ],
          ),
        ),
      ),
    ];
  }

  List<Widget> _buildReflectionContent() {
    return [
      TextField(
        controller: _reflectionController,
        maxLines: 6,
        onChanged: (_) => setState(() {}),
        decoration: const InputDecoration(
          border: OutlineInputBorder(),
          hintText: "Write your reflection here...",
        ),
      ),
      const SizedBox(height: 8),
      Text(
        "This space is just for you while you reflect — it isn't saved.",
        style: TextStyle(
          fontSize: 12,
          color: Colors.grey.shade600,
        ),
      ),
    ];
  }

  List<Widget> _buildRiddleContent(Activity activity) {
    final answer = activity.extraData?['answer'] as String?;

    if (answer == null) {
      return [];
    }

    return [
      if (!_riddleAnsweredCorrectly) ...[
        TextField(
          controller: _riddleAnswerController,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            hintText: "Type your answer...",
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          onPressed: _submitRiddleAnswer,
          child: const Text("Submit Answer"),
        ),
      ],
      if (_riddleFeedback != null) ...[
        const SizedBox(height: 10),
        Text(
          _riddleFeedback!,
          style: TextStyle(
            color: _riddleAnsweredCorrectly
                ? Colors.green.shade700
                : Colors.orange.shade800,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
      if (!_riddleAnsweredCorrectly && !_riddleGaveUp) ...[
        const SizedBox(height: 10),
        TextButton(
          onPressed: () {
            setState(() {
              _riddleGaveUp = true;
            });
          },
          child: const Text("View Correct Answer"),
        ),
      ],
      if (_riddleGaveUp || _riddleAnsweredCorrectly) ...[
        const SizedBox(height: 10),
        Card(
          color: Colors.amber.shade50,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              "Answer: $answer",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    ];
  }
}