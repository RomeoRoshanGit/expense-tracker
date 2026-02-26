import '../../core/network/api_client.dart';

class RemoteAuthDataSource {
  final ApiClient apiClient;

  RemoteAuthDataSource(this.apiClient);

  Future<Map<String, dynamic>> sendOtp(String phone) async {
    final response = await apiClient.post('/auth/send-otp/', data: {'phone': phone});
    // Requirement says response includes status, otp, user_exists, nickname, token
    return response.data;
  }

  Future<Map<String, dynamic>> createAccount(String phone, String nickname) async {
    final response = await apiClient.post('/auth/create-account/', data: {
      'phone': phone,
      'nickname': nickname,
    });
    return response.data; // Expected {status, token}
  }
}
