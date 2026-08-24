import '../../../core/network/api_client.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../models/trigger.dart';
import '../models/trigger_suggestions.dart';

class TriggerService {
  final ApiClient _apiClient;
  final SecureStorageService _storageService;

  TriggerService({
    ApiClient? apiClient,
    SecureStorageService? storageService,
  })  : _apiClient = apiClient ??
            const ApiClient(
              baseUrl: 'http://10.0.2.2:8000',
            ),
        _storageService =
            storageService ?? const SecureStorageService();

  Future<List<Trigger>> getTriggers() async {
    final token = await _storageService.getAccessToken();

    final response = await _apiClient.get(
      '/triggers',
      token: token,
    );

    final triggersJson = response as List<dynamic>;

    return triggersJson
        .map((json) => Trigger.fromJson(json as Map<String, dynamic>))
        .toList();
  }
    Future<TriggerSuggestions> getSuggestions() async {
    final token = await _storageService.getAccessToken();

    final response = await _apiClient.get(
      '/triggers/suggestions',
      token: token,
    );

    return TriggerSuggestions.fromJson(response as Map<String, dynamic>);
  }

  Future<Trigger> createTrigger(String label, String? note) async {
    final token = await _storageService.getAccessToken();

    final response = await _apiClient.post(
      '/triggers',
      {
        'label': label,
        'note': note,
      },
      token: token,
    );

    return Trigger.fromJson(response);
  }

  Future<Trigger> updateTrigger(
    int id,
    String label,
    String? note,
  ) async {
    final token = await _storageService.getAccessToken();

    final response = await _apiClient.put(
      '/triggers/$id',
      {
        'label': label,
        'note': note,
      },
      token: token,
    );

    return Trigger.fromJson(response);
  }

  Future<void> deleteTrigger(int id) async {
    final token = await _storageService.getAccessToken();

    await _apiClient.delete(
      '/triggers/$id',
      token: token,
    );
  }
}