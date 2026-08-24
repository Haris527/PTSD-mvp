import 'package:flutter/material.dart';

import '../../../shared/widgets/screen_padding.dart';
import '../models/trigger.dart';
import '../services/trigger_service.dart';
import '../models/trigger_suggestions.dart';

class TriggerProfileScreen extends StatefulWidget {
  const TriggerProfileScreen({super.key});

  @override
  State<TriggerProfileScreen> createState() => _TriggerProfileScreenState();
}

class _TriggerProfileScreenState extends State<TriggerProfileScreen> {
  final TriggerService _triggerService = TriggerService();

  static const List<String> _commonTriggers = [
    "Loud noises",
    "Crowded places",
    "Fireworks",
    "Sirens",
    "Being touched unexpectedly",
    "Arguments or raised voices",
    "Enclosed or small spaces",
    "Being alone in the dark",
    "Certain smells",
    "News or media about violence",
    "Anniversary of the event",
    "Specific places",
    "Sudden movements",
    "Feeling out of control",
    "Physical pain or illness",
  ];

  List<Trigger>? _triggers;
  String? _loadError;
  final Set<String> _togglingLabels = {};
  TriggerSuggestions? _suggestions;

  @override
  void initState() {
    super.initState();
    _loadTriggers();
  }

    Future<void> _loadTriggers() async {
    try {
      final triggers = await _triggerService.getTriggers();
      TriggerSuggestions? suggestions;

      try {
        suggestions = await _triggerService.getSuggestions();
      } catch (e) {
        // Suggestions are a bonus, not essential - fail silently.
      }

      if (!mounted) {
        return;
      }

      setState(() {
        _triggers = triggers;
        _suggestions = suggestions;
        _loadError = null;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        _loadError = "Could not load your triggers. Please try again.";
      });
    }
  }

  Trigger? _findByLabel(String label) {
    if (_triggers == null) {
      return null;
    }

    for (final trigger in _triggers!) {
      if (trigger.label.trim().toLowerCase() == label.trim().toLowerCase()) {
        return trigger;
      }
    }

    return null;
  }

  Future<void> _toggleCommonTrigger(String label) async {
    setState(() {
      _togglingLabels.add(label);
    });

    try {
      final existing = _findByLabel(label);

      if (existing != null) {
        await _triggerService.deleteTrigger(existing.id);
      } else {
        await _triggerService.createTrigger(label, null);
      }

      await _loadTriggers();
    } catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Could not update. Please try again.")),
      );
    } finally {
      if (mounted) {
        setState(() {
          _togglingLabels.remove(label);
        });
      }
    }
  }

  Future<void> _showTriggerDialog({Trigger? existing}) async {
    final labelController =
        TextEditingController(text: existing?.label ?? '');
    final noteController = TextEditingController(text: existing?.note ?? '');
    final formKey = GlobalKey<FormState>();

    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(existing == null ? "Add Trigger" : "Edit Trigger"),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: labelController,
                  decoration: const InputDecoration(labelText: "Trigger"),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Please enter a trigger";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: noteController,
                  decoration: const InputDecoration(
                    labelText: "Note (optional)",
                  ),
                  maxLines: 2,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.of(context).pop(true);
                }
              },
              child: const Text("Save"),
            ),
          ],
        );
      },
    );

    if (result != true) {
      return;
    }

    final label = labelController.text.trim();
    final note = noteController.text.trim().isEmpty
        ? null
        : noteController.text.trim();

    try {
      if (existing == null) {
        await _triggerService.createTrigger(label, note);
      } else {
        await _triggerService.updateTrigger(existing.id, label, note);
      }

      _loadTriggers();
    } catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Could not save. Please try again.")),
      );
    }
  }

  Future<void> _deleteTrigger(Trigger trigger) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Trigger?"),
        content: Text("Remove \"${trigger.label}\" from your trigger list?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text("Delete"),
          ),
        ],
      ),
    );

    if (confirmed != true) {
      return;
    }

    try {
      await _triggerService.deleteTrigger(trigger.id);
      _loadTriggers();
    } catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Could not delete. Please try again.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Trigger Profile"),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showTriggerDialog(),
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: ScreenPadding(
          child: _buildBody(),
        ),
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

    if (_triggers == null) {
      return const Center(child: CircularProgressIndicator());
    }

        return RefreshIndicator(
      onRefresh: _loadTriggers,
      child: ListView(
        children: [
          const SizedBox(height: 12),

          if (_suggestions != null &&
              _suggestions!.suggestions.isNotEmpty) ...[
            const Text(
              "Suggested for You",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              "Based on your assessment results, these are commonly "
              "related - add any that apply to you.",
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _suggestions!.suggestions
                  .where((s) => !s.alreadyAdded)
                  .map((suggestion) {
                final isToggling = _togglingLabels.contains(
                  suggestion.label,
                );

                return FilterChip(
                  label: Text(suggestion.label),
                  selected: false,
                  onSelected: isToggling
                      ? null
                      : (_) => _toggleCommonTrigger(suggestion.label),
                  avatar: isToggling
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.add_circle_outline, size: 18),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
          ],

          const Text(
            "Common Triggers",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            "Tap any that apply to you.",
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 10),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _commonTriggers.map((label) {
              final selected = _findByLabel(label) != null;
              final isToggling = _togglingLabels.contains(label);

              return FilterChip(
                label: Text(label),
                selected: selected,
                onSelected: isToggling
                    ? null
                    : (_) => _toggleCommonTrigger(label),
                avatar: isToggling
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : null,
              );
            }).toList(),
          ),

          const SizedBox(height: 24),

          const Text(
            "Your Triggers",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),

          if (_triggers!.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Text(
                "No triggers added yet. Select from above, or tap + to "
                "add your own.",
              ),
            )
          else
            ..._triggers!.map(
              (trigger) => Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  title: Text(trigger.label),
                  subtitle:
                      trigger.note != null ? Text(trigger.note!) : null,
                  onTap: () => _showTriggerDialog(existing: trigger),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _deleteTrigger(trigger),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}