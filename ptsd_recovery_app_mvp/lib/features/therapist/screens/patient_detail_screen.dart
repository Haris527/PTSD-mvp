import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../shared/widgets/screen_padding.dart';
import '../../progress/models/progress_dashboard.dart';
import '../models/assessment_history_item.dart';
import '../models/assigned_activity_item.dart';
import '../models/therapist_patient.dart';
import '../services/therapist_service.dart';
import 'assign_activity_screen.dart';

class PatientDetailScreen extends StatefulWidget {
  final TherapistPatient patient;

  const PatientDetailScreen({
    super.key,
    required this.patient,
  });

  @override
  State<PatientDetailScreen> createState() => _PatientDetailScreenState();
}

class _PatientDetailScreenState extends State<PatientDetailScreen> {
  final TherapistService _therapistService = TherapistService();

  String _period = 'weekly';

  List<AssessmentHistoryItem>? _assessments;
  List<AssignedActivityItem>? _assigned;
  ProgressDashboard? _progress;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    try {
      final assessments = await _therapistService.getAssessmentHistory(
        widget.patient.patientId,
      );
      final assigned = await _therapistService.getAssignedActivities(
        widget.patient.patientId,
      );
      final progress = await _therapistService.getPatientProgress(
        widget.patient.patientId,
        period: _period,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _assessments = assessments;
        _assigned = assigned;
        _progress = progress;
        _loadError = null;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        _loadError = "Could not load patient data. Please try again.";
      });
    }
  }

  Future<void> _changePeriod(String period) async {
    if (period == _period) {
      return;
    }

    setState(() {
      _period = period;
    });

    try {
      final progress = await _therapistService.getPatientProgress(
        widget.patient.patientId,
        period: period,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _progress = progress;
      });
    } catch (e) {
      // Keep showing the previous period's data on failure.
    }
  }

  Future<void> _openAssignScreen() async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) => AssignActivityScreen(
          patientId: widget.patient.patientId,
        ),
      ),
    );

    if (result == true) {
      _loadAll();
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

  String _formatDate(DateTime date) {
    return "${date.day}/${date.month}/${date.year}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "${widget.patient.firstName} ${widget.patient.lastName}",
        ),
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
      return Center(child: Text(_loadError!));
    }

    if (_assessments == null || _assigned == null || _progress == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final progress = _progress!;

    return RefreshIndicator(
      onRefresh: _loadAll,
      child: ListView(
        children: [
          const SizedBox(height: 12),

          const Text(
            "Severity Trend",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),

          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'weekly', label: Text('Weekly')),
              ButtonSegment(value: 'monthly', label: Text('Monthly')),
              ButtonSegment(value: 'overall', label: Text('Overall')),
            ],
            selected: {_period},
            onSelectionChanged: (selection) {
              _changePeriod(selection.first);
            },
          ),

          const SizedBox(height: 12),

          SizedBox(
            height: 180,
            child: progress.severityTrend.isEmpty
                ? const Center(
                    child: Text("No assessment data for this period."),
                  )
                : _buildChart(progress),
          ),

          const SizedBox(height: 24),

          const Text(
            "Assessment History",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),

          if (_assessments!.isEmpty)
            const Text("No assessments taken yet.")
          else
            ..._assessments!.map(
              (assessment) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  title: Text(
                    "${assessment.totalScore} / ${assessment.maxTotalScore}",
                  ),
                  subtitle: Text(_formatDate(assessment.completedAt)),
                  trailing: assessment.probablePtsd
                      ? const Icon(
                          Icons.warning_amber_rounded,
                          color: Colors.orange,
                        )
                      : null,
                ),
              ),
            ),

          const SizedBox(height: 24),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Assigned Activities",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              TextButton(
                onPressed: _openAssignScreen,
                child: const Text("+ Assign"),
              ),
            ],
          ),
          const SizedBox(height: 10),

          if (_assigned!.isEmpty)
            const Text("No activities assigned yet.")
          else
            ..._assigned!.map(
              (item) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  title: Text(item.title),
                  subtitle: Text(
                    item.note != null
                        ? "${_categoryLabel(item.category)} - ${item.note}"
                        : _categoryLabel(item.category),
                  ),
                  trailing: item.completed
                      ? const Icon(Icons.check_circle, color: Colors.green)
                      : const Icon(
                          Icons.hourglass_empty,
                          color: Colors.grey,
                        ),
                ),
              ),
            ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildChart(ProgressDashboard progress) {
    final trend = progress.severityTrend;

    final rawSpots = <FlSpot>[
      for (var i = 0; i < trend.length; i++)
        FlSpot(i.toDouble(), trend[i].totalScore.toDouble()),
    ];

    return LineChart(
      LineChartData(
        minY: 0,
        maxY: 80,
        titlesData: const FlTitlesData(
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles:
              AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: true, reservedSize: 32),
          ),
        ),
        gridData: const FlGridData(show: true),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: rawSpots,
            isCurved: false,
            color: Colors.blueGrey.shade400,
            barWidth: 2,
            dotData: const FlDotData(show: true),
          ),
        ],
      ),
    );
  }
}