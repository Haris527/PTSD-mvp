import 'package:flutter/material.dart';

import '../../../shared/widgets/screen_padding.dart';
import '../models/attendant_connection.dart';
import '../models/therapist_list_item.dart';
import '../services/connection_service.dart';

class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen>
    with SingleTickerProviderStateMixin {
  final ConnectionService _connectionService = ConnectionService();

  late final TabController _tabController;

  List<TherapistListItem>? _therapists;
  List<AttendantConnection>? _attendants;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadAll();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadAll() async {
    try {
      final therapists = await _connectionService.getTherapists();
      final attendants = await _connectionService.getAttendants();

      if (!mounted) {
        return;
      }

      setState(() {
        _therapists = therapists;
        _attendants = attendants;
        _loadError = null;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        _loadError = "Could not load support data. Please try again.";
      });
    }
  }

  Future<void> _requestConnection(TherapistListItem therapist) async {
    try {
      await _connectionService.requestTherapistConnection(therapist.id);

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Connection request sent.")),
      );

      _loadAll();
    } catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Could not send request. Please try again."),
        ),
      );
    }
  }

  void _showTherapistDialog(TherapistListItem therapist) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("${therapist.firstName} ${therapist.lastName}"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (therapist.specialty != null) ...[
                Text(
                  therapist.specialty!,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
              ],
              if (therapist.bio != null) Text(therapist.bio!),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text("Close"),
            ),
            if (therapist.connectionStatus == null)
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  _requestConnection(therapist);
                },
                child: const Text("Send Request"),
              ),
          ],
        );
      },
    );
  }

  Future<void> _showInviteDialog() async {
    final emailController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Invite an Attendant"),
          content: Form(
            key: formKey,
            child: TextFormField(
              controller: emailController,
              decoration: const InputDecoration(
                labelText: "Their Email Address",
              ),
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return "Email is required";
                }
                if (!value.contains("@")) {
                  return "Enter a valid email";
                }
                return null;
              },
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
              child: const Text("Send Invite"),
            ),
          ],
        );
      },
    );

    if (result != true) {
      return;
    }

    try {
      final response = await _connectionService.inviteAttendant(
        emailController.text.trim(),
      );

      if (!mounted) {
        return;
      }

      final emailSent = response['email_sent'] as bool? ?? false;
      final code = response['code'] as String? ?? '';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            emailSent
                ? "Invite sent to their email."
                : "Invite code created (code: $code) but the email could not be sent. Share the code another way.",
          ),
          duration: const Duration(seconds: 6),
        ),
      );
    } catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Could not create invite. Please try again."),
        ),
      );
    }
  }

  Future<void> _removeAttendant(AttendantConnection attendant) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Remove Attendant?"),
        content: Text(
          "Remove ${attendant.firstName} ${attendant.lastName} as your attendant?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text("Remove"),
          ),
        ],
      ),
    );

    if (confirmed != true) {
      return;
    }

    try {
      await _connectionService.removeAttendant(attendant.id);
      _loadAll();
    } catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Could not remove. Please try again.")),
      );
    }
  }

  String _statusLabel(String? status) {
    switch (status) {
      case 'pending':
        return "Request Pending";
      case 'accepted':
        return "Connected";
      case 'rejected':
        return "Request Declined";
      default:
        return "Not Connected";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Support"),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: "Therapists"),
            Tab(text: "Attendants"),
          ],
        ),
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

    if (_therapists == null || _attendants == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return TabBarView(
      controller: _tabController,
      children: [
        _buildTherapistsTab(),
        _buildAttendantsTab(),
      ],
    );
  }

  Widget _buildTherapistsTab() {
    return ScreenPadding(
      child: RefreshIndicator(
        onRefresh: _loadAll,
        child: ListView.builder(
          itemCount: _therapists!.length,
          itemBuilder: (context, index) {
            final therapist = _therapists![index];

            return Card(
              margin: const EdgeInsets.only(top: 12),
              child: ListTile(
                title: Text("${therapist.firstName} ${therapist.lastName}"),
                subtitle: Text(therapist.specialty ?? ""),
                trailing: Text(
                  _statusLabel(therapist.connectionStatus),
                  style: TextStyle(
                    fontSize: 12,
                    color: therapist.connectionStatus == 'accepted'
                        ? Colors.green
                        : Colors.grey.shade600,
                  ),
                ),
                onTap: () => _showTherapistDialog(therapist),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildAttendantsTab() {
    return ScreenPadding(
      child: RefreshIndicator(
        onRefresh: _loadAll,
        child: ListView(
          children: [
            const SizedBox(height: 12),
            OutlinedButton.icon(
              icon: const Icon(Icons.person_add_alt),
              label: const Text("Invite an Attendant"),
              onPressed: _showInviteDialog,
            ),
            const SizedBox(height: 16),
            if (_attendants!.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Text(
                  "No attendants connected yet. Invite someone you trust "
                  "to help support your recovery.",
                ),
              )
            else
              ..._attendants!.map(
                (attendant) => Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    title: Text(
                      "${attendant.firstName} ${attendant.lastName}",
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.person_remove_outlined),
                      onPressed: () => _removeAttendant(attendant),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}