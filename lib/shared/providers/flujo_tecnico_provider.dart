import 'package:flutter/material.dart';
import '../../core/models/asignacion.dart';
import '../../features/tecnico/services/tecnico_api_service.dart';

class FlujoTecnicoProvider extends ChangeNotifier {
  final TecnicoApiService _apiService = TecnicoApiService();
  
  bool _isLoading = false;
  String? _errorMessage;
  
  List<Asignacion> _asignaciones = [];
  Asignacion? _asignacionActiva;
  String _tecnicoEstadoOperativo = 'disponible';

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Asignacion> get asignaciones => _asignaciones;
  Asignacion? get asignacionActiva => _asignacionActiva;
  String get tecnicoEstadoOperativo => _tecnicoEstadoOperativo;

  // Filtrado
  List<Asignacion> get asignacionesPendientes => _asignaciones.where((a) => a.estado == 'pendiente').toList();
  List<Asignacion> get asignacionesEnCurso => _asignaciones.where((a) => 
    ['aceptada', 'en_camino', 'en_lugar', 'trabajo_en_proceso'].contains(a.estado)
  ).toList();

  Future<void> loadMisAsignaciones() async {
    _setLoading(true);
    _errorMessage = null;
    try {
      _asignaciones = await _apiService.getMisAsignaciones();
      // Si hay una en curso, marcarla como activa
      final activas = asignacionesEnCurso;
      if (activas.isNotEmpty) {
        _asignacionActiva = activas.first;
      } else {
        _asignacionActiva = null;
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> responderAsignacion(int id, String estado) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      final updated = await _apiService.responderAsignacion(id, estado);
      await loadMisAsignaciones(); // Recargar para actualizar listas
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> avanzarProgreso(int id, String nuevoEstado) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      final updated = await _apiService.avanzarProgreso(id, nuevoEstado);
      _asignacionActiva = updated;
      // Actualizar en la lista
      final index = _asignaciones.indexWhere((a) => a.id == id);
      if (index != -1) {
        _asignaciones[index] = updated;
      }
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> cambiarMiDisponibilidad(String estado) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      await _apiService.cambiarDisponibilidad(estado);
      _tecnicoEstadoOperativo = estado;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<String> consultarEstadoSolicitud(int solicitudId) async {
    try {
      final sol = await _apiService.getSolicitudById(solicitudId);
      return sol.estado;
    } catch (e) {
      return 'error';
    }
  }

  Future<bool> registrarDiagnostico(int solicitudId, String diagnostico, String recomendaciones) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      // Usar endpoint de actualización de solicitud o uno específico si existe
      await _apiService.actualizarEstadoSolicitud(solicitudId, 'diagnostico_registrado');
      // Podríamos agregar un campo de texto en el backend si fuera necesario, 
      // pero el flujo dice que al registrar diagnóstico pasa a ese estado.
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
