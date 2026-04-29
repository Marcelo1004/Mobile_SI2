import 'package:veltra_mob/core/network/api_client.dart';
import 'package:veltra_mob/core/models/asignacion.dart';

class TecnicoApiService {
  final ApiClient _apiClient = ApiClient();

  Future<List<Asignacion>> getMisAsignaciones() async {
    final response = await _apiClient.get('/asignaciones/');
    if (response is List) {
      return response.map((e) => Asignacion.fromJson(e)).toList();
    }
    return [];
  }

  Future<Asignacion> responderAsignacion(int asignacionId, String estado) async {
    final response = await _apiClient.patch('/asignaciones/$asignacionId/responder', {
      'estado': estado // aceptada, rechazada
    });
    return Asignacion.fromJson(response);
  }

  Future<void> reportarUbicacion(int solicitudId, double latitud, double longitud) async {
    await _apiClient.post('/tracking/', {
      'solicitud_id': solicitudId,
      'latitud': latitud,
      'longitud': longitud,
    });
  }

  Future<void> actualizarEstadoSolicitud(int solicitudId, String nuevoEstado) async {
    await _apiClient.patch('/solicitudes/$solicitudId/estado', {
      'estado': nuevoEstado // punto_encuentro, trabajo_en_proceso
    });
  }

  Future<Asignacion> avanzarProgreso(int asignacionId, String estado) async {
    final response = await _apiClient.patch('/asignaciones/$asignacionId/progreso', {
      'estado': estado 
    });
    return Asignacion.fromJson(response);
  }

  Future<void> cambiarDisponibilidad(String estado) async {
    await _apiClient.patch('/tecnicos/mi-disponibilidad', {
      'estado_operativo': estado
    });
  }

  Future<dynamic> getSolicitudById(int id) async {
    return await _apiClient.get('/solicitudes/$id');
  }

  Future<dynamic> getEstadoPago(int solicitudId) async {
    try {
      final response = await _apiClient.get('/pagos/solicitud/$solicitudId');
      return response;
    } catch (e) {
      return null;
    }
  }
}
