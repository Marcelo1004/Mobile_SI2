class ApiConstants {
  // Use 10.0.2.2 for Android Emulator connecting to localhost backend
  // Use localhost or 127.0.0.1 for iOS Simulator or Chrome Web
  // Use your computer's IP address for physical devices
  static const String baseUrl = 'http://127.0.0.1:8000/api/v1'; 
  
  static const String loginEndpoint = '/auth/login';
  static const String registerEndpoint = '/onboarding/registro-cliente';
  
  // Bloque E & F
  static const String solicitudesEndpoint = '/solicitudes';
  static const String asignacionesEndpoint = '/asignaciones';
  static const String trackingEndpoint = '/tracking';
}
