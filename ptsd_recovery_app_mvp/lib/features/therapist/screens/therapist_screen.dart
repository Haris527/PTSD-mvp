import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/session_service.dart';
import '../../../core/routes/app_routes.dart';
import '../../../shared/widgets/screen_padding.dart';
import '../models/therapist_patient.dart';
import '../models/therapist_request.dart';
import '../services/therapist_service.dart';
import 'patient_detail_screen.dart';

class TherapistScreen extends StatefulWidget {
  const TherapistScreen({super.key});

  @override
  State<TherapistScreen> createState() => _TherapistScreenState();
}

class _TherapistScreenState extends State<TherapistScreen>
    with SingleTickerProviderStateMixin {
  final TherapistService _therapistService = TherapistService();
  final SessionService _sessionService = const SessionService();

  late final TabController _tabController;

  List<TherapistRequest>? _requests;
  List<TherapistPatient>? _patients;
  String? _loadError;
  final Set<int> _respondingIds = {};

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
      final requests = await _therapistService.getRequests();
      final patients = await _therapistService.getPatients();

      if (!mounted) {
        return;
      }

      setState(() {
        _requests = requests;
        _patients = patients;
        _loadError = null;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        _loadError = "Could not load your dashboard. Please try again.";
      });
    }
  }

  Future<void> _respond(TherapistRequest request, bool accept) async {
    setState(() {
      _respondingIds.add(request.id);
    });

    try {
      await _therapistService.respondToRequest(request.id, accept);
      await _loadAll();
    } catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Could not respond. Please try again.")),
      );
    } finally {
      if (mounted) {
        setState(() {
          _respondingIds.remove(request.id);
        });
      }
    }
  }

  Future<void> _logout(BuildContext context) async {
    await _sessionService.logout();

    if (!context.mounted) {
      return;
    }

    context.go(AppRoutes.login);
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'pending':
        return "Pending";
      case 'accepted':
        return "Accepted";
      case 'rejected':
        return "Declined";
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Therapist Dashboard"),
                bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: "My Patients"),
            Tab(text: "Requests"),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: "Logout",
            onPressed: () => _logout(context),
          ),
        ],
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

    if (_requests == null || _patients == null) {
      return const Center(child: CircularProgressIndicator());
    }

        return TabBarView(
      controller: _tabController,
      children: [
        _buildPatientsTab(),
        _buildRequestsTab(),
      ],
    );
  }

  Widget _buildRequestsTab() {
    return ScreenPadding(
      child: RefreshIndicator(
        onRefresh: _loadAll,
        child: ListView(
          children: [
            const SizedBox(height: 12),
            if (_requests!.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Text("No connection requests yet."),
              )
            else
              ..._requests!.map((request) {
                final isResponding = _respondingIds.contains(request.id);

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "${request.patientFirstName} ${request.patientLastName}",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        if (request.status == 'pending')
                          isResponding
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Row(
                                  children: [
                                    TextButton(
                                      onPressed: () =>
                                          _respond(request, true),
                                      child: const Text("Accept"),
                                    ),
                                    const SizedBox(width: 8),
                                    TextButton(
                                      onPressed: () =>
                                          _respond(request, false),
                                      child: const Text("Decline"),
                                    ),
                                  ],
                                )
                        else
                          Text(
                            _statusLabel(request.status),
                            style: TextStyle(
                              color: request.status == 'accepted'
                                  ? Colors.green
                                  : Colors.grey,
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _buildPatientsTab() {
    return ScreenPadding(
      child: RefreshIndicator(
        onRefresh: _loadAll,
        child: ListView(
          children: [
            const SizedBox(height: 12),
            if (_patients!.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Text("No connected patients yet."),
              )
            else
              ..._patients!.map(
                (patient) => Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    title: Text("${patient.firstName} ${patient.lastName}"),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) =>
                              PatientDetailScreen(patient: patient),
                        ),
                      );
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}