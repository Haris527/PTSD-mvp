import '../../../core/network/api_client.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../models/assessment_result.dart';
import '../models/question.dart';

class AssessmentService {
  final ApiClient _apiClient;
  final SecureStorageService _storageService;

  AssessmentService({
    ApiClient? apiClient,
    SecureStorageService? storageService,
  })  : _apiClient = apiClient ??
            const ApiClient(
              baseUrl: 'http://10.0.2.2:8000',
            ),
        _storageService =
            storageService ?? const SecureStorageService();

  Future<List<Question>> getQuestions() async {
    final response = await _apiClient.get(
      '/assessment/questions',
    );

    final questionsJson = response as List<dynamic>;

    return questionsJson
        .map(
          (json) => Question.fromJson(
            json as Map<String, dynamic>,
          ),
        )
        .toList();
  }

  Future<AssessmentResult> submitAssessment(
    Map<String, int> answers,
  ) async {
    final token = await _storageService.getAccessToken();

    final response = await _apiClient.post(
      '/assessment/submit',
      {
        'answers': answers,
      },
      token: token,
    );

    return AssessmentResult.fromJson(response);
  }

  Future<AssessmentResult?> getLatestAssessment() async {
    final token = await _storageService.getAccessToken();

    final response = await _apiClient.get(
      '/assessment/latest',
      token: token,
    );

    if (response == null) {
      return null;
    }

    return AssessmentResult.fromJson(
      response as Map<String, dynamic>,
    );
  }
}