import '../../../core/network/api_client.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../models/progress_dashboard.dart';

class ProgressService {
  final ApiClient _apiClient;
  final SecureStorageService _storageService;

  ProgressService({
    ApiClient? apiClient,
    SecureStorageService? storageService,
  })  : _apiClient = apiClient ??
            const ApiClient(
              baseUrl: 'http://10.0.2.2:8000',
            ),
        _storageService =
            storageService ?? const SecureStorageService();

  Future<ProgressDashboard> getDashboard({
    required String period,
    int offset = 0,
  }) async {
    final token = await _storageService.getAccessToken();

    final response = await _apiClient.get(
      '/progress/dashboard?period=$period&offset=$offset',
      token: token,
    );

    return ProgressDashboard.fromJson(response as Map<String, dynamic>);
  }
}