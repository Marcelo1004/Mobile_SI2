import 'package:flutter/material.dart';
import 'package:veltra_mob/core/models/solicitud.dart';
import 'package:veltra_mob/core/network/api_client.dart';

class FlujoEncargadoProvider extends ChangeNotifier {
  final ApiClient _apiClient = ApiClient();
  
  bool _isLoading = false;
  String? _errorMessage;
  
  List<Solicitud> _solicitudesPendientesAsignacion = [];
  List<Solicitud> _solicitudesPendientesPago = [];
  List<dynamic> _tecnicosDisponibles = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Solicitud> get solicitudesPendientesAsignacion => _solicitudesPendientesAsignacion;
  List<Solicitud> get solicitudesPendientesPago => _solicitudesPendientesPago;
  List<dynamic> get tecnicosDisponibles => _tecnicosDisponibles;

  Future<void> loadPendientes() async {
    _setLoading(true);
    try {
      final resAsig = await _apiClient.get('/solicitudes/?estado=pendiente_taller');
      if (resAsig is List) {
        _solicitudesPendientesAsignacion = resAsig.map((e) => Solicitud.fromJson(e)).toList();
      }

      final resPago = await _apiClient.get('/solicitudes/?estado=pendiente_pago');
      if (resPago is List) {
        _solicitudesPendientesPago = resPago.map((e) => Solicitud.fromJson(e)).toList();
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadTecnicosDisponibles() async {
    _setLoading(true);
    try {
      final response = await _apiClient.get('/tecnicos/disponibles');
      if (response is List) {
        _tecnicosDisponibles = response;
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> asignarTecnico(int solicitudId, int tecnicoId) async {
    _setLoading(true);
    try {
      await _apiClient.post('/asignaciones/', {
        'solicitud_id': solicitudId,
        'tecnico_id': tecnicoId,
        'prioridad': 'normal',
      });
      await loadPendientes();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> confirmarPago(int solicitudId) async {
    _setLoading(true);
    try {
      await _apiClient.patch('/solicitudes/$solicitudId/estado', {
        'estado': 'pago_confirmado'
      });
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
