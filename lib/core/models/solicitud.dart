class Solicitud {
  final int id;
  final int clienteId;
  final int? vehiculoId;
  final int sucursalId;
  final String descripcion;
  final String estado; // pendiente, tecnico_asignado, en_camino, punto_encuentro, trabajo_en_proceso, finalizado, cancelado
  final double? latitud;
  final double? longitud;
  final String? createdAt;

  Solicitud({
    required this.id,
    required this.clienteId,
    this.vehiculoId,
    required this.sucursalId,
    required this.descripcion,
    required this.estado,
    this.latitud,
    this.longitud,
    this.createdAt,
  });

  factory Solicitud.fromJson(Map<String, dynamic> json) {
    return Solicitud(
      id: json['id'],
      clienteId: json['cliente_id'],
      vehiculoId: json['vehiculo_id'],
      sucursalId: json['sucursal_id'],
      descripcion: json['descripcion'] ?? '',
      estado: json['estado'],
      latitud: json['latitud']?.toDouble(),
      longitud: json['longitud']?.toDouble(),
      createdAt: json['created_at'],
    );
  }
}

class Clasificacion {
  final int id;
  final int solicitudId;
  final String nivelGravedad;
  final String categoriaIncidente;
  final String diagnosticoPreliminar;

  Clasificacion({
    required this.id,
    required this.solicitudId,
    required this.nivelGravedad,
    required this.categoriaIncidente,
    required this.diagnosticoPreliminar,
  });

  factory Clasificacion.fromJson(Map<String, dynamic> json) {
    return Clasificacion(
      id: json['id'],
      solicitudId: json['solicitud_id'],
      nivelGravedad: json['nivel_gravedad'],
      categoriaIncidente: json['categoria_incidente'],
      diagnosticoPreliminar: json['diagnostico_preliminar'],
    );
  }
}
