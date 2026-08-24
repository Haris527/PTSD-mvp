import '../../../core/network/api_client.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../../progress/models/progress_dashboard.dart';
import '../models/assessment_history_item.dart';
import '../models/assignable_activity.dart';
import '../models/assigned_activity_item.dart';
import '../models/therapist_patient.dart';
import '../models/therapist_request.dart';

class TherapistService {
  final ApiClient _apiClient;
  final SecureStorageService _storageService;

  TherapistService({
    ApiClient? apiClient,
    SecureStorageService? storageService,
  })  : _apiClient = apiClient ??
            const ApiClient(
              baseUrl: 'http://10.0.2.2:8000',
            ),
        _storageService =
            storageService ?? const SecureStorageService();

  Future<List<TherapistRequest>> getRequests() async {
    final token = await _storageService.getAccessToken();

    final response = await _apiClient.get(
      '/connections/therapists/requests',
      token: token,
    );

    final json = response as List<dynamic>;

    return json
        .map(
          (item) => TherapistRequest.fromJson(item as Map<String, dynamic>),
        )
        .toList();
  }
    Future<void> assignCustomActivity(
    int patientId,
    String title,
    String instructions,
    String? note,
  ) async {
    final token = await _storageService.getAccessToken();

    await _apiClient.post(
      '/therapist/patients/$patientId/assign-custom',
      {
        'title': title,
        'instructions': instructions,
        'note': note,
      },
      token: token,
    );
  }
  
  Future<void> respondToRequest(int connectionId, bool accept) async {
    final token = await _storageService.getAccessToken();

    await _apiClient.post(
      '/connections/therapists/requests/$connectionId/respond',
      {
        'accept': accept,
      },
      token: token,
    );
  }

  Future<List<TherapistPatient>> getPatients() async {
    final token = await _storageService.getAccessToken();

    final response = await _apiClient.get(
      '/therapist/patients',
      token: token,
    );

    final json = response as List<dynamic>;

    return json
        .map(
          (item) => TherapistPatient.fromJson(item as Map<String, dynamic>),
        )
        .toList();
  }

  Future<List<AssessmentHistoryItem>> getAssessmentHistory(
    int patientId,
  ) async {
    final token = await _storageService.getAccessToken();

    final response = await _apiClient.get(
      '/therapist/patients/$patientId/assessments',
      token: token,
    );

    final json = response as List<dynamic>;

    return json
        .map(
          (item) =>
              AssessmentHistoryItem.fromJson(item as Map<String, dynamic>),
        )
        .toList();
  }

  Future<ProgressDashboard> getPatientProgress(
    int patientId, {
    required String period,
    int offset = 0,
  }) async {
    final token = await _storageService.getAccessToken();

    final response = await _apiClient.get(
      '/therapist/patients/$patientId/progress?period=$period&offset=$offset',
      token: token,
    );

    return ProgressDashboard.fromJson(response as Map<String, dynamic>);
  }

  Future<List<AssignableActivity>> getAssignableActivities() async {
    final token = await _storageService.getAccessToken();

    final response = await _apiClient.get(
      '/therapist/activities',
      token: token,
    );

    final json = response as List<dynamic>;

    return json
        .map(
          (item) =>
              AssignableActivity.fromJson(item as Map<String, dynamic>),
        )
        .toList();
  }

  Future<void> assignActivity(
    int patientId,
    int contentId,
    String? note,
  ) async {
    final token = await _storageService.getAccessToken();

    await _apiClient.post(
      '/therapist/patients/$patientId/assign',
      {
        'content_id': contentId,
        'note': note,
      },
      token: token,
    );
  }

  Future<List<AssignedActivityItem>> getAssignedActivities(
    int patientId,
  ) async {
    final token = await _storageService.getAccessToken();

    final response = await _apiClient.get(
      '/therapist/patients/$patientId/assigned',
      token: token,
    );

    final json = response as List<dynamic>;

    return json
        .map(
          (item) =>
              AssignedActivityItem.fromJson(item as Map<String, dynamic>),
        )
        .toList();
  }
}