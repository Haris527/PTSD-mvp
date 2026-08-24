import 'package:flutter/material.dart';

import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/screen_padding.dart';
import '../models/assignable_activity.dart';
import '../services/therapist_service.dart';

class AssignActivityScreen extends StatefulWidget {
  final int patientId;

  const AssignActivityScreen({
    super.key,
    required this.patientId,
  });

  @override
  State<AssignActivityScreen> createState() => _AssignActivityScreenState();
}

class _AssignActivityScreenState extends State<AssignActivityScreen> {
  final TherapistService _therapistService = TherapistService();

  bool _isCustomMode = false;

  List<AssignableActivity>? _activities;
  String? _loadError;
  AssignableActivity? _selected;

  final noteController = TextEditingController();
  final customTitleController = TextEditingController();
  final customInstructionsController = TextEditingController();

  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadActivities();
  }

  @override
  void dispose() {
    noteController.dispose();
    customTitleController.dispose();
    customInstructionsController.dispose();
    super.dispose();
  }

  Future<void> _loadActivities() async {
    try {
      final activities = await _therapistService.getAssignableActivities();

      if (!mounted) {
        return;
      }

      setState(() {
        _activities = activities;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        _loadError = "Could not load activities. Please try again.";
      });
    }
  }

  Future<void> _submitFromLibrary() async {
    if (_selected == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select an activity.")),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      await _therapistService.assignActivity(
        widget.patientId,
        _selected!.id,
        noteController.text.trim().isEmpty
            ? null
            : noteController.text.trim(),
      );

      if (!mounted) {
        return;
      }

      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Could not assign. Please try again.")),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  Future<void> _submitCustom() async {
    final title = customTitleController.text.trim();
    final instructions = customInstructionsController.text.trim();

    if (title.isEmpty || instructions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please fill in both title and instructions."),
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      await _therapistService.assignCustomActivity(
        widget.patientId,
        title,
        instructions,
        noteController.text.trim().isEmpty
            ? null
            : noteController.text.trim(),
      );

      if (!mounted) {
        return;
      }

      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Could not assign. Please try again.")),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  String _categoryLabel(String category) {
    switch (category) {
      case 'breathing':
        return "Breathing";
      case 'journaling':
        return "Journaling";
      case 'gratitude':
        return "Gratitude";
      case 'riddle':
        return "Riddle";
      default:
        return category;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Assign Activity"),
      ),
      body: SafeArea(
        child: ScreenPadding(
          child: Column(
            children: [
              const SizedBox(height: 12),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, label: Text("From Library")),
                  ButtonSegment(value: true, label: Text("Write Custom")),
                ],
                selected: {_isCustomMode},
                onSelectionChanged: (selection) {
                  setState(() {
                    _isCustomMode = selection.first;
                  });
                },
              ),
              const SizedBox(height: 12),
              Expanded(
                child:
                    _isCustomMode ? _buildCustomForm() : _buildLibraryList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLibraryList() {
    if (_loadError != null) {
      return Center(child: Text(_loadError!));
    }

    if (_activities == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            itemCount: _activities!.length,
            itemBuilder: (context, index) {
              final activity = _activities![index];
              final isSelected = _selected?.id == activity.id;

              return Card(
                margin: const EdgeInsets.only(top: 10),
                color: isSelected ? Colors.blue.shade50 : null,
                child: ListTile(
                  title: Text(activity.title),
                  subtitle: Text(_categoryLabel(activity.category)),
                  trailing: isSelected
                      ? const Icon(Icons.check_circle, color: Colors.blue)
                      : null,
                  onTap: () {
                    setState(() {
                      _selected = activity;
                    });
                  },
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: TextField(
            controller: noteController,
            decoration: const InputDecoration(
              labelText: "Note for patient (optional)",
              border: OutlineInputBorder(),
            ),
            maxLines: 2,
          ),
        ),
        PrimaryButton(
          text: _isSubmitting ? "Assigning..." : "Assign",
          onPressed: () {
            if (!_isSubmitting) {
              _submitFromLibrary();
            }
          },
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildCustomForm() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Write your own activity for this patient - not limited to "
            "the standard library.",
          ),
          const SizedBox(height: 16),
          TextField(
            controller: customTitleController,
            decoration: const InputDecoration(
              labelText: "Title",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: customInstructionsController,
            decoration: const InputDecoration(
              labelText: "Instructions",
              border: OutlineInputBorder(),
            ),
            maxLines: 5,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: noteController,
            decoration: const InputDecoration(
              labelText: "Note for patient (optional)",
              border: OutlineInputBorder(),
            ),
            maxLines: 2,
          ),
          const SizedBox(height: 20),
          PrimaryButton(
            text: _isSubmitting ? "Assigning..." : "Assign",
            onPressed: () {
              if (!_isSubmitting) {
                _submitCustom();
              }
            },
          ),
        ],
      ),
    );
  }
}