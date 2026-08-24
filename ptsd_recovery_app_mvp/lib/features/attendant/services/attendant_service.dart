import '../../../core/network/api_client.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../models/connected_patient.dart';

class AttendantService {
  final ApiClient _apiClient;
  final SecureStorageService _storageService;

  AttendantService({
    ApiClient? apiClient,
    SecureStorageService? storageService,
  })  : _apiClient = apiClient ??
            const ApiClient(
              baseUrl: 'http://10.0.2.2:8000',
            ),
        _storageService =
            storageService ?? const SecureStorageService();

  Future<List<ConnectedPatient>> getConnectedPatients() async {
    final token = await _storageService.getAccessToken();

    final response = await _apiClient.get(
      '/connections/attendants/patients',
      token: token,
    );

    final json = response as List<dynamic>;

    return json
        .map(
          (item) => ConnectedPatient.fromJson(item as Map<String, dynamic>),
        )
        .toList();
  }

  Future<void> redeemInvite(String code) async {
    final token = await _storageService.getAccessToken();

    await _apiClient.post(
      '/connections/attendants/redeem',
      {
        'code': code,
      },
      token: token,
    );
  }
}