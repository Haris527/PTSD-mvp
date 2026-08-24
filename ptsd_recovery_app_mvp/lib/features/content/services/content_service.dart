import '../../../core/network/api_client.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../models/content_recommendations.dart';

class ContentService {
  final ApiClient _apiClient;
  final SecureStorageService _storageService;


  ContentService({
    ApiClient? apiClient,
    SecureStorageService? storageService,
  })  : _apiClient = apiClient ??
            const ApiClient(
              baseUrl: 'http://10.0.2.2:8000',
            ),
        _storageService =
            storageService ?? const SecureStorageService();

    Future<void> dismissContent(int contentId) async {
    final token = await _storageService.getAccessToken();

    await _apiClient.post(
      '/content/dismiss',
      {
        'content_id': contentId,
      },
      token: token,
    );
  }

  Future<ContentRecommendations> getRecommendations(String category) async {
    final token = await _storageService.getAccessToken();

    final response = await _apiClient.get(
      '/content/recommendations?category=$category',
      token: token,
    );

    return ContentRecommendations.fromJson(response as Map<String, dynamic>);
  }
}