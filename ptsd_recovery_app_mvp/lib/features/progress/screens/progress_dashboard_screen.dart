import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../shared/widgets/screen_padding.dart';
import '../models/cluster_average.dart';
import '../models/progress_dashboard.dart';
import '../services/progress_service.dart';

class ProgressDashboardScreen extends StatefulWidget {
  const ProgressDashboardScreen({super.key});

  @override
  State<ProgressDashboardScreen> createState() =>
      _ProgressDashboardScreenState();
}

class _ProgressDashboardScreenState extends State<ProgressDashboardScreen> {
  final ProgressService _progressService = ProgressService();

  static const int minPointsForAverage = 4;

  String _period = 'weekly';
  int _offset = 0;
  int _selectedIndex = 0;

  ProgressDashboard? _dashboard;
  String? _loadError;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      final dashboard = await _progressService.getDashboard(
        period: _period,
        offset: _offset,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _dashboard = dashboard;
        _selectedIndex = dashboard.severityTrend.isEmpty
            ? 0
            : dashboard.severityTrend.length - 1;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        _loadError = "Could not load your progress data. Please try again.";
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _changePeriod(String period) {
    if (period == _period) {
      return;
    }

    setState(() {
      _period = period;
      _offset = 0;
    });

    _loadDashboard();
  }

  void _goToPreviousPeriod() {
    if (_period == 'overall') {
      return;
    }

    setState(() {
      _offset += 1;
    });

    _loadDashboard();
  }

  void _goToNextPeriod() {
    if (_offset == 0) {
      return;
    }

    setState(() {
      _offset -= 1;
    });

    _loadDashboard();
  }

  String _formatDate(DateTime date) {
    return "${date.day}/${date.month}/${date.year}";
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
        return "Riddles";
      default:
        return category;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Progress"),
      ),
      body: SafeArea(
        child: ScreenPadding(
          child: RefreshIndicator(
            onRefresh: _loadDashboard,
            child: ListView(
              children: [
                const SizedBox(height: 16),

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

                const SizedBox(height: 16),

                if (_period != 'overall')
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left),
                        onPressed: _isLoading ? null : _goToPreviousPeriod,
                      ),
                      if (_dashboard != null)
                        Text(
                          "${_formatDate(_dashboard!.startDate)} - ${_formatDate(_dashboard!.endDate)}",
                        ),
                      IconButton(
                        icon: const Icon(Icons.chevron_right),
                        onPressed:
                            (_offset == 0 || _isLoading) ? null : _goToNextPeriod,
                      ),
                    ],
                  ),

                const SizedBox(height: 16),

                if (_loadError != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Text(_loadError!),
                  )
                else if (_dashboard == null)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else
                  ..._buildDashboardContent(_dashboard!),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildDashboardContent(ProgressDashboard dashboard) {
    if (dashboard.severityTrend.isEmpty) {
      return [
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 30),
          child: Center(
            child: Text(
              "No assessment data for this period yet. Take the PTSD "
              "Assessment to start tracking your trend.",
              textAlign: TextAlign.center,
            ),
          ),
        ),
        const SizedBox(height: 20),
        _buildActivitySummary(dashboard),
      ];
    }

    final showAverage =
        dashboard.severityTrend.length >= minPointsForAverage;

    final safeIndex = _selectedIndex.clamp(
      0,
      dashboard.severityTrend.length - 1,
    );
    final selectedPoint = dashboard.severityTrend[safeIndex];

    return [
      const Text(
        "Severity Trend",
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 4),
      Text(
        "Tap a point to see that assessment's cluster breakdown.",
        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
      ),
      const SizedBox(height: 10),

      if (showAverage) _buildLegend(),
      if (showAverage) const SizedBox(height: 10),

      SizedBox(
        height: 220,
        child: _buildSeverityChart(dashboard, showAverage),
      ),

      const SizedBox(height: 20),

      Text(
        "Cluster Breakdown — ${_formatDate(selectedPoint.date)}",
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 12),
      ...selectedPoint.clusterScores.map(_buildClusterRow),

      const SizedBox(height: 24),
      _buildActivitySummary(dashboard),
    ];
  }

  Widget _buildLegend() {
    return Row(
      children: [
        Container(width: 14, height: 3, color: Colors.blueGrey.shade300),
        const SizedBox(width: 6),
        const Text("Raw score", style: TextStyle(fontSize: 12)),
        const SizedBox(width: 16),
        Container(
          width: 14,
          height: 3,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(width: 6),
        const Text("Smoothed trend", style: TextStyle(fontSize: 12)),
      ],
    );
  }

  Widget _buildSeverityChart(ProgressDashboard dashboard, bool showAverage) {
    final rawSpots = <FlSpot>[
      for (var i = 0; i < dashboard.severityTrend.length; i++)
        FlSpot(
          i.toDouble(),
          dashboard.severityTrend[i].totalScore.toDouble(),
        ),
    ];

    final avgSpots = <FlSpot>[
      for (var i = 0; i < dashboard.rollingAverage.length; i++)
        FlSpot(i.toDouble(), dashboard.rollingAverage[i].averageScore),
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
        lineTouchData: LineTouchData(
          touchCallback: (event, response) {
            if (!event.isInterestedForInteractions) {
              return;
            }

            final spots = response?.lineBarSpots;

            if (spots == null || spots.isEmpty) {
              return;
            }

            final index = spots.first.spotIndex;

            if (index >= 0 && index < dashboard.severityTrend.length) {
              setState(() {
                _selectedIndex = index;
              });
            }
          },
        ),
        lineBarsData: [
          LineChartBarData(
            spots: rawSpots,
            isCurved: false,
            color: Colors.blueGrey.shade300,
            barWidth: 2,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, bar, index) {
                final isSelected = index == _selectedIndex;

                return FlDotCirclePainter(
                  radius: isSelected ? 6 : 3,
                  color: isSelected
                      ? Theme.of(context).colorScheme.primary
                      : Colors.blueGrey.shade300,
                  strokeWidth: 0,
                );
              },
            ),
          ),
          if (showAverage)
            LineChartBarData(
              spots: avgSpots,
              isCurved: true,
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
              barWidth: 3,
              dotData: const FlDotData(show: false),
            ),
        ],
      ),
    );
  }

  Widget _buildClusterRow(ClusterAverage cluster) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            cluster.name,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(value: cluster.score / cluster.maxScore),
          const SizedBox(height: 2),
          Text("${cluster.score} / ${cluster.maxScore}"),
        ],
      ),
    );
  }

  Widget _buildActivitySummary(ProgressDashboard dashboard) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "${dashboard.activityCompletionCount} activities completed",
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            if (dashboard.activityCompletionByCategory.isEmpty)
              const Text("No activities completed in this period yet.")
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: dashboard.activityCompletionByCategory.entries
                    .map(
                      (entry) => Chip(
                        label: Text(
                          "${_categoryLabel(entry.key)}: ${entry.value}",
                        ),
                      ),
                    )
                    .toList(),
              ),
          ],
        ),
      ),
    );
  }
}