import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../shared/providers/flujo_cliente_provider.dart';
import '../../cliente/services/cliente_api_service.dart';

class TrackingClienteScreen extends StatefulWidget {
  const TrackingClienteScreen({super.key});

  @override
  State<TrackingClienteScreen> createState() => _TrackingClienteScreenState();
}

class _TrackingClienteScreenState extends State<TrackingClienteScreen> {
  final ClienteApiService _api = ClienteApiService();
  List<dynamic> _trackingInfo = [];

  @override
  void initState() {
    super.initState();
    _loadTracking();
  }

  Future<void> _loadTracking() async {
    final prov = context.read<FlujoClienteProvider>();
    if (prov.solicitudActiva != null) {
      final data = await _api.getTracking(prov.solicitudActiva!.id);
      setState(() {
        _trackingInfo = data;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Seguimiento en Vivo')),
      body: Column(
        children: [
          Container(
            height: 250,
            color: Colors.grey.shade300,
            child: const Center(
              child: Text(
                'MAPA GOOGLE MAPS\n(Requiere Flutter Compile)',
                textAlign: TextAlign.center,
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _trackingInfo.length,
              itemBuilder: (context, index) {
                final tr = _trackingInfo[index];
                return ListTile(
                  leading: const Icon(Icons.location_on, color: Colors.blue),
                  title: Text('Lat: ${tr['latitud']}, Lng: ${tr['longitud']}'),
                  subtitle: Text(tr['timestamp'].toString()),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _loadTracking,
        child: const Icon(Icons.refresh),
      ),
    );
  }
}
