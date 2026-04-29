class Asignacion {
  final int id;
  final int solicitudId;
  final int tecnicoId;
  final String estado; // pendiente, aceptada, rechazada
  final String? createdAt;

  Asignacion({
    required this.id,
    required this.solicitudId,
    required this.tecnicoId,
    required this.estado,
    this.createdAt,
  });

  factory Asignacion.fromJson(Map<String, dynamic> json) {
    return Asignacion(
      id: json['id'],
      solicitudId: json['solicitud_id'],
      tecnicoId: json['tecnico_id'],
      estado: json['estado'],
      createdAt: json['created_at'],
    );
  }
}
