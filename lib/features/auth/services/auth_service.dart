import 'package:veltra_mob/core/network/api_client.dart';
import 'package:veltra_mob/core/constants/api_constants.dart';

class AuthService {
  final ApiClient _apiClient = ApiClient();

  Future<Map<String, dynamic>> login(String username, String password) async {
    // FastAPI controller expects JSON: LoginRequest(email, password)
    print('AUTH SERVICE LOGIN START');
    print('LOGIN URL: ${ApiConstants.baseUrl}${ApiConstants.loginEndpoint}');
    print('LOGIN PAYLOAD: {"email": "$username", "password": "***"}');
    final response = await _apiClient.post(
      ApiConstants.loginEndpoint, 
      {'email': username, 'password': password}
    );
    print('LOGIN RESPONSE: $response');
    return response;
  }

  Future<Map<String, dynamic>> getCurrentUser() async {
    print('AUTH SERVICE: Getting current user from /auth/me');
    final response = await _apiClient.get('/auth/me');
    print('AUTH SERVICE /auth/me RESPONSE: $response');
    return response;
  }
}
