import 'package:flutter/material.dart';

import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/screen_padding.dart';
import '../models/assessment_result.dart';
import '../models/cluster_score.dart';
import 'assessment_screen.dart';

class AssessmentResultScreen extends StatelessWidget {
  final AssessmentResult result;

  const AssessmentResultScreen({
    super.key,
    required this.result,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Your Results"),
      ),
      body: SafeArea(
        child: ScreenPadding(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),

                Center(
                  child: Column(
                    children: [
                      Text(
                        "${result.totalScore} / ${result.maxTotalScore}",
                        style: const TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 6),

                      const Text(
                        "Overall Symptom Score",
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                Card(
                  color: result.probablePtsd
                      ? Colors.orange.shade50
                      : Colors.green.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      result.probablePtsd
                          ? "Your responses suggest a pattern of symptoms "
                              "consistent with significant distress. The "
                              "activities, AI support, and progress "
                              "tracking in this app are built to help you "
                              "work through this at your own pace. If "
                              "things ever feel like more than you can "
                              "manage alone, reaching out to a mental "
                              "health professional is always a safe "
                              "option — this app works well alongside "
                              "support like that, not as a replacement "
                              "for it."
                          : "Your responses suggest a lower level of "
                              "symptom severity right now. Keep using the "
                              "app's activities and tools to continue "
                              "supporting your recovery.",
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                const Text(
                  "Symptom Cluster Breakdown",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                ...result.clusterScores.map(_buildClusterRow),

                const SizedBox(height: 30),

                PrimaryButton(
                  text: "Retake Assessment",
                  onPressed: () {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (context) => const AssessmentScreen(),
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

  Widget _buildClusterRow(ClusterScore cluster) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            cluster.name,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),

          const SizedBox(height: 4),

          Text(
            cluster.description,
            style: TextStyle(
              color: Colors.grey.shade700,
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 8),

          LinearProgressIndicator(
            value: cluster.score / cluster.maxScore,
          ),

          const SizedBox(height: 4),

          Text("${cluster.score} / ${cluster.maxScore}"),
        ],
      ),
    );
  }
}