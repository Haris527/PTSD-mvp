import '../../../core/network/api_client.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../models/activity.dart';
import '../models/completed_activity.dart';
import '../models/patient_assigned_activity.dart';

class ActivityService {
  final ApiClient _apiClient;
  final SecureStorageService _storageService;

  ActivityService({
    ApiClient? apiClient,
    SecureStorageService? storageService,
  })  : _apiClient = apiClient ??
            const ApiClient(
              baseUrl: 'http://10.0.2.2:8000',
            ),
        _storageService =
            storageService ?? const SecureStorageService();

  Future<List<Activity>> getTodayActivities() async {
    final token = await _storageService.getAccessToken();

    final response = await _apiClient.get(
      '/activities/today',
      token: token,
    );

    final activitiesJson = response as List<dynamic>;

    return activitiesJson
        .map((json) => Activity.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<void> completeActivity(int contentId) async {
    final token = await _storageService.getAccessToken();

    await _apiClient.post(
      '/activities/complete',
      {
        'content_id': contentId,
      },
      token: token,
    );
  }

  Future<Activity> skipActivity(int contentId) async {
    final token = await _storageService.getAccessToken();

    final response = await _apiClient.post(
      '/activities/skip',
      {
        'content_id': contentId,
      },
      token: token,
    );

    return Activity.fromJson(response);
  }

  Future<List<CompletedActivity>> getHistory() async {
    final token = await _storageService.getAccessToken();

    final response = await _apiClient.get(
      '/activities/history',
      token: token,
    );

    final historyJson = response as List<dynamic>;

    return historyJson
        .map(
          (json) => CompletedActivity.fromJson(json as Map<String, dynamic>),
        )
        .toList();
  }

  Future<List<PatientAssignedActivity>> getAssignedActivities() async {
    final token = await _storageService.getAccessToken();

    final response = await _apiClient.get(
      '/activities/assigned',
      token: token,
    );

    final json = response as List<dynamic>;

    return json
        .map(
          (item) =>
              PatientAssignedActivity.fromJson(item as Map<String, dynamic>),
        )
        .toList();
  }
}