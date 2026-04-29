import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../shared/providers/flujo_cliente_provider.dart';
import '../../../core/models/solicitud.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/custom_cards.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../../shared/widgets/state_widgets.dart';

class SeguimientoSolicitudScreen extends StatefulWidget {
  final int solicitudId;
  const SeguimientoSolicitudScreen({super.key, required this.solicitudId});

  @override
  State<SeguimientoSolicitudScreen> createState() => _SeguimientoSolicitudScreenState();
}

class _SeguimientoSolicitudScreenState extends State<SeguimientoSolicitudScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startPolling();
  }

  void _startPolling() {
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (mounted) {
        context.read<FlujoClienteProvider>().refreshSolicitudActiva(widget.solicitudId);
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FlujoClienteProvider>().refreshSolicitudActiva(widget.solicitudId);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FlujoClienteProvider>();
    final sol = provider.solicitudActiva;

    if (sol == null || sol.id != widget.solicitudId) {
      return const Scaffold(
        body: LoadingStateWidget(message: 'Sincronizando estado...'),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Seguimiento #${sol.id}'),
      ),
      body: RefreshIndicator(
        onRefresh: () => provider.refreshSolicitudActiva(widget.solicitudId),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildMainInfoCard(sol),
              const SizedBox(height: 24),
              Text(
                'Estado del servicio',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppColors.primary),
              ),
              const SizedBox(height: 16),
              _buildTimeline(sol),
              const SizedBox(height: 32),
              if (sol.estado == 'pendiente_pago') _buildPaymentActionCard(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMainInfoCard(Solicitud sol) {
    return SectionCard(
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.info_rounded, color: AppColors.primary),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Estado Actual', style: TextStyle(color: AppColors.greyText, fontSize: 12)),
                    const SizedBox(height: 4),
                    Text(
                      _getFriendlyStatus(sol.estado),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ],
                ),
              ),
              StatusBadge(status: sol.estado),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Divider(height: 1),
          ),
          Row(
            children: [
              const Icon(Icons.description_outlined, size: 16, color: AppColors.greyText),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  sol.descripcion,
                  style: const TextStyle(fontSize: 14, color: AppColors.darkText),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _getFriendlyStatus(String estado) {
    switch (estado) {
      case 'pendiente_taller': return 'Esperando al taller';
      case 'tecnico_asignado': return 'Técnico asignado';
      case 'en_camino': return 'Técnico en camino';
      case 'en_lugar': return 'Técnico en sitio';
      case 'trabajo_en_proceso': return 'En reparación';
      case 'pendiente_pago': return 'Pendiente de pago';
      case 'pago_confirmado': return 'Pago verificado';
      case 'diagnostico_registrado': return 'Servicio completado';
      case 'finalizada': return 'Finalizada';
      default: return estado.replaceAll('_', ' ').toUpperCase();
    }
  }

  Widget _buildTimeline(Solicitud sol) {
    final steps = [
      {'id': 'pendiente_taller', 'label': 'Reporte recibido'},
      {'id': 'tecnico_asignado', 'label': 'Técnico asignado'},
      {'id': 'en_camino', 'label': 'En camino a tu ubicación'},
      {'id': 'en_lugar', 'label': 'Técnico en sitio'},
      {'id': 'trabajo_en_proceso', 'label': 'Reparación en curso'},
      {'id': 'pendiente_pago', 'label': 'Pendiente de pago'},
      {'id': 'finalizada', 'label': 'Servicio finalizado'},
    ];

    int activeIdx = steps.indexWhere((s) => s['id'] == sol.estado);
    if (activeIdx == -1) {
      if (sol.estado == 'pago_confirmado' || sol.estado == 'diagnostico_registrado') activeIdx = 5;
      if (sol.estado == 'finalizada') activeIdx = 6;
    }

    return Column(
      children: List.generate(steps.length, (idx) {
        final s = steps[idx];
        final isCompleted = idx < activeIdx;
        final isActive = idx == activeIdx;
        final isLast = idx == steps.length - 1;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 500),
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: isCompleted ? AppColors.completed : (isActive ? AppColors.primary : Colors.white),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isCompleted ? AppColors.completed : (isActive ? AppColors.primary : AppColors.border),
                      width: 2,
                    ),
                  ),
                  child: isCompleted
                      ? const Icon(Icons.check, size: 14, color: AppColors.primary)
                      : (isActive
                          ? Center(
                              child: Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(color: AppColors.accent, shape: BoxShape.circle),
                              ),
                            )
                          : null),
                ),
                if (!isLast)
                  Container(
                    width: 2,
                    height: 32,
                    color: isCompleted ? AppColors.completed : AppColors.border,
                  ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s['label']!,
                    style: TextStyle(
                      fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                      fontSize: 15,
                      color: isActive ? AppColors.primary : (isCompleted ? AppColors.darkText : AppColors.greyText),
                    ),
                  ),
                  if (isActive)
                    Padding(
                      padding: const EdgeInsets.only(top: 4, bottom: 12),
                      child: Text(
                        _getStatusSubtitle(sol.estado),
                        style: const TextStyle(fontSize: 12, color: AppColors.primary),
                      ),
                    )
                  else
                    const SizedBox(height: 16),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }

  String _getStatusSubtitle(String estado) {
    switch (estado) {
      case 'pendiente_taller': return 'Estamos buscando el técnico ideal para ti.';
      case 'tecnico_asignado': return 'Preparando herramientas para salir.';
      case 'en_camino': return 'Sigue al técnico en el mapa en tiempo real.';
      case 'en_lugar': return 'Evaluando la falla del vehículo.';
      case 'trabajo_en_proceso': return 'Manos a la obra. Estarás listo pronto.';
      case 'pendiente_pago': return 'Por favor procede al pago del servicio.';
      default: return 'Actualizando estado...';
    }
  }

  Widget _buildPaymentActionCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.accent,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: AppColors.accent.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 5)),
        ],
      ),
      child: Column(
        children: [
          const Icon(Icons.qr_code_scanner_rounded, size: 48, color: AppColors.primary),
          const SizedBox(height: 16),
          const Text(
            '¡Trabajo Concluido!',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.primary),
          ),
          const SizedBox(height: 8),
          const Text(
            'Escanea el código QR para realizar el pago y finalizar el proceso.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.primary, fontSize: 14),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => _showQRDialog(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 56),
            ),
            child: const Text('MOSTRAR QR DE PAGO'),
          ),
        ],
      ),
    );
  }

  void _showQRDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Pago con QR'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.qr_code_2_rounded, size: 180, color: AppColors.primary),
            ),
            const SizedBox(height: 20),
            const Text(
              'Una vez realizado el pago, el encargado lo verificará para habilitar el diagnóstico final.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: AppColors.greyText),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('ENTENDIDO', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
