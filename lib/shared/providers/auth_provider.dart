import 'dart:convert';
import 'package:flutter/material.dart';
import '../../core/storage/secure_storage.dart';
import '../../features/auth/services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  bool _isLoading = true;
  bool _isAuthenticated = false;
  
  int? _usuarioId;
  String? _email;
  String? _userRole;
  int? _clienteId;
  int? _tecnicoId;
  
  final AuthService _authService = AuthService();

  String? _errorMessage;

  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  String? get userRole => _userRole;
  String? get userEmail => _email;
  int? get usuarioId => _usuarioId;
  int? get clienteId => _clienteId;
  int? get tecnicoId => _tecnicoId;
  String? get errorMessage => _errorMessage;

  AuthProvider() {
    _checkToken();
  }

  Future<void> _checkToken() async {
    final token = await SecureStorage.getToken();
    if (token != null) {
      await _fetchUserProfile();
    } else {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _fetchUserProfile() async {
    try {
      final payload = await _authService.getCurrentUser();
      print('AUTH PROVIDER: Profile received. ID: ${payload['id']}, Role: ${payload['type']}');
      
      _usuarioId = payload['id'];
      _email = payload['correo'];
      _userRole = payload['type']?.toString().toLowerCase();
      _clienteId = payload['cliente_id'];
      _tecnicoId = payload['tecnico_id'];
      
      _isAuthenticated = true;
      print('AUTH PROVIDER: State updated. Authenticated: $_isAuthenticated, Role: $_userRole');
      
    } catch (e) {
      print('AUTH PROVIDER Profile Fetch Error: $e');
      _isAuthenticated = false;
      await SecureStorage.deleteToken();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login(String username, String password) async {
    try {
      print('AUTH PROVIDER: Starting login for $username');
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
      
      final response = await _authService.login(username, password);
      print('AUTH PROVIDER: login response received');
      final token = response['access_token'];
      
      await SecureStorage.saveToken(token);
      await _fetchUserProfile();
      return true;
    } catch (e) {
      print('AUTH PROVIDER: Login exception: $e');
      _isLoading = false;
      _errorMessage = 'Correo o contraseña incorrectos';
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await SecureStorage.deleteToken();
    _isAuthenticated = false;
    _usuarioId = null;
    _email = null;
    _userRole = null;
    _clienteId = null;
    _tecnicoId = null;
    _errorMessage = null;
    notifyListeners();
  }
}
