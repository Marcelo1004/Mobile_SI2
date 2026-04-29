import 'package:flutter/material.dart';
import '../../core/models/solicitud.dart';
import '../../features/cliente/services/cliente_api_service.dart';

class FlujoClienteProvider extends ChangeNotifier {
  final ClienteApiService _apiService = ClienteApiService();
  
  bool _isLoading = false;
  String? _errorMessage;
  
  List<Solicitud> _solicitudes = [];
  Solicitud? _solicitudActiva;
  Clasificacion? _clasificacionActual;
  List<dynamic> _talleresCandidatos = []; // Sucursales con servicios
  List<dynamic> _misVehiculos = [];
  
  int? _selectedSucursalId;
  int? _selectedServicioSucursalId;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Solicitud> get solicitudes => _solicitudes;
  Solicitud? get solicitudActiva => _solicitudActiva;
  Clasificacion? get clasificacionActual => _clasificacionActual;
  List<dynamic> get talleresCandidatos => _talleresCandidatos;
  List<dynamic> get misVehiculos => _misVehiculos;
  
  int? get selectedSucursalId => _selectedSucursalId;
  int? get selectedServicioSucursalId => _selectedServicioSucursalId;

  // Filtrado de solicitudes
  List<Solicitud> get solicitudesActivas => _solicitudes.where((s) => 
    s.estado != 'finalizada' && s.estado != 'rechazada' && s.estado != 'cancelada'
  ).toList();

  List<Solicitud> get historialSolicitudes => _solicitudes.where((s) => 
    s.estado == 'finalizada' || s.estado == 'rechazada' || s.estado == 'cancelada'
  ).toList();

  void selectTaller(int sucursalId, int servicioSucursalId) {
    _selectedSucursalId = sucursalId;
    _selectedServicioSucursalId = servicioSucursalId;
    notifyListeners();
  }

  Future<void> loadMisSolicitudes() async {
    _setLoading(true);
    _errorMessage = null;
    try {
      _solicitudes = await _apiService.getMisSolicitudes();
      // No asignar activa automáticamente, dejar que la UI decida
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadMisVehiculos() async {
    _setLoading(true);
    _errorMessage = null;
    try {
      _misVehiculos = await _apiService.getMisVehiculos();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadSucursalesCandidatas() async {
    _setLoading(true);
    _errorMessage = null;
    try {
      _talleresCandidatos = await _apiService.getSucursalesDisponibles();
      print('[FlujoClienteProvider] Candidatos cargados: ${_talleresCandidatos.length}');
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> reportarIncidente({
    required int clienteId, 
    required int vehiculoId, 
    required String descripcion, 
    required double lat, 
    required double lng,
  }) async {
    if (_selectedSucursalId == null || _selectedServicioSucursalId == null) {
      _errorMessage = "Debe seleccionar un taller antes de enviar.";
      notifyListeners();
      return false;
    }

    _setLoading(true);
    _errorMessage = null;
    try {
      final nueva = await _apiService.reportarIncidente({
        'cliente_id': clienteId,
        'vehiculo_id': vehiculoId,
        'sucursal_id': _selectedSucursalId,
        'servicio_sucursal_id': _selectedServicioSucursalId,
        'descripcion': descripcion,
        'latitud': lat,
        'longitud': lng,
      });
      _solicitudActiva = nueva;
      _solicitudes.insert(0, nueva);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> refreshSolicitudActiva(int id) async {
    try {
      final updated = await _apiService.getSolicitudById(id);
      _solicitudActiva = updated;
      // Actualizar en la lista general también
      final index = _solicitudes.indexWhere((s) => s.id == id);
      if (index != -1) {
        _solicitudes[index] = updated;
      }
      notifyListeners();
    } catch (e) {
      print("Error refreshing solicitud: $e");
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
