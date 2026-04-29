import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../shared/providers/flujo_tecnico_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/custom_cards.dart';
import '../../../shared/widgets/status_badge.dart';

class DetalleAsignacionScreen extends StatefulWidget {
  final int asignacionId;
  const DetalleAsignacionScreen({super.key, required this.asignacionId});

  @override
  State<DetalleAsignacionScreen> createState() => _DetalleAsignacionScreenState();
}

class _DetalleAsignacionScreenState extends State<DetalleAsignacionScreen> {
  Timer? _statusTimer;
  String _solicitudEstado = 'desconocido';

  @override
  void initState() {
    super.initState();
    _checkSolicitudStatus();
  }

  void _checkSolicitudStatus() {
    final provider = context.read<FlujoTecnicoProvider>();
    final idx = provider.asignaciones.indexWhere((a) => a.id == widget.asignacionId);
    if (idx != -1) {
      final solId = provider.asignaciones[idx].solicitudId;
      _statusTimer = Timer.periodic(const Duration(seconds: 5), (_) async {
        final estado = await provider.consultarEstadoSolicitud(solId);
        if (mounted) setState(() => _solicitudEstado = estado);
      });
    }
  }

  @override
  void dispose() {
    _statusTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FlujoTecnicoProvider>();
    final idx = provider.asignaciones.indexWhere((a) => a.id == widget.asignacionId);

    if (idx == -1) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detalle')),
        body: const Center(child: Text('Asignación no encontrada')),
      );
    }

    final asig = provider.asignaciones[idx];

    return Scaffold(
      appBar: AppBar(
        title: Text('Asignación #${asig.id}'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildInfoCard(asig),
            const SizedBox(height: 32),
            _sectionLabel('ACCIONES DISPONIBLES'),
            const SizedBox(height: 16),
            _buildActionPanel(asig, provider),
            const SizedBox(height: 32),
            if (provider.errorMessage != null)
              _buildErrorBanner(provider.errorMessage!),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w900,
        color: AppColors.greyText,
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _buildErrorBanner(String message) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.error.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.error.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, color: AppColors.error, size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text(message, style: const TextStyle(color: AppColors.error, fontSize: 13))),
        ],
      ),
    );
  }

  Widget _buildInfoCard(dynamic asig) {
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
                child: const Icon(Icons.engineering_rounded, color: AppColors.primary, size: 32),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Estado de la Misión', style: TextStyle(color: AppColors.greyText, fontSize: 12)),
                    const SizedBox(height: 4),
                    StatusBadge(status: asig.estado.toString()),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text('Solicitud', style: TextStyle(color: AppColors.greyText, fontSize: 12)),
                  Text('#${asig.solicitudId}', style: const TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
            ],
          ),
          const Padding(padding: EdgeInsets.symmetric(vertical: 20), child: Divider(height: 1)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _miniInfo(Icons.calendar_today_rounded, 'Creada', asig.createdAt.toString().split(' ')[0]),
              _miniInfo(
                Icons.account_balance_wallet_rounded, 
                'Pago', 
                _solicitudEstado == 'pago_confirmado' || _solicitudEstado == 'diagnostico_registrado' ? 'CONFIRMADO' : 'PENDIENTE',
                color: _solicitudEstado == 'pago_confirmado' || _solicitudEstado == 'diagnostico_registrado' ? AppColors.completed : Colors.orange,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _miniInfo(IconData icon, String label, String value, {Color? color}) {
    return Column(
      children: [
        Icon(icon, size: 18, color: color ?? AppColors.greyText),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(fontSize: 10, color: AppColors.greyText, fontWeight: FontWeight.w600)),
        Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: color ?? AppColors.darkText)),
      ],
    );
  }

  Widget _buildActionPanel(dynamic asig, FlujoTecnicoProvider provider) {
    switch (asig.estado) {
      case 'pendiente':
        return Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: () => provider.responderAsignacion(asig.id, 'aceptada'),
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.completed, foregroundColor: AppColors.primary),
                child: const Text('ACEPTAR'),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: OutlinedButton(
                onPressed: () => provider.responderAsignacion(asig.id, 'rechazada'),
                style: OutlinedButton.styleFrom(foregroundColor: AppColors.error, side: const BorderSide(color: AppColors.error)),
                child: const Text('RECHAZAR'),
              ),
            ),
          ],
        );
      case 'aceptada':
        return _actionButton('INICIAR VIAJE', Icons.local_shipping_rounded, () => provider.avanzarProgreso(asig.id, 'en_camino'), color: AppColors.primary);
      case 'en_camino':
        return _actionButton('REPORTAR LLEGADA', Icons.location_on_rounded, () => provider.avanzarProgreso(asig.id, 'en_lugar'), color: Colors.blue);
      case 'en_lugar':
        return _actionButton('INICIAR REPARACIÓN', Icons.build_rounded, () => provider.avanzarProgreso(asig.id, 'trabajo_en_proceso'), color: Colors.orange);
      case 'trabajo_en_proceso':
        return _actionButton('FINALIZAR TRABAJO', Icons.check_circle_rounded, () => provider.avanzarProgreso(asig.id, 'trabajo_finalizado'), color: AppColors.completed, textColor: AppColors.primary);
      case 'trabajo_finalizado':
        return _buildPaymentDiagnosticCheck(asig, provider);
      default:
        return const Center(child: Text('Operación finalizada.', style: TextStyle(color: AppColors.greyText)));
    }
  }

  Widget _actionButton(String label, IconData icon, VoidCallback onPressed, {Color? color, Color? textColor}) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: color ?? AppColors.primary,
        foregroundColor: textColor ?? Colors.white,
        elevation: 4,
      ),
    );
  }

  Widget _buildPaymentDiagnosticCheck(dynamic asig, FlujoTecnicoProvider provider) {
    final bool canDiagnose = _solicitudEstado == 'pago_confirmado' || _solicitudEstado == 'diagnostico_registrado';

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: canDiagnose ? AppColors.completed.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: canDiagnose ? AppColors.completed : Colors.orange, width: 1.5),
          ),
          child: Column(
            children: [
              Icon(canDiagnose ? Icons.verified_rounded : Icons.pending_rounded, color: canDiagnose ? AppColors.completed : Colors.orange, size: 32),
              const SizedBox(height: 12),
              Text(
                canDiagnose ? 'PAGO VERIFICADO' : 'ESPERANDO PAGO',
                style: TextStyle(fontWeight: FontWeight.w900, color: canDiagnose ? AppColors.primary : Colors.orange.shade900),
              ),
              const SizedBox(height: 8),
              Text(
                canDiagnose 
                  ? 'El sistema ha confirmado el pago. Ya puedes registrar el diagnóstico final.' 
                  : 'El cliente debe realizar el pago vía QR para que puedas concluir el servicio.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: canDiagnose ? () => _showDiagnosticoDialog(asig.solicitudId, provider) : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          child: const Text('REGISTRAR DIAGNÓSTICO FINAL'),
        ),
      ],
    );
  }

  void _showDiagnosticoDialog(int solicitudId, FlujoTecnicoProvider provider) {
    final diagController = TextEditingController();
    final recController = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Diagnóstico Final'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: diagController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: '¿Cuál fue la falla?',
                  hintText: 'Describe el hallazgo técnico...',
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: recController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Recomendaciones',
                  hintText: 'Sugerencias para el cliente...',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCELAR')),
          ElevatedButton(
            onPressed: () async {
              if (diagController.text.isEmpty) return;
              final ok = await provider.registrarDiagnostico(solicitudId, diagController.text, recController.text);
              if (ok && mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('✅ Servicio completado exitosamente'), backgroundColor: AppColors.completed),
                );
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(minimumSize: const Size(100, 40)),
            child: const Text('GUARDAR'),
          ),
        ],
      ),
    );
  }
}
