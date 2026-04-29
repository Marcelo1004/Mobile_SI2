class Tracking {
  final int id;
  final int solicitudId;
  final int tecnicoId;
  final double latitud;
  final double longitud;
  final String timestamp;

  Tracking({
    required this.id,
    required this.solicitudId,
    required this.tecnicoId,
    required this.latitud,
    required this.longitud,
    required this.timestamp,
  });

  factory Tracking.fromJson(Map<String, dynamic> json) {
    return Tracking(
      id: json['id'],
      solicitudId: json['solicitud_id'],
      tecnicoId: json['tecnico_id'],
      latitud: json['latitud']?.toDouble() ?? 0.0,
      longitud: json['longitud']?.toDouble() ?? 0.0,
      timestamp: json['timestamp'],
    );
  }
}
