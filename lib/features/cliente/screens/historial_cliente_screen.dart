import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../shared/providers/flujo_cliente_provider.dart';
import '../../../core/models/solicitud.dart';

class HistorialClienteScreen extends StatefulWidget {
  const HistorialClienteScreen({super.key});

  @override
  State<HistorialClienteScreen> createState() => _HistorialClienteScreenState();
}

class _HistorialClienteScreenState extends State<HistorialClienteScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FlujoClienteProvider>().loadMisSolicitudes();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FlujoClienteProvider>();
    final historial = provider.historialSolicitudes;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de Incidentes'),
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: Colors.white,
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : historial.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: historial.length,
                  itemBuilder: (context, index) {
                    final sol = historial[index];
                    return _buildSolicitudCard(sol);
                  },
                ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          const Text('No tienes solicitudes finalizadas.', style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildSolicitudCard(Solicitud sol) {
    final isCancelada = sol.estado == 'cancelada' || sol.estado == 'rechazada';
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isCancelada ? Colors.red.shade50 : Colors.green.shade50,
          child: Icon(
            isCancelada ? Icons.close : Icons.check,
            color: isCancelada ? Colors.red : Colors.green,
          ),
        ),
        title: Text('ID: ${sol.id} — ${sol.descripcion}', maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text('Estado: ${sol.estado.toString().toUpperCase()}'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          // Mostrar detalle si se desea
        },
      ),
    );
  }
}
