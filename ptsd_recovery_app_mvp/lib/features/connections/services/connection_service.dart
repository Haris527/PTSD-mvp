import '../../../core/network/api_client.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../models/attendant_connection.dart';
import '../models/therapist_list_item.dart';

class ConnectionService {
  final ApiClient _apiClient;
  final SecureStorageService _storageService;

  ConnectionService({
    ApiClient? apiClient,
    SecureStorageService? storageService,
  })  : _apiClient = apiClient ??
            const ApiClient(
              baseUrl: 'http://10.0.2.2:8000',
            ),
        _storageService =
            storageService ?? const SecureStorageService();

  Future<List<TherapistListItem>> getTherapists() async {
    final token = await _storageService.getAccessToken();

    final response = await _apiClient.get(
      '/connections/therapists',
      token: token,
    );

    final json = response as List<dynamic>;

    return json
        .map(
          (item) =>
              TherapistListItem.fromJson(item as Map<String, dynamic>),
        )
        .toList();
  }
  Future<void> joinAsAttendant({
    required String code,
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    await _apiClient.post(
      '/connections/attendants/join',
      {
        'code': code,
        'first_name': firstName,
        'last_name': lastName,
        'email': email,
        'password': password,
      },
    );
  }

  Future<void> requestTherapistConnection(int therapistId) async {
    final token = await _storageService.getAccessToken();

    await _apiClient.post(
      '/connections/therapists/request',
      {
        'therapist_id': therapistId,
      },
      token: token,
    );
  }

  Future<List<AttendantConnection>> getAttendants() async {
    final token = await _storageService.getAccessToken();

    final response = await _apiClient.get(
      '/connections/attendants/my',
      token: token,
    );

    final json = response as List<dynamic>;

    return json
        .map(
          (item) =>
              AttendantConnection.fromJson(item as Map<String, dynamic>),
        )
        .toList();
  }

  Future<void> removeAttendant(int connectionId) async {
    final token = await _storageService.getAccessToken();

    await _apiClient.delete(
      '/connections/attendants/$connectionId',
      token: token,
    );
  }

  Future<Map<String, dynamic>> inviteAttendant(String email) async {
    final token = await _storageService.getAccessToken();

    return await _apiClient.post(
      '/connections/attendants/invite',
      {
        'email': email,
      },
      token: token,
    );
  }
}