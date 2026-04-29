import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';
import '../storage/secure_storage.dart';

class ApiException implements Exception {
  final String message;
  final int statusCode;
  ApiException(this.message, this.statusCode);
  
  @override
  String toString() => 'ApiException: $message (Status: $statusCode)';
}

class ApiClient {
  Future<Map<String, String>> _getHeaders() async {
    final token = await SecureStorage.getToken();
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  Future<dynamic> get(String endpoint) async {
    final url = Uri.parse('${ApiConstants.baseUrl}$endpoint');
    final response = await http.get(url, headers: await _getHeaders());
    return _processResponse(response);
  }

  Future<dynamic> post(String endpoint, Map<String, dynamic> body) async {
    final url = Uri.parse('${ApiConstants.baseUrl}$endpoint');
    final encodedBody = jsonEncode(body);
    print('POST URL: $url');
    
    // Mask password in logs
    final Map<String, dynamic> safeBody = Map.from(body);
    if (safeBody.containsKey('password')) {
      safeBody['password'] = '***';
    }
    print('POST BODY: ${jsonEncode(safeBody)}');
    
    final response = await http.post(
      url, 
      headers: await _getHeaders(),
      body: encodedBody,
    );
    print('POST STATUS: ${response.statusCode}');
    print('POST RESPONSE: ${response.body}');
    return _processResponse(response);
  }
  
  Future<dynamic> patch(String endpoint, Map<String, dynamic> body) async {
    final url = Uri.parse('${ApiConstants.baseUrl}$endpoint');
    final response = await http.patch(
      url, 
      headers: await _getHeaders(),
      body: jsonEncode(body),
    );
    return _processResponse(response);
  }

  Future<dynamic> postFormUrlEncoded(Uri url, Map<String, String> body) async {
    final response = await http.post(
      url, 
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        'Accept': 'application/json',
      },
      body: body,
    );
    return _processResponse(response);
  }

  dynamic _processResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return null;
      return jsonDecode(response.body);
    } else {
      String message = 'Error inesperado';
      try {
        final body = jsonDecode(response.body);
        message = body['detail'] ?? body['message'] ?? message;
      } catch (_) {}
      throw ApiException(message, response.statusCode);
    }
  }
}
