import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../shared/providers/flujo_encargado_provider.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/custom_cards.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../../shared/widgets/state_widgets.dart';

class HomeEncargadoScreen extends StatefulWidget {
  const HomeEncargadoScreen({super.key});

  @override
  State<HomeEncargadoScreen> createState() => _HomeEncargadoScreenState();
}

class _HomeEncargadoScreenState extends State<HomeEncargadoScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _refresh();
  }

  void _refresh() {
    context.read<FlujoEncargadoProvider>().loadPendientes();
    context.read<FlujoEncargadoProvider>().loadTecnicosDisponibles();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FlujoEncargadoProvider>();
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('VELTRA DASHBOARD'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'ASIGNACIONES', icon: Icon(Icons.assignment_ind_rounded)),
            Tab(text: 'PAGOS', icon: Icon(Icons.payments_rounded)),
          ],
        ),
        actions: [
          IconButton(icon: const Icon(Icons.refresh_rounded), onPressed: _refresh),
          IconButton(icon: const Icon(Icons.logout_rounded), onPressed: () => auth.logout()),
          const SizedBox(width: 8),
        ],
      ),
      body: provider.isLoading
          ? const LoadingStateWidget(message: 'Cargando operaciones...')
          : TabBarView(
              controller: _tabController,
              children: [
                _buildAsignacionesTab(provider),
                _buildPagosTab(provider),
              ],
            ),
    );
  }

  Widget _buildAsignacionesTab(FlujoEncargadoProvider provider) {
    if (provider.solicitudesPendientesAsignacion.isEmpty) {
      return const EmptyStateWidget(
        title: 'Todo al día',
        message: 'No hay solicitudes pendientes de asignación.',
        icon: Icons.check_circle_outline_rounded,
      );
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: provider.solicitudesPendientesAsignacion.map((s) => _buildSolicitudCard(s, provider)).toList(),
    );
  }

  Widget _buildPagosTab(FlujoEncargadoProvider provider) {
    if (provider.solicitudesPendientesPago.isEmpty) {
      return const EmptyStateWidget(
        title: 'Sin pagos pendientes',
        message: 'No hay transacciones por verificar.',
        icon: Icons.account_balance_wallet_rounded,
      );
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: provider.solicitudesPendientesPago.map((s) => _buildPagoCard(s, provider)).toList(),
    );
  }

  Widget _buildSolicitudCard(dynamic s, FlujoEncargadoProvider provider) {
    return SectionCard(
      margin: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('SOLICITUD #${s.id}', style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.primary)),
              StatusBadge(status: s.estado, small: true),
            ],
          ),
          const SizedBox(height: 12),
          Text(s.descripcion, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          const Text('SELECCIONAR TÉCNICO:', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: AppColors.greyText, letterSpacing: 1.1)),
          const SizedBox(height: 12),
          if (provider.tecnicosDisponibles.isEmpty)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppColors.error.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
              child: const Row(
                children: [
                  Icon(Icons.warning_amber_rounded, color: AppColors.error, size: 16),
                  SizedBox(width: 8),
                  Text('No hay técnicos disponibles', style: TextStyle(color: AppColors.error, fontSize: 12, fontWeight: FontWeight.bold)),
                ],
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: provider.tecnicosDisponibles.map((t) {
                return ChoiceChip(
                  label: Text('Técnico #${t['id']}'),
                  selected: false,
                  onSelected: (_) async {
                    final ok = await provider.asignarTecnico(s.id, t['id']);
                    if (ok && mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('✅ Técnico asignado'), backgroundColor: AppColors.primary),
                      );
                    }
                  },
                );
              }).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildPagoCard(dynamic s, FlujoEncargadoProvider provider) {
    return SectionCard(
      margin: const EdgeInsets.only(bottom: 20),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.orange.withOpacity(0.1), shape: BoxShape.circle),
            child: const Icon(Icons.qr_code_2_rounded, color: Colors.orange),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Pago de Solicitud #${s.id}', style: const TextStyle(fontWeight: FontWeight.bold)),
                const Text('Verificar transacción en banco', style: TextStyle(fontSize: 12, color: AppColors.greyText)),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              final ok = await provider.confirmarPago(s.id);
              if (ok && mounted) {
                _refresh();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('✅ Pago confirmado'), backgroundColor: AppColors.completed),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              minimumSize: const Size(0, 40),
            ),
            child: const Text('CONFIRMAR'),
          ),
        ],
      ),
    );
  }
}
