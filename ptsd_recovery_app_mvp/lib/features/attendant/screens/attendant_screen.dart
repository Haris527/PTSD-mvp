import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/session_service.dart';
import '../../../core/routes/app_routes.dart';
import '../../../shared/widgets/screen_padding.dart';
import '../models/connected_patient.dart';
import '../services/attendant_service.dart';

class AttendantScreen extends StatefulWidget {
  const AttendantScreen({super.key});

  @override
  State<AttendantScreen> createState() => _AttendantScreenState();
}

class _AttendantScreenState extends State<AttendantScreen> {
  final AttendantService _attendantService = AttendantService();
  final SessionService _sessionService = const SessionService();

  List<ConnectedPatient>? _patients;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadPatients();
  }

  Future<void> _loadPatients() async {
    try {
      final patients = await _attendantService.getConnectedPatients();

      if (!mounted) {
        return;
      }

      setState(() {
        _patients = patients;
        _loadError = null;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        _loadError = "Could not load your patients. Please try again.";
      });
    }
  }

  Future<void> _showRedeemDialog() async {
    final codeController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Redeem Invite Code"),
          content: Form(
            key: formKey,
            child: TextFormField(
              controller: codeController,
              decoration: const InputDecoration(labelText: "Invite Code"),
              textCapitalization: TextCapitalization.characters,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return "Please enter a code";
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
              child: const Text("Redeem"),
            ),
          ],
        );
      },
    );

    if (result != true) {
      return;
    }

    try {
      await _attendantService.redeemInvite(codeController.text.trim());

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Connected successfully.")),
      );

      _loadPatients();
    } catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_extractError(e))),
      );
    }
  }

  String _extractError(Object e) {
    final message = e.toString();

    if (message.contains("already been used")) {
      return "This code has already been used.";
    }
    if (message.contains("expired")) {
      return "This code has expired.";
    }
    if (message.contains("Invalid invite code")) {
      return "Invalid invite code.";
    }
    if (message.contains("already connected")) {
      return "You are already connected to this patient.";
    }

    return "Could not redeem code. Please try again.";
  }

  Future<void> _logout(BuildContext context) async {
    await _sessionService.logout();

    if (!context.mounted) {
      return;
    }

    context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Attendant Dashboard"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: "Logout",
            onPressed: () => _logout(context),
          ),
        ],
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

    if (_patients == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: _loadPatients,
      child: ListView(
        children: [
          const SizedBox(height: 16),
          OutlinedButton.icon(
            icon: const Icon(Icons.qr_code),
            label: const Text("Redeem Another Invite Code"),
            onPressed: _showRedeemDialog,
          ),
          const SizedBox(height: 20),
          const Text(
            "People You Support",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          if (_patients!.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Text("You're not connected to anyone yet."),
            )
          else
            ..._patients!.map(
              (patient) => Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  title: Text("${patient.firstName} ${patient.lastName}"),
                ),
              ),
            ),
        ],
      ),
    );
  }
}