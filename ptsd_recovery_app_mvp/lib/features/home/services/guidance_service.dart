import '../../../core/network/api_client.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../models/dashboard_guidance.dart';

class GuidanceService {
  final ApiClient _apiClient;
  final SecureStorageService _storageService;

  GuidanceService({
    ApiClient? apiClient,
    SecureStorageService? storageService,
  })  : _apiClient = apiClient ??
            const ApiClient(
              baseUrl: 'http://10.0.2.2:8000',
            ),
        _storageService =
            storageService ?? const SecureStorageService();

    Future<void> dismiss(String actionType) async {
    final token = await _storageService.getAccessToken();

    await _apiClient.post(
      '/guidance/dismiss',
      {
        'action_type': actionType,
      },
      token: token,
    );
  }

  Future<DashboardGuidance> getNextStep() async {
    final token = await _storageService.getAccessToken();

    final response = await _apiClient.get(
      '/guidance/next-step',
      token: token,
    );

    return DashboardGuidance.fromJson(response as Map<String, dynamic>);
  }
}