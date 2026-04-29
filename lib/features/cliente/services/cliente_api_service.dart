import 'dart:convert';
import 'package:veltra_mob/core/network/api_client.dart';
import 'package:veltra_mob/core/models/solicitud.dart';
import 'package:veltra_mob/core/storage/secure_storage.dart';

class ClienteApiService {
  final ApiClient _apiClient = ApiClient();

  Future<Solicitud> reportarIncidente(Map<String, dynamic> data) async {
    // cliente_id must be injected by the provider/UI calling this method
    final response = await _apiClient.post('/solicitudes/', data);
    return Solicitud.fromJson(response);
  }

  Future<List<Solicitud>> getMisSolicitudes() async {
    final response = await _apiClient.get('/solicitudes/');
    if (response is List) {
      return response.map((e) => Solicitud.fromJson(e)).toList();
    }
    return [];
  }

  Future<Solicitud> getSolicitudById(int id) async {
    final response = await _apiClient.get('/solicitudes/$id');
    return Solicitud.fromJson(response);
  }

  Future<Clasificacion?> getClasificacion(int solicitudId) async {
    try {
      final response = await _apiClient.get('/clasificacion-incidente/solicitud/$solicitudId');
      return Clasificacion.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  Future<List<dynamic>> getTalleresCandidatos(int solicitudId) async {
    try {
      final response = await _apiClient.get('/despacho/$solicitudId/sugerencias');
      return response;
    } catch (e) {
      return [];
    }
  }
  
  Future<List<dynamic>> getTracking(int solicitudId) async {
    try {
      final response = await _apiClient.get('/tracking/$solicitudId');
      return response;
    } catch (e) {
      return [];
    }
  }

  Future<List<dynamic>> getMisVehiculos() async {
    try {
      final response = await _apiClient.get('/vehiculos/');
      if (response is List) {
        return response;
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// Retorna sucursales activas con sus servicios_sucursales disponibles.
  /// Endpoint accesible para clientes autenticados sin permisos RBAC adicionales.
  Future<List<dynamic>> getSucursalesDisponibles() async {
    try {
      print('[ClienteApiService] GET /sucursales/disponibles');
      final response = await _apiClient.get('/sucursales/para-clientes');
      print('[ClienteApiService] sucursales/disponibles RESPONSE: $response');
      if (response is List) {
        return response;
      }
      return [];
    } catch (e) {
      print('[ClienteApiService] ERROR getSucursalesDisponibles: $e');
      return [];
    }
  }
}
