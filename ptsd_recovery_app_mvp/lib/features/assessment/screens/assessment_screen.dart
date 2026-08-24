import 'package:flutter/material.dart';

import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/screen_padding.dart';
import '../models/question.dart';
import '../services/assessment_service.dart';
import 'assessment_result_screen.dart';

class AssessmentScreen extends StatefulWidget {
  const AssessmentScreen({super.key});

  @override
  State<AssessmentScreen> createState() => _AssessmentScreenState();
}

class _AssessmentScreenState extends State<AssessmentScreen> {
  final AssessmentService _assessmentService = AssessmentService();

  final Map<int, int> _answers = {};

  List<Question>? _questions;
  String? _loadError;
  bool _isSubmitting = false;

  static const List<String> _optionLabels = [
    "Not at all",
    "A little bit",
    "Moderately",
    "Quite a bit",
    "Extremely",
  ];

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    try {
      final questions = await _assessmentService.getQuestions();

      if (!mounted) {
        return;
      }

      setState(() {
        _questions = questions;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        _loadError = "Could not load the assessment. Please try again.";
      });
    }
  }

  Future<void> _submit() async {
    if (_questions == null || _answers.length != _questions!.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please answer all questions before submitting."),
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final answersPayload = _answers.map(
        (itemNumber, score) => MapEntry(itemNumber.toString(), score),
      );

      final result = await _assessmentService.submitAssessment(
        answersPayload,
      );

      if (!mounted) {
        return;
      }

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => AssessmentResultScreen(result: result),
        ),
      );
    } catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Something went wrong. Please try again."),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("PTSD Assessment"),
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

    if (_questions == null) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    final questions = _questions!;
    final answeredCount = _answers.length;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Below is a list of problems that people sometimes have "
                "in response to a very stressful experience. Please read "
                "each item and select how much you have been bothered by "
                "that problem in the past month.",
              ),

              const SizedBox(height: 12),

              LinearProgressIndicator(
                value: answeredCount / questions.length,
              ),

              const SizedBox(height: 6),

              Text("$answeredCount of ${questions.length} answered"),
            ],
          ),
        ),

        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: questions.length,
            itemBuilder: (context, index) {
              return _buildQuestionCard(questions[index]);
            },
          ),
        ),

        ScreenPadding(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: PrimaryButton(
              text: _isSubmitting ? "Submitting..." : "Submit Assessment",
              onPressed: () {
                if (!_isSubmitting) {
                  _submit();
                }
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuestionCard(Question question) {
    final selectedValue = _answers[question.itemNumber];

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "${question.itemNumber}. ${question.text}",
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),

            const SizedBox(height: 12),

            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(5, (value) {
                final isSelected = selectedValue == value;

                return ChoiceChip(
                  label: Text(_optionLabels[value]),
                  selected: isSelected,
                  onSelected: (_) {
                    setState(() {
                      _answers[question.itemNumber] = value;
                    });
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}